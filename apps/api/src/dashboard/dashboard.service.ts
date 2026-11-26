import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import type { AppRole } from '@driftcontrol/shared';

@Injectable()
export class DashboardService {
  constructor(private prisma: PrismaService) {}

  async getStats(roles: AppRole[], userId?: bigint) {
    const isDba = roles.includes('DBA');
    const canSeeBusiness = roles.some((r) =>
      ['CHIEF_ORGANIZER', 'ORGANIZER'].includes(r),
    );

    const result: Record<string, unknown> = {
      role: roles[0] ?? 'GUEST',
    };

    if (isDba) {
      const metrics = await this.prisma.dbaMetric.findMany({
        orderBy: { recordedAt: 'desc' },
        take: 30,
      });
      const byMetric = metrics.reduce((acc, m) => {
        if (!acc[m.metric]) acc[m.metric] = [];
        acc[m.metric].push({ value: Number(m.value), at: m.recordedAt });
        return acc;
      }, {} as Record<string, { value: number; at: Date }[]>);

      result.dba = {
        metrics: byMetric,
        tableCounts: {
          users: await this.prisma.user.count(),
          applications: await this.prisma.application.count(),
          stages: await this.prisma.stage.count(),
          auditLogs: await this.prisma.auditLog.count(),
        },
      };
    }

    if (canSeeBusiness) {
      const statuses = await this.prisma.applicationStatus.findMany();
      const statusMap = new Map(statuses.map((s) => [s.id.toString(), s.code]));

      const apps = await this.prisma.application.findMany({
        where: { archivedAt: null },
        select: { statusId: true, stageId: true, driverId: true },
      });

      const applicationsByStatus: Record<string, number> = {};
      for (const app of apps) {
        const code = statusMap.get(app.statusId.toString()) ?? 'UNKNOWN';
        applicationsByStatus[code] = (applicationsByStatus[code] ?? 0) + 1;
      }

      const stages = await this.prisma.stage.findMany({
        where: { archivedAt: null },
        include: { applications: { where: { archivedAt: null } } },
        orderBy: { eventDate: 'asc' },
      });

      const stagesByStatus: Record<string, number> = {};
      const applicationsPerStage = stages.map((s) => {
        stagesByStatus[s.status] = (stagesByStatus[s.status] ?? 0) + 1;
        return { name: s.name, count: s.applications.length, limit: s.participantsLimit };
      });

      const standings = await this.prisma.championshipStanding.findMany({
        include: { driver: true, championship: true },
        orderBy: { totalPoints: 'desc' },
        take: 10,
      });
      const judges = await this.prisma.user.findMany({
        where: { roles: { some: { role: { code: 'JUDGE' } } }, isActive: true, archivedAt: null },
        select: { fullName: true, judgeAssignments: { select: { stageId: true } }, qualificationScores: { select: { id: true } } },
        take: 50,
      });

      result.business = {
        applicationsByStatus,
        stagesByStatus,
        applicationsPerStage,
        topStandings: standings.map((s) => ({
          driver: `${s.driver.firstName} ${s.driver.lastName}`,
          points: Number(s.totalPoints),
          championship: s.championship.name,
        })),
        judgeWorkload: judges.map((judge) => ({ name: judge.fullName, assignedStages: judge.judgeAssignments.length, scoreCount: judge.qualificationScores.length })),
        totals: {
          applications: apps.length,
          stages: stages.length,
          championships: await this.prisma.championship.count({ where: { archivedAt: null } }),
        },
      };
    }

    if (roles.includes('DRIVER') && userId) {
      const driver = await this.prisma.driver.findFirst({ where: { userId } });
      if (driver) {
        const results = await this.prisma.stageResult.findMany({
          where: { application: { driverId: driver.id } },
          include: { stage: true },
          orderBy: { calculatedAt: 'asc' },
          take: 10,
        });
        result.driver = {
          resultsTimeline: results.map((r) => ({
            stage: r.stage.name,
            place: r.finalPlace,
            points: r.pointsAwarded ? Number(r.pointsAwarded) : 0,
            qualification: r.qualificationTotal ? Number(r.qualificationTotal) : null,
          })),
        };
      }
    }

    return result;
  }
}
