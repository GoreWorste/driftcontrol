import { BadRequestException, ConflictException, ForbiddenException, Injectable, Logger, NotFoundException, OnModuleDestroy, OnModuleInit, ServiceUnavailableException } from '@nestjs/common';
import { Prisma, PrismaClient, type DbaBackup, type EmergencyAccessRequest } from '@prisma/client';
import { basename, resolve } from 'path';
import { liveHealth, livePerformance, livePrivileges } from './live-metrics';

const MAINTENANCE_TABLES = new Set(['applications', 'stages', 'audit_log', 'users', 'stage_results', 'championship_standings']);

function backupDetails(backup: DbaBackup) {
  return { ...backup, id: backup.id.toString(), sizeBytes: backup.sizeBytes.toString(), filePath: basename(backup.filePath) };
}

function emergencyDetails(request: EmergencyAccessRequest) {
  return { ...request, id: request.id.toString(), initiatorId: request.initiatorId.toString(), approverId: request.approverId?.toString() ?? null };
}

async function appendAudit(tx: Prisma.TransactionClient, entry: {
  actorId: bigint | null;
  action: string;
  objectType: string;
  objectId: bigint;
  details?: Record<string, unknown>;
  reason?: string | null;
}) {
  // The DBA connection has INSERT only. Prisma's create() would request RETURNING.
  await tx.$executeRaw`
    INSERT INTO public.audit_log (actor_id, action, object_type, object_id, "after", reason)
    VALUES (${entry.actorId}, ${entry.action}, ${entry.objectType}, ${entry.objectId},
      ${entry.details ? JSON.stringify(entry.details) : null}::jsonb, ${entry.reason ?? null})`;
}

@Injectable()
export class DbaService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(DbaService.name);
  private readonly database = process.env.DBA_DATABASE_URL
    ? new PrismaClient({ datasourceUrl: process.env.DBA_DATABASE_URL })
    : null;
  private validatedConnection?: Promise<PrismaClient>;
  private expirationTimer?: ReturnType<typeof setInterval>;

  private connection(): Promise<PrismaClient> {
    const db = this.database;
    if (!db) throw new ServiceUnavailableException('Для панели АБД требуется отдельное подключение DBA_DATABASE_URL.');
    if (!this.validatedConnection) {
      this.validatedConnection = db.$queryRaw<{ allowed: boolean }[]>`
        SELECT NOT (r.rolsuper OR r.rolcreatedb OR r.rolcreaterole OR r.rolbypassrls)
          AND EXISTS (SELECT FROM pg_roles g WHERE g.rolname = 'dc_dba' AND pg_has_role(r.oid, g.oid, 'USAGE'))
          AND NOT EXISTS (SELECT FROM pg_roles g WHERE g.rolname IN ('dc_app_rw', 'dc_migrator', 'dc_backup')
            AND pg_has_role(r.oid, g.oid, 'MEMBER')) AS allowed
        FROM pg_roles r WHERE r.rolname = current_user`
        .then(([role]) => {
          if (!role?.allowed) throw new ServiceUnavailableException('Соединение панели требует изолированную учётную запись АБД.');
          return db;
        })
        .catch(() => {
          this.validatedConnection = undefined;
          throw new ServiceUnavailableException('Проверьте отдельное подключение DBA_DATABASE_URL и роль dc_dba.');
        });
    }
    return this.validatedConnection;
  }

  onModuleInit() {
    if (!this.database) return;
    this.expirationTimer = setInterval(() => {
      void this.expireEmergencySessions().catch(() => this.logger.warn('Не удалось обновить срок аварийного согласования.'));
    }, 30_000);
    this.expirationTimer.unref?.();
  }

  async onModuleDestroy() {
    if (this.expirationTimer) clearInterval(this.expirationTimer);
    await this.database?.$disconnect();
  }

  private async expireEmergencySessions() {
    const db = await this.connection();
    const now = new Date();
    const expired = await db.emergencyAccessRequest.findMany({
      where: { status: 'ACTIVE', expiresAt: { lte: now } },
      select: { id: true },
      take: 100,
    });
    for (const { id } of expired) {
      await db.$transaction(async (tx) => {
        const { count } = await tx.emergencyAccessRequest.updateMany({
          where: { id, status: 'ACTIVE', expiresAt: { lte: now } },
          data: { status: 'EXPIRED' },
        });
        if (count) {
          await appendAudit(tx, {
            actorId: null, action: 'dba.breakglass.expire', objectType: 'emergency_access_request', objectId: id,
            details: { status: 'EXPIRED', automatic: true },
          });
        }
      });
    }
  }

  async getHealth() { return liveHealth(await this.connection()); }

  async getPerformance() { return livePerformance(await this.connection()); }

  async getPrivileges() { return livePrivileges(await this.connection()); }

  async getBackups() {
    const db = await this.connection();
    const backups = await db.dbaBackup.findMany({ orderBy: { createdAt: 'desc' }, take: 20 });
    return backups.map(backupDetails);
  }

  async createBackup(actorId: bigint) {
    const db = await this.connection();
    let artifact: { filePath: string; sizeBytes: number; checksum: string };
    try {
      const { backup } = require(resolve(__dirname, '../../../../scripts/pg-tools.cjs'));
      artifact = await backup();
    } catch {
      throw new ServiceUnavailableException('Копия не создана. Проверьте отдельное подключение BACKUP_DATABASE_URL, утилиты PostgreSQL и каталог резервных копий.');
    }
    return db.$transaction(async (tx) => {
      const backup = await tx.dbaBackup.create({
        data: {
          backupType: 'FULL', filePath: artifact.filePath, sizeBytes: BigInt(artifact.sizeBytes),
          checksum: artifact.checksum, status: 'COMPLETED',
        },
      });
      await appendAudit(tx, {
        actorId, action: 'dba.backup.create', objectType: 'backup', objectId: backup.id,
        details: { type: 'FULL', file: basename(backup.filePath) },
      });
      return backupDetails(backup);
    });
  }

  async getMaintenanceJobs() {
    const db = await this.connection();
    const [jobs, [extension]] = await Promise.all([
      db.dbaMaintenanceJob.findMany({ orderBy: { startedAt: 'desc' }, take: 30 }),
      db.$queryRaw<{ installed: boolean }[]>`SELECT EXISTS(SELECT FROM pg_extension WHERE extname = 'pg_cron') AS installed`,
    ]);
    return {
      jobs: jobs.map((job) => ({ ...job, id: job.id.toString() })),
      scheduler: { extension: 'pg_cron', installed: extension.installed },
      allowedTables: [...MAINTENANCE_TABLES],
    };
  }

  async runMaintenance(actorId: bigint, operation: string, table: string) {
    if (operation !== 'VACUUM_ANALYZE' || !MAINTENANCE_TABLES.has(table)) {
      throw new BadRequestException('Операция или таблица не входят в разрешённый список.');
    }
    const db = await this.connection();
    const [server] = await db.$queryRaw<{ version: number }[]>`SELECT current_setting('server_version_num')::int AS version`;
    if (server.version < 170000) throw new ServiceUnavailableException('Для делегирования обслуживания требуется PostgreSQL 17 или новее.');
    const [privilege] = await db.$queryRaw<{ allowed: boolean }[]>`
      SELECT has_table_privilege(current_user, ${'public.' + table}, 'MAINTAIN') AS allowed`;
    if (!privilege.allowed) throw new ServiceUnavailableException('Роль АБД не получила право MAINTAIN на эту таблицу.');

    const job = await db.dbaMaintenanceJob.create({
      data: { jobName: `${operation}:${table}`, status: 'RUNNING', message: 'Запущено из панели АБД', startedAt: new Date() },
    });
    let successful = true;
    try {
      // PostgreSQL identifiers cannot be bound. A constant allowlist guards the identifier.
      await db.$executeRawUnsafe(`VACUUM (ANALYZE) public."${table}"`);
    } catch {
      successful = false;
    }
    return db.$transaction(async (tx) => {
      const finished = await tx.dbaMaintenanceJob.update({
        where: { id: job.id },
        data: {
          status: successful ? 'SUCCESS' : 'FAILED',
          message: successful ? 'VACUUM ANALYZE завершено' : 'PostgreSQL не завершил VACUUM ANALYZE',
          finishedAt: new Date(),
        },
      });
      await appendAudit(tx, {
        actorId, action: successful ? 'dba.maintenance.vacuum_analyze' : 'dba.maintenance.failed',
        objectType: 'maintenance_job', objectId: job.id, details: { operation, table, status: finished.status },
      });
      return { ...finished, id: finished.id.toString() };
    });
  }

  async getSchema() {
    const db = await this.connection();
    const [migrations, partitions] = await Promise.all([
      db.$queryRaw`
        SELECT migration_name AS name, started_at AS "startedAt", finished_at AS "finishedAt", rolled_back_at AS "rolledBackAt"
        FROM dba.v_schema_migrations ORDER BY started_at DESC LIMIT 50`,
      db.$queryRaw`
        SELECT parent_table::text AS "parentTable", partition_table::text AS "partitionTable", partition_bound AS "partitionBound"
        FROM dba.v_partitions ORDER BY parent_table, partition_table LIMIT 100`,
    ]);
    return { migrations, partitions };
  }

  async getAudit(page: number, size: number, objectType?: string) {
    const db = await this.connection();
    const where = objectType ? Prisma.sql`WHERE object_type = ${objectType}` : Prisma.empty;
    const [rows, [summary]] = await Promise.all([
      db.$queryRaw<{
        id: bigint; actorId: bigint | null; action: string; objectType: string; objectId: bigint | null;
        reason: string | null; createdAt: Date;
      }[]>`
        SELECT id, actor_id AS "actorId", action, object_type AS "objectType", object_id AS "objectId", reason, created_at AS "createdAt"
        FROM dba.v_infrastructure_audit ${where}
        ORDER BY created_at DESC, id DESC LIMIT ${size} OFFSET ${(page - 1) * size}`,
      db.$queryRaw<{ total: bigint }[]>`SELECT count(*) AS total FROM dba.v_infrastructure_audit ${where}`,
    ]);
    return {
      items: rows.map((row) => ({
        ...row, id: row.id.toString(), actorId: row.actorId?.toString() ?? null, objectId: row.objectId?.toString() ?? null,
      })),
      total: Number(summary.total),
      page,
      size,
    };
  }

  async getEmergencyRequests() {
    await this.expireEmergencySessions();
    const db = await this.connection();
    const requests = await db.emergencyAccessRequest.findMany({ orderBy: { createdAt: 'desc' }, take: 20 });
    return requests.map(emergencyDetails);
  }

  async createEmergencyRequest(initiatorId: bigint, reason: string) {
    const db = await this.connection();
    return db.$transaction(async (tx) => {
      const request = await tx.emergencyAccessRequest.create({ data: { initiatorId, reason, status: 'PENDING' } });
      await appendAudit(tx, {
        actorId: initiatorId, action: 'dba.breakglass.request', objectType: 'emergency_access_request', objectId: request.id,
        details: { status: 'PENDING' }, reason,
      });
      return emergencyDetails(request);
    });
  }

  async decideEmergencyRequest(id: bigint, approverId: bigint, decision: 'APPROVE' | 'REJECT', note: string | null) {
    const db = await this.connection();
    return db.$transaction(async (tx) => {
      const request = await tx.emergencyAccessRequest.findUnique({ where: { id } });
      if (!request) throw new NotFoundException('Заявка не найдена.');
      if (request.status !== 'PENDING') throw new ConflictException('Заявка уже обработана.');
      if (request.initiatorId === approverId) throw new ForbiddenException('Заявку должен обработать другой администратор БД.');
      const [members] = await tx.$queryRaw<{ count: number }[]>`
        SELECT count(*)::int AS count FROM dba.v_active_dbas WHERE user_id IN (${request.initiatorId}, ${approverId})`;
      if (members.count !== 2) throw new ForbiddenException('Обе учётные записи должны иметь действующую роль АБД.');
      const approved = decision === 'APPROVE', now = new Date();
      const resolution = {
        approverId,
        status: approved ? 'ACTIVE' : 'REJECTED',
        activatedAt: approved ? now : null,
        expiresAt: approved ? new Date(now.getTime() + 3_600_000) : null,
      };
      const { count } = await tx.emergencyAccessRequest.updateMany({ where: { id, status: 'PENDING' }, data: resolution });
      if (!count) throw new ConflictException('Заявка уже обработана.');
      await appendAudit(tx, {
        actorId: approverId, action: approved ? 'dba.breakglass.approve_simulation' : 'dba.breakglass.reject',
        objectType: 'emergency_access_request', objectId: id,
        details: { status: resolution.status, expiresAt: resolution.expiresAt?.toISOString() ?? null, simulation: true },
        reason: note,
      });
      return emergencyDetails({ ...request, ...resolution });
    });
  }
}
