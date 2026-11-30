import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class JudgingService {
  constructor(private readonly prisma: PrismaService) {}

  async assignments(judgeUserId: bigint) {
    const assignments = await this.prisma.judgeAssignment.findMany({
      where: { judgeUserId, stage: { archivedAt: null, championship: { archivedAt: null } } },
      include: {
        stage: {
          include: {
            championship: { select: { name: true } },
            track: { select: { name: true, city: true } },
            applications: {
              where: { archivedAt: null, status: { code: 'APPROVED' } },
              include: { driver: { select: { firstName: true, lastName: true } }, car: { select: { make: true, model: true } } },
              orderBy: { carNumber: 'asc' },
            },
          },
        },
      },
      orderBy: { assignedAt: 'desc' },
    });
    const scores = await this.prisma.qualificationScore.findMany({
      where: { judgeUserId, stageId: { in: assignments.map((a) => a.stageId) } },
      select: { stageId: true, applicationId: true, score: true, reason: true, updatedAt: true },
    });
    const scoreByApp = new Map(scores.map((s) => [`${s.stageId}:${s.applicationId}`, s]));

    return assignments.map(({ stage, assignedAt }) => ({
      assignedAt,
      stage: {
        id: stage.id.toString(), name: stage.name, status: stage.status,
        championship: stage.championship.name, track: `${stage.track.name}, ${stage.track.city}`,
      },
      applications: stage.applications.map((app) => {
        const scored = scoreByApp.get(`${stage.id}:${app.id}`);
        return {
          id: app.id.toString(), carNumber: app.carNumber,
          driver: `${app.driver.firstName} ${app.driver.lastName}`,
          car: `${app.car.make} ${app.car.model}`,
          score: scored ? Number(scored.score) : null,
          reason: scored?.reason ?? null,
          updatedAt: scored?.updatedAt ?? null,
        };
      }),
    }));
  }

  async saveScore(input: {
    stageId: bigint; applicationId: bigint; judgeUserId: bigint; roles: string[]; score: number; reason: string | null;
  }) {
    return this.prisma.$transaction(async (tx) => {
      const stage = await tx.stage.findFirst({
        where: { id: input.stageId, archivedAt: null, championship: { archivedAt: null } },
        select: { id: true, status: true, championshipId: true, championship: { select: { pointsTable: true } } },
      });
      if (!stage) throw new NotFoundException('Этап не найден');
      const afterClose = ['COMPLETED', 'PUBLISHED'].includes(stage.status);
      if (afterClose) {
        if (!input.roles.includes('CHIEF_ORGANIZER') || !input.reason) {
          throw new ForbiddenException('Исправление закрытого этапа требует главного организатора и причины');
        }
      } else {
        if (stage.status !== 'IN_PROGRESS' || !input.roles.includes('JUDGE')) {
          throw new ForbiddenException('Оценку во время заезда выставляет назначенный судья');
        }
        const assignment = await tx.judgeAssignment.findUnique({
          where: { stageId_judgeUserId: { stageId: input.stageId, judgeUserId: input.judgeUserId } },
          select: { id: true },
        });
        if (!assignment) throw new ForbiddenException('Судья не назначен на этот этап');
      }
      const application = await tx.application.findFirst({
        where: { id: input.applicationId, stageId: input.stageId, archivedAt: null, status: { code: 'APPROVED' } },
        select: { id: true },
      });
      if (!application) throw new NotFoundException('Допущенная заявка не найдена на этом этапе');

      const previous = await tx.qualificationScore.findUnique({
        where: { stageId_applicationId_judgeUserId: { stageId: input.stageId, applicationId: input.applicationId, judgeUserId: input.judgeUserId } },
      });
      const saved = await tx.qualificationScore.upsert({
        where: { stageId_applicationId_judgeUserId: { stageId: input.stageId, applicationId: input.applicationId, judgeUserId: input.judgeUserId } },
        create: { stageId: input.stageId, applicationId: input.applicationId, judgeUserId: input.judgeUserId, score: input.score, reason: input.reason },
        update: { score: input.score, reason: input.reason },
      });

      const averages = await tx.$queryRaw<{ application_id: bigint; average: Prisma.Decimal }[]>`
        SELECT qs.application_id, AVG(qs.score)::numeric(6,2) AS average
        FROM qualification_scores qs
        JOIN applications a ON a.id = qs.application_id
        JOIN application_statuses status ON status.id = a.status_id
        WHERE qs.stage_id = ${input.stageId} AND a.archived_at IS NULL AND status.code = 'APPROVED'
        GROUP BY qs.application_id ORDER BY AVG(qs.score) DESC, qs.application_id ASC`;
      for (let index = 0; index < averages.length; index++) {
        const row = averages[index];
        await tx.stageResult.upsert({
          where: { stageId_applicationId: { stageId: input.stageId, applicationId: row.application_id } },
          create: { stageId: input.stageId, applicationId: row.application_id, qualificationTotal: row.average, qualificationRank: index + 1 },
          update: { qualificationTotal: row.average, qualificationRank: index + 1, calculatedAt: new Date() },
        });
      }

      if (afterClose) {
        const applications = await tx.application.findMany({
          where: { stageId: input.stageId, archivedAt: null, status: { code: 'APPROVED' } },
          select: { id: true, carNumber: true },
        });
        const carNumberById = new Map(applications.map((application) => [application.id.toString(), application.carNumber]));
        const ranked = averages
          .filter((row) => carNumberById.has(row.application_id.toString()))
          .map((row) => ({ applicationId: row.application_id, average: Number(row.average), carNumber: carNumberById.get(row.application_id.toString())! }))
          .sort((a, b) => b.average - a.average || a.carNumber - b.carNumber);
        const value = stage.championship.pointsTable;
        const pointsTable = value && typeof value === 'object' && !Array.isArray(value) ? value as Record<string, unknown> : {};
        for (let index = 0; index < ranked.length; index++) {
          const item = ranked[index];
          const place = index + 1;
          const rawPoints = pointsTable[String(place)];
          const points = typeof rawPoints === 'number' && Number.isFinite(rawPoints) ? rawPoints : 0;
          await tx.stageResult.update({
            where: { stageId_applicationId: { stageId: input.stageId, applicationId: item.applicationId } },
            data: { qualificationTotal: item.average, qualificationRank: place, finalPlace: place, pointsAwarded: points, isFinal: true, calculatedAt: new Date() },
          });
        }
        if (stage.status === 'PUBLISHED') {
          await tx.stage.update({ where: { id: input.stageId }, data: { status: 'COMPLETED' } });
          await tx.auditLog.create({
            data: { actorId: input.judgeUserId, action: 'stage.status.change', objectType: 'stage', objectId: input.stageId, before: { status: 'PUBLISHED' }, after: { status: 'COMPLETED', republishRequired: true }, reason: input.reason },
          });
        }
        await this.rebuildStandings(tx, stage.championshipId);
      }

      await tx.auditLog.create({
        data: {
          actorId: input.judgeUserId,
          action: afterClose ? 'qualification.score.revision' : previous ? 'qualification.score.update' : 'qualification.score.create',
          objectType: 'qualification_score', objectId: saved.id,
          before: previous ? { score: Number(previous.score) } : undefined,
          after: { stageId: input.stageId.toString(), applicationId: input.applicationId.toString(), score: input.score, publishedResultNeedsRepublishing: stage.status === 'PUBLISHED' },
          reason: input.reason,
        },
      });

      return { id: saved.id.toString(), score: Number(saved.score), reason: saved.reason, savedAt: saved.updatedAt };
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
}
