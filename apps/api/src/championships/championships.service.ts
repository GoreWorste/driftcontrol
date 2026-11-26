import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ChampionshipsService {
  constructor(private prisma: PrismaService) {}

  async findAll(userId: bigint, roles: string[]) {
    const isStaff = roles.some((role) => ['CHIEF_ORGANIZER', 'ORGANIZER'].includes(role));
    const isJudge = !isStaff && roles.includes('JUDGE');
    const isDriver = !isStaff && !isJudge && roles.includes('DRIVER');
    const stageScope: Prisma.StageWhereInput = isJudge
      ? { judgeAssignments: { some: { judgeUserId: userId } } }
      : isDriver
        ? { status: { in: ['REGISTRATION_OPEN', 'COMPLETED', 'PUBLISHED'] } }
        : {};
    const items = await this.prisma.championship.findMany({
      where: {
        archivedAt: null,
        ...(!isStaff ? { stages: { some: { archivedAt: null, ...stageScope } } } : {}),
      },
      include: {
        season: true,
        stages: { where: { archivedAt: null, ...stageScope }, orderBy: { stageNo: 'asc' } },
      },
      orderBy: { createdAt: 'desc' },
    });

    return items.map((c) => ({
      id: c.id.toString(),
      name: c.name,
      description: c.description,
      status: c.status,
      season: { id: c.season.id.toString(), year: c.season.year, name: c.season.name },
      stagesCount: c.stages.length,
      stages: c.stages.map((s) => ({
        id: s.id.toString(),
        stageNo: s.stageNo,
        name: s.name,
        status: s.status,
        eventDate: s.eventDate,
      })),
    }));
  }

  async getStandings(championshipId: bigint) {
    const standings = await this.prisma.championshipStanding.findMany({
      where: { championshipId },
      include: { driver: true },
      orderBy: { position: 'asc' },
      take: 50,
    });

    return standings.map((s, i) => ({
      position: s.position ?? i + 1,
      driverId: s.driverId.toString(),
      driverName: `${s.driver.firstName} ${s.driver.lastName}`,
      totalPoints: Number(s.totalPoints),
      stagesCounted: s.stagesCounted,
    }));
  }
}
