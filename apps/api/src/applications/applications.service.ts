import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Prisma } from '@prisma/client';
import { visibleApplications } from '../common/business-scope';

@Injectable()
export class ApplicationsService {
  constructor(private prisma: PrismaService) {}

  async findAll(params: { stageId?: string; status?: string; page?: number; size?: number }, userId: bigint, roles: string[]) {
    const page = params.page || 1;
    const size = Math.min(params.size || 25, 100);

    const where = visibleApplications(userId, roles);
    if (roles.includes('JUDGE') && params.status && params.status !== 'APPROVED') {
      throw new ForbiddenException('Судье доступны только допущенные заявки назначенных этапов');
    }
    if (params.stageId) where.stageId = BigInt(params.stageId);
    if (params.status) {
      where.status = { code: params.status };
    }

    const [items, total] = await Promise.all([
      this.prisma.application.findMany({
        where,
        include: {
          driver: true,
          car: true,
          status: true,
          stage: { include: { track: true } },
        },
        orderBy: { submittedAt: 'desc' },
        skip: (page - 1) * size,
        take: size,
      }),
      this.prisma.application.count({ where }),
    ]);

    return {
      items: items.map((a) => ({
        id: a.id.toString(),
        carNumber: a.carNumber,
        driver: `${a.driver.firstName} ${a.driver.lastName}`,
        car: `${a.car.make} ${a.car.model}`,
        status: a.status.code,
        statusName: a.status.nameRu,
        stage: a.stage.name,
        track: a.stage.track.city,
        submittedAt: a.submittedAt,
        decidedAt: a.decidedAt,
      })),
      total,
      page,
      size,
    };
  }

  async create(userId: bigint, stageId: bigint, carId: bigint, carNumber: number) {
    const driver = await this.prisma.driver.findUnique({ where: { userId } });
    if (!driver || driver.archivedAt || !driver.isProfileComplete) throw new ForbiddenException('Сначала заполните профиль пилота');
    const status = await this.prisma.applicationStatus.findUniqueOrThrow({ where: { code: 'SUBMITTED' } });
    return this.prisma.$transaction(async tx => {
      const rows = await tx.$queryRaw<{ id: bigint }[]>`SELECT sp_submit_application(${stageId}, ${driver.id}, ${carId}, ${carNumber}::int, ${status.id}) AS id`;
      await tx.auditLog.create({ data: { actorId: userId, action: 'application.create', objectType: 'application', objectId: rows[0].id } });
      return { id: rows[0].id.toString() };
    });
  }

  private async ownEditable(tx: Prisma.TransactionClient, id: bigint, userId: bigint) {
    await tx.$queryRaw`
      SELECT a.id FROM applications a JOIN drivers d ON d.id = a.driver_id
      WHERE a.id = ${id} AND a.archived_at IS NULL AND d.user_id = ${userId} AND d.archived_at IS NULL FOR UPDATE OF a`;
    const item = await tx.application.findFirst({
      where: { id, ...visibleApplications(userId, ['DRIVER']) }, include: { status: true },
    });
    if (!item) throw new NotFoundException('Заявка не найдена');
    if (!['DRAFT', 'SUBMITTED', 'NEEDS_CORRECTION'].includes(item.status.code)) throw new ForbiddenException('Заявка недоступна для изменения');
    return item;
  }

  async update(id: bigint, userId: bigint, comment: string) {
    return this.prisma.$transaction(async tx => {
      const before = await this.ownEditable(tx, id, userId);
      await tx.application.update({ where: { id }, data: { comment } });
      await tx.auditLog.create({ data: { actorId: userId, action: 'application.update', objectType: 'application', objectId: id, before: { comment: before.comment }, after: { comment } } });
      return { success: true };
    });
  }

  async archive(id: bigint, userId: bigint) {
    return this.prisma.$transaction(async tx => {
      await this.ownEditable(tx, id, userId);
      await tx.application.update({ where: { id }, data: { archivedAt: new Date() } });
      await tx.auditLog.create({ data: { actorId: userId, action: 'application.archive', objectType: 'application', objectId: id } });
      return { success: true };
    });
  }

  async changeStatus(id: bigint, userId: bigint, code: string, reason?: string) {
    const status = await this.prisma.applicationStatus.findUniqueOrThrow({ where: { code } });
    await this.prisma.$executeRaw`SELECT sp_change_application_status(${id}, ${status.id}, ${userId}, ${reason ?? null}::text)`;
    return { success: true };
  }
}
