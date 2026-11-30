import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { visibleApplications, visibleStages } from '../common/business-scope';

@Injectable()
export class StagesService {
  constructor(private prisma: PrismaService) {}

  async references() {
    const [championships, tracks, judges] = await Promise.all([
      this.prisma.championship.findMany({ where: { archivedAt: null }, select: { id: true, name: true }, orderBy: { name: 'asc' } }),
      this.prisma.track.findMany({ where: { archivedAt: null }, select: { id: true, name: true, city: true }, orderBy: { name: 'asc' } }),
      this.prisma.user.findMany({ where: { roles: { some: { role: { code: 'JUDGE' } } }, isActive: true, archivedAt: null }, select: { id: true, fullName: true }, orderBy: { fullName: 'asc' } }),
    ]);
    return {
      championships: championships.map((item) => ({ id: item.id.toString(), name: item.name })),
      tracks: tracks.map((item) => ({ id: item.id.toString(), name: item.name, city: item.city })),
      judges: judges.map((item) => ({ id: item.id.toString(), name: item.fullName })),
    };
  }

  async assignedJudges(stageId: bigint) {
    const assignments = await this.prisma.judgeAssignment.findMany({ where: { stageId }, include: { judge: { select: { id: true, fullName: true } } }, orderBy: { assignedAt: 'asc' } });
    return assignments.map((item) => ({ id: item.judge.id.toString(), name: item.judge.fullName, assignedAt: item.assignedAt }));
  }

  async assignJudge(stageId: bigint, judgeUserId: bigint, actorId: bigint) {
    return this.prisma.$transaction(async (tx) => {
      const stage = await tx.stage.findFirst({ where: { id: stageId, archivedAt: null }, select: { id: true } });
      const judge = await tx.user.findFirst({ where: { id: judgeUserId, isActive: true, archivedAt: null, roles: { some: { role: { code: 'JUDGE' } } } }, select: { id: true, fullName: true } });
      if (!stage || !judge) throw new BadRequestException('Этап или активный пользователь с ролью судьи не найден');
      const existing = await tx.judgeAssignment.findUnique({ where: { stageId_judgeUserId: { stageId, judgeUserId } } });
      if (existing) return { id: judge.id.toString(), name: judge.fullName, alreadyAssigned: true };
      await tx.judgeAssignment.create({ data: { stageId, judgeUserId } });
      await tx.auditLog.create({ data: { actorId, action: 'judge.assignment.create', objectType: 'stage', objectId: stageId, after: { judgeUserId: judgeUserId.toString(), judgeName: judge.fullName } } });
      return { id: judge.id.toString(), name: judge.fullName, alreadyAssigned: false };
    });
  }

  async create(input: {
    championshipId: bigint; trackId: bigint; stageNo: number; name: string;
    eventDate: Date; registrationOpensAt: Date; registrationClosesAt: Date; participantsLimit: number;
  }, actorId: bigint) {
    if (input.name.trim().length < 3 || input.name.trim().length > 200) throw new BadRequestException('Название должно содержать от 3 до 200 символов');
    if (input.stageNo < 1 || input.stageNo > 999 || input.participantsLimit < 1 || input.participantsLimit > 5000) throw new BadRequestException('Проверьте номер этапа и лимит участников');
    if ([input.eventDate, input.registrationOpensAt, input.registrationClosesAt].some((date) => Number.isNaN(date.getTime()))) throw new BadRequestException('Некорректный формат даты');
    if (input.registrationOpensAt >= input.registrationClosesAt || input.registrationClosesAt > input.eventDate) throw new BadRequestException('Регистрация должна закрываться до даты проведения этапа');

    return this.prisma.$transaction(async (tx) => {
      const championship = await tx.championship.findFirst({ where: { id: input.championshipId, archivedAt: null }, select: { id: true } });
      const track = await tx.track.findFirst({ where: { id: input.trackId, archivedAt: null }, select: { id: true } });
      if (!championship || !track) throw new BadRequestException('Выбранный чемпионат или трасса не найдены');
      const stage = await tx.stage.create({
        data: {
          championshipId: input.championshipId, trackId: input.trackId, stageNo: input.stageNo,
          name: input.name.trim(), eventDate: input.eventDate, registrationOpensAt: input.registrationOpensAt,
          registrationClosesAt: input.registrationClosesAt, participantsLimit: input.participantsLimit, status: 'DRAFT',
        },
      });
      await tx.auditLog.create({ data: { actorId, action: 'stage.create', objectType: 'stage', objectId: stage.id, after: { name: stage.name, stageNo: stage.stageNo, status: stage.status } } });
      return { id: stage.id.toString(), name: stage.name, status: stage.status };
    });
  }

  async changeStatus(id: bigint, nextStatus: string, actorId: bigint) {
    const allowed: Record<string, string> = {
      DRAFT: 'REGISTRATION_OPEN',
      REGISTRATION_OPEN: 'REGISTRATION_CLOSED',
      REGISTRATION_CLOSED: 'IN_PROGRESS',
      IN_PROGRESS: 'COMPLETED',
      COMPLETED: 'PUBLISHED',
    };
    return this.prisma.$transaction(async (tx) => {
      const stage = await tx.stage.findFirst({ where: { id, archivedAt: null }, include: { championship: { select: { pointsTable: true } } } });
      if (!stage) throw new NotFoundException('Этап не найден');
      if (allowed[stage.status] !== nextStatus) throw new BadRequestException(`Недопустимый переход: ${stage.status} → ${nextStatus}`);
      const now = new Date();
      if (nextStatus === 'REGISTRATION_OPEN' && (stage.registrationOpensAt > now || stage.registrationClosesAt < now)) throw new BadRequestException('Текущая дата вне периода регистрации');
      if (nextStatus === 'IN_PROGRESS' && stage.eventDate > new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()))) throw new BadRequestException('Нельзя начать этап раньше даты соревнования');

      if (nextStatus === 'COMPLETED') {
        const applications = await tx.application.findMany({
          where: { stageId: id, archivedAt: null, status: { code: 'APPROVED' } },
          select: { id: true, carNumber: true, qualificationScores: { where: { stageId: id }, select: { score: true } } },
        });
        if (!applications.length) throw new BadRequestException('Нельзя завершить этап без одобренных заявок');
        if (applications.some((application) => application.qualificationScores.length === 0)) throw new BadRequestException('Перед завершением необходимо оценить каждого одобренного участника');
        const ranked = applications.map((application) => ({
          applicationId: application.id,
          average: application.qualificationScores.reduce((sum, score) => sum + Number(score.score), 0) / application.qualificationScores.length,
          carNumber: application.carNumber,
        })).sort((a, b) => b.average - a.average || a.carNumber - b.carNumber);
        const ruleValue = stage.championship.pointsTable;
        const pointsTable = ruleValue && typeof ruleValue === 'object' && !Array.isArray(ruleValue) ? ruleValue as Record<string, unknown> : {};
        for (let index = 0; index < ranked.length; index++) {
          const item = ranked[index];
          const place = index + 1;
          const rawPoints = pointsTable[String(place)];
          const points = typeof rawPoints === 'number' && Number.isFinite(rawPoints) ? rawPoints : 0;
          await tx.stageResult.upsert({
            where: { stageId_applicationId: { stageId: id, applicationId: item.applicationId } },
            create: { stageId: id, applicationId: item.applicationId, qualificationTotal: item.average, qualificationRank: place, finalPlace: place, pointsAwarded: points, isFinal: true, calculatedAt: now },
            update: { qualificationTotal: item.average, qualificationRank: place, finalPlace: place, pointsAwarded: points, isFinal: true, calculatedAt: now },
          });
        }
      }

      const updated = await tx.stage.update({ where: { id }, data: { status: nextStatus } });
      if (nextStatus === 'COMPLETED') await this.rebuildStandings(tx, stage.championshipId);
      await tx.auditLog.create({
        data: { actorId, action: 'stage.status.change', objectType: 'stage', objectId: id, before: { status: stage.status }, after: { status: nextStatus } },
      });
      return { id: updated.id.toString(), name: updated.name, status: updated.status };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  }

  async publishSchedule(id: bigint, published: boolean, actorId: bigint) {
    return this.prisma.$transaction(async (tx) => {
      const stage = await tx.stage.findFirst({
        where: { id, archivedAt: null, championship: { archivedAt: null } },
        select: { status: true, schedulePublishedAt: true },
      });
      if (!stage) throw new NotFoundException('Этап не найден');
      if (!published && stage.status === 'PUBLISHED') {
        throw new ConflictException('Календарь завершённого публичного этапа входит в итоговый протокол');
      }
      if (published === (stage.schedulePublishedAt !== null)) {
        return { id: id.toString(), schedulePublishedAt: stage.schedulePublishedAt };
      }
      const schedulePublishedAt = published ? new Date() : null;
      await tx.stage.update({ where: { id }, data: { schedulePublishedAt } });
      await tx.auditLog.create({
        data: {
          actorId, action: published ? 'stage.schedule.publish' : 'stage.schedule.withdraw',
          objectType: 'stage', objectId: id,
          before: { schedulePublishedAt: stage.schedulePublishedAt?.toISOString() ?? null },
          after: { schedulePublishedAt: schedulePublishedAt?.toISOString() ?? null },
        },
      });
      return { id: id.toString(), schedulePublishedAt };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  }

  private async rebuildStandings(tx: Prisma.TransactionClient, championshipId: bigint) {
    const totals = await tx.$queryRaw<{ driver_id: bigint; total_points: Prisma.Decimal; stages_counted: number }[]>`
      SELECT a.driver_id, SUM(sr.points_awarded)::numeric(8,2) AS total_points,
             COUNT(DISTINCT sr.stage_id)::int AS stages_counted
      FROM stage_results sr
      JOIN applications a ON a.id = sr.application_id
      JOIN stages s ON s.id = sr.stage_id
      WHERE s.championship_id = ${championshipId} AND s.status IN ('COMPLETED', 'PUBLISHED')
        AND sr.is_final = true AND sr.points_awarded IS NOT NULL
      GROUP BY a.driver_id ORDER BY SUM(sr.points_awarded) DESC, a.driver_id ASC`;
    await tx.championshipStanding.deleteMany({ where: { championshipId } });
    for (let index = 0; index < totals.length; index++) {
      const row = totals[index];
      await tx.championshipStanding.create({ data: { championshipId, driverId: row.driver_id, totalPoints: row.total_points, stagesCounted: row.stages_counted, position: index + 1 } });
    }
  }

  async findAll(userId: bigint, roles: string[]) {
    const stages = await this.prisma.stage.findMany({
      where: visibleStages(userId, roles),
      include: {
        championship: true,
        track: true,
        _count: { select: { applications: { where: visibleApplications(userId, roles) } } },
      },
      orderBy: [{ eventDate: 'desc' }],
    });

    return stages.map((s) => ({
      id: s.id.toString(),
      stageNo: s.stageNo,
      name: s.name,
      status: s.status,
      eventDate: s.eventDate,
      schedulePublishedAt: s.schedulePublishedAt,
      participantsLimit: s.participantsLimit,
      applicationsCount: s._count.applications,
      championship: { id: s.championship.id.toString(), name: s.championship.name },
      track: { id: s.track.id.toString(), name: s.track.name, city: s.track.city },
    }));
  }

  async findOne(id: bigint, userId: bigint, roles: string[]) {
    const resultScope: Prisma.StageResultWhereInput = roles.includes('CHIEF_ORGANIZER')
      ? { application: { archivedAt: null } }
      : roles.includes('DRIVER')
        ? { application: visibleApplications(userId, roles) }
        : roles.includes('ORGANIZER')
          ? { isFinal: true, stage: { status: { in: ['COMPLETED', 'PUBLISHED'] } } }
          : { id: -1n };
    const stage = await this.prisma.stage.findFirst({
      where: { AND: [{ id }, visibleStages(userId, roles)] },
      include: {
        championship: true,
        track: true,
        applications: {
          where: visibleApplications(userId, roles),
          include: {
            driver: true,
            car: true,
            status: true,
          },
        },
        stageResults: {
          where: resultScope,
          include: { application: { include: { driver: true } } },
          orderBy: { finalPlace: 'asc' },
        },
      },
    });

    if (!stage) throw new NotFoundException('Этап не найден');

    const statusCounts = stage.applications.reduce((acc, app) => {
      const code = app.status.code;
      acc[code] = (acc[code] || 0) + 1;
      return acc;
    }, {} as Record<string, number>);

    return {
      id: stage.id.toString(),
      name: stage.name,
      status: stage.status,
      eventDate: stage.eventDate,
      schedulePublishedAt: stage.schedulePublishedAt,
      registrationOpensAt: stage.registrationOpensAt,
      registrationClosesAt: stage.registrationClosesAt,
      participantsLimit: stage.participantsLimit,
      championship: stage.championship.name,
      track: { id: stage.track.id.toString(), name: stage.track.name, city: stage.track.city },
      funnel: statusCounts,
      applications: stage.applications.map((a) => ({
        id: a.id.toString(),
        carNumber: a.carNumber,
        driver: `${a.driver.firstName} ${a.driver.lastName}`,
        car: `${a.car.make} ${a.car.model}`,
        status: a.status.code,
        statusName: a.status.nameRu,
        submittedAt: a.submittedAt,
      })),
      results: stage.stageResults.map((r) => ({
        applicationId: r.applicationId.toString(),
        place: r.finalPlace,
        driver: `${r.application.driver.firstName} ${r.application.driver.lastName}`,
        qualificationTotal: Number(r.qualificationTotal),
        points: Number(r.pointsAwarded),
      })),
    };
  }
}
