import { ConflictException, ForbiddenException, Injectable, NotFoundException, OnModuleDestroy, OnModuleInit, ServiceUnavailableException } from '@nestjs/common';
import { resolve } from 'path';
import { liveHealth, livePerformance, livePrivileges } from './live-metrics';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class DbaService implements OnModuleInit, OnModuleDestroy {
  private expirationTimer?: ReturnType<typeof setInterval>;
  constructor(private prisma: PrismaService) {}

  onModuleInit() {
    this.expirationTimer = setInterval(() => void this.expireEmergencySessions(), 30_000);
    this.expirationTimer.unref?.();
  }

  onModuleDestroy() {
    if (this.expirationTimer) clearInterval(this.expirationTimer);
  }

  private async expireEmergencySessions() {
    const expired = await this.prisma.emergencyAccessRequest.findMany({
      where: { status: 'ACTIVE', expiresAt: { lt: new Date() } }, select: { id: true },
    });
    for (const request of expired) {
      await this.prisma.$transaction([
        this.prisma.emergencyAccessRequest.update({ where: { id: request.id }, data: { status: 'EXPIRED' } }),
        this.prisma.auditLog.create({ data: {
          action: 'dba.breakglass.expire', objectType: 'emergency_access_request', objectId: request.id,
          before: { status: 'ACTIVE' }, after: { status: 'EXPIRED', automatic: true },
        } }),
      ]);
    }
  }

  async getHealth() { return liveHealth(this.prisma); }

  async getBackups() {
    const backups = await this.prisma.dbaBackup.findMany({
      orderBy: { createdAt: 'desc' },
      take: 20,
    });
    return backups.map((b) => ({
      ...b,
      id: b.id.toString(),
      sizeBytes: b.sizeBytes.toString(),
    }));
  }

  async createBackup(actorId: bigint) {
    let artifact: { filePath: string; sizeBytes: number; checksum: string };
    try {
      const { backup } = require(resolve(__dirname, '../../../../scripts/pg-tools.cjs'));
      artifact = await backup();
    } catch { throw new ServiceUnavailableException('pg_dump не создал копию. Проверьте PostgreSQL, PG_BIN и каталог копий.'); }
    return this.prisma.$transaction(async tx => {
    const backup = await tx.dbaBackup.create({
      data: {
        backupType: 'FULL',
        filePath: artifact.filePath,
        sizeBytes: BigInt(artifact.sizeBytes),
        checksum: artifact.checksum,
        status: 'COMPLETED',
      },
    });

    await tx.auditLog.create({
      data: {
        actorId,
        action: 'dba.backup.create',
        objectType: 'backup',
        objectId: backup.id,
        after: { type: 'FULL', path: backup.filePath },
      },
    });

    return { ...backup, id: backup.id.toString(), sizeBytes: backup.sizeBytes.toString() };
    });
  }

  async getMaintenanceJobs() {
    const jobs = await this.prisma.dbaMaintenanceJob.findMany({
      orderBy: { startedAt: 'desc' },
      take: 30,
    });
    const [extension] = await this.prisma.$queryRaw<{ installed: boolean }[]>`
      SELECT EXISTS(SELECT 1 FROM pg_extension WHERE extname='pg_cron') AS installed`;
    let scheduledJobs: { jobid: number; schedule: string; command: string; active: boolean }[] = [];
    if (extension.installed) {
      scheduledJobs = await this.prisma.$queryRaw`
        SELECT jobid, schedule, command, active FROM cron.job ORDER BY jobid`;
    }
    return {
      jobs: jobs.map((j) => ({ ...j, id: j.id.toString() })),
      scheduler: { extension: 'pg_cron', configured: extension.installed, jobs: scheduledJobs },
    };
  }

  async runMaintenance(actorId: bigint, operation: string, table: string) {
    const allowedTables: Record<string, string> = {
      applications: 'applications', stages: 'stages', audit_log: 'audit_log',
      users: 'users', stage_results: 'stage_results', championship_standings: 'championship_standings',
    };
    if (operation !== 'VACUUM_ANALYZE' || !Object.hasOwn(allowedTables, table)) {
      throw new ServiceUnavailableException('Операция или таблица не входят в разрешённый список');
    }
    const startedAt = new Date();
    const job = await this.prisma.dbaMaintenanceJob.create({
      data: { jobName: `${operation}:${table}`, status: 'RUNNING', message: 'Запущено из панели АБД', startedAt },
    });
    try {
      const safeTable = allowedTables[table];
      await this.prisma.$executeRawUnsafe(`VACUUM (ANALYZE) public."${safeTable}"`);
      const finished = await this.prisma.dbaMaintenanceJob.update({
        where: { id: job.id }, data: { status: 'SUCCESS', message: 'VACUUM ANALYZE завершено', finishedAt: new Date() },
      });
      await this.prisma.auditLog.create({ data: {
        actorId, action: 'dba.maintenance.vacuum_analyze', objectType: 'maintenance_job', objectId: job.id,
        after: { operation, table },
      } });
      return { ...finished, id: finished.id.toString() };
    } catch (error) {
      const message = error instanceof Error ? error.message.slice(0, 500) : 'Ошибка обслуживания';
      const failed = await this.prisma.dbaMaintenanceJob.update({
        where: { id: job.id }, data: { status: 'FAILED', message, finishedAt: new Date() },
      });
      await this.prisma.auditLog.create({ data: {
        actorId, action: 'dba.maintenance.failed', objectType: 'maintenance_job', objectId: job.id,
        after: { operation, table, error: message },
      } });
      return { ...failed, id: failed.id.toString() };
    }
  }

  async getPerformance() { return livePerformance(this.prisma); }

  async getPrivileges() { return livePrivileges(this.prisma); }

  async getEmergencyRequests() {
    await this.expireEmergencySessions();
    const requests = await this.prisma.emergencyAccessRequest.findMany({
      orderBy: { createdAt: 'desc' },
      take: 20,
    });
    return requests.map((r) => ({
      ...r,
      id: r.id.toString(),
      initiatorId: r.initiatorId.toString(),
      approverId: r.approverId?.toString(),
    }));
  }

  async createEmergencyRequest(initiatorId: bigint, roles: string[], reason: string) {
    if (!roles.includes('DBA')) throw new ForbiddenException();
    const req = await this.prisma.$transaction(async (tx) => {
      const created = await tx.emergencyAccessRequest.create({ data: { initiatorId, reason, status: 'PENDING' } });
      await tx.auditLog.create({ data: {
        actorId: initiatorId, action: 'dba.breakglass.request', objectType: 'emergency_access_request', objectId: created.id,
        after: { status: 'PENDING' }, reason,
      } });
      return created;
    });
    return { ...req, id: req.id.toString(), initiatorId: req.initiatorId.toString() };
  }

  async decideEmergencyRequest(id: bigint, approverId: bigint, roles: string[], decision: string, note: string | null) {
    return this.prisma.$transaction(async (tx) => {
      const request = await tx.emergencyAccessRequest.findUnique({ where: { id } });
      if (!request) throw new NotFoundException('Заявка не найдена');
      if (request.status !== 'PENDING') throw new ConflictException('Заявка уже обработана');
      if (request.initiatorId === approverId) throw new ForbiddenException('Инициатор не может подтвердить собственную заявку');
      const initiator = await tx.user.findUnique({ where: { id: request.initiatorId }, include: { roles: { include: { role: true } } } });
      const initiatorRoles = initiator?.roles.map((item) => item.role.code) ?? [];
      const validPair = initiatorRoles.includes('DBA') && roles.includes('DBA');
      if (!validPair) throw new ForbiddenException('Подтверждение должен выполнить другой администратор БД');
      const now = new Date();
      const approved = decision === 'APPROVE';
      const updated = await tx.emergencyAccessRequest.update({
        where: { id },
        data: {
          approverId,
          status: approved ? 'ACTIVE' : 'REJECTED',
          activatedAt: approved ? now : null,
          expiresAt: approved ? new Date(now.getTime() + 60 * 60 * 1000) : null,
        },
      });
      await tx.auditLog.create({ data: {
        actorId: approverId,
        action: approved ? 'dba.breakglass.approve_simulation' : 'dba.breakglass.reject',
        objectType: 'emergency_access_request', objectId: id,
        before: { status: request.status },
        after: { status: updated.status, expiresAt: updated.expiresAt?.toISOString() ?? null, note, privilegeGrant: false, simulation: true },
        reason: note,
      } });
      return { ...updated, id: updated.id.toString(), initiatorId: updated.initiatorId.toString(), approverId: updated.approverId?.toString() };
    });
  }
}
