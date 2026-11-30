import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { isOrganizer, visibleStages } from '../common/business-scope';

@Injectable()
export class ChampionshipsService {
  constructor(private prisma: PrismaService) {}

  async findAll(userId: bigint, roles: string[]) {
    const stageScope = visibleStages(userId, roles);
    const items = await this.prisma.championship.findMany({
      where: {
        archivedAt: null,
        ...(!isOrganizer(roles) ? { stages: { some: stageScope } } : {}),
      },
      include: {
        season: true,
        stages: { where: stageScope, orderBy: { stageNo: 'asc' } },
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
