import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import type { AppRole } from '@driftcontrol/shared';
import { visibleApplications } from '../common/business-scope';

@Injectable()
export class DashboardService {
  constructor(private prisma: PrismaService) {}

  async getStats(roles: AppRole[], userId?: bigint) {
    const canSeeBusiness = roles.some((r) =>
      ['CHIEF_ORGANIZER', 'ORGANIZER'].includes(r),
    );

    const result: Record<string, unknown> = {
      role: roles[0] ?? 'GUEST',
    };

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

      const managementReports = roles.includes('CHIEF_ORGANIZER');
      const standings = managementReports ? await this.prisma.championshipStanding.findMany({
        include: { driver: true, championship: true },
        orderBy: { totalPoints: 'desc' },
        take: 10,
      }) : [];
      const judges = managementReports ? await this.prisma.user.findMany({
        where: { roles: { some: { role: { code: 'JUDGE' } } }, isActive: true, archivedAt: null },
        select: { fullName: true, judgeAssignments: { select: { stageId: true } }, qualificationScores: { select: { id: true } } },
        take: 50,
      }) : [];

      const approvedStatusId = statuses.find((s) => s.code === 'APPROVED')?.id;
      const approved = approvedStatusId ? await this.prisma.application.findMany({
        where: { archivedAt: null, statusId: approvedStatusId },
        select: { car: { select: { carClass: { select: { nameRu: true } } } }, driver: { select: { city: true } } },
      }) : [];
      const applicationsByClass: Record<string, number> = {};
      const driversByCity: Record<string, number> = {};
      for (const a of approved) {
        const cls = a.car?.carClass?.nameRu ?? 'Без класса';
        applicationsByClass[cls] = (applicationsByClass[cls] ?? 0) + 1;
        const city = a.driver.city ?? 'Не указан';
        driversByCity[city] = (driversByCity[city] ?? 0) + 1;
      }
      const upcomingStages = stages
        .filter((s) => !['COMPLETED', 'PUBLISHED'].includes(s.status))
        .slice(0, 6)
        .map((s) => ({ id: s.id.toString(), name: s.name, status: s.status, eventDate: s.eventDate, count: s.applications.length, limit: s.participantsLimit }));

      result.business = {
        applicationsByStatus,
        stagesByStatus,
        applicationsPerStage,
        applicationsByClass,
        driversByCity,
        upcomingStages,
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
          drivers: await this.prisma.driver.count({ where: { archivedAt: null } }),
          teams: await this.prisma.team.count(),
        },
      };
    }

    if (roles.includes('JUDGE') && userId) {
      const assignments = await this.prisma.judgeAssignment.findMany({
        where: { judgeUserId: userId },
        include: { stage: { include: { applications: { where: { archivedAt: null }, select: { id: true } } } } },
        orderBy: { stage: { eventDate: 'asc' } },
      });
      const myScores = await this.prisma.qualificationScore.findMany({ where: { judgeUserId: userId }, select: { stageId: true, score: true } });
      result.judge = {
        stages: assignments.map(({ stage }) => ({
          id: stage.id.toString(), name: stage.name, status: stage.status, eventDate: stage.eventDate,
          applications: stage.applications.length,
          scored: myScores.filter((s) => s.stageId === stage.id).length,
        })),
        totalScores: myScores.length,
        averageScore: myScores.length ? Number((myScores.reduce((sum, s) => sum + Number(s.score), 0) / myScores.length).toFixed(1)) : null,
      };
    }

    if (roles.includes('DRIVER') && userId) {
      const driver = await this.prisma.driver.findFirst({ where: { userId, archivedAt: null } });
      if (driver) {
        const results = await this.prisma.stageResult.findMany({
          where: { application: visibleApplications(userId, roles) },
          include: { stage: true },
          orderBy: { calculatedAt: 'asc' },
          take: 10,
        });
        const myApplications = await this.prisma.application.findMany({
          where: { driverId: driver.id, archivedAt: null },
          select: { stageId: true, status: { select: { code: true } } },
        });
        const applicationsByStatus: Record<string, number> = {};
        for (const a of myApplications) applicationsByStatus[a.status.code] = (applicationsByStatus[a.status.code] ?? 0) + 1;
        const appliedStageIds = new Set(myApplications.map((a) => a.stageId.toString()));
        const openStages = (await this.prisma.stage.findMany({
          where: { archivedAt: null, status: 'REGISTRATION_OPEN', registrationClosesAt: { gte: new Date() } },
          include: { championship: { select: { name: true } }, track: { select: { name: true, city: true } } },
          orderBy: { eventDate: 'asc' },
          take: 6,
        })).map((s) => ({ id: s.id.toString(), name: s.name, championship: s.championship.name, track: `${s.track.name}, ${s.track.city}`, eventDate: s.eventDate, applied: appliedStageIds.has(s.id.toString()) }));
        const standings = await this.prisma.championshipStanding.findMany({
          where: { driverId: driver.id },
          include: { championship: { select: { name: true } } },
        });
        result.driver = {
          applicationsByStatus,
          openStages,
          standings: standings.map((s) => ({ championship: s.championship.name, position: s.position, points: Number(s.totalPoints), stages: s.stagesCounted })),
          cars: await this.prisma.car.count({ where: { ownerDriverId: driver.id } }),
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
