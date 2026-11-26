import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class PublicService {
  constructor(private readonly prisma: PrismaService) {}

  async published() {
    const championships = await this.prisma.championship.findMany({
      where: { archivedAt: null, stages: { some: { status: 'PUBLISHED', archivedAt: null } } },
      orderBy: { name: 'asc' },
      include: {
        stages: {
          where: { status: 'PUBLISHED', archivedAt: null }, orderBy: { eventDate: 'desc' },
          include: {
            track: { select: { name: true, city: true } },
            stageResults: {
              where: { isFinal: true }, orderBy: { finalPlace: 'asc' }, take: 20,
              include: { application: { include: { driver: { select: { firstName: true, lastName: true } } } } },
            },
          },
        },
      },
    });
    return { championships: championships.map((championship) => ({
      id: championship.id.toString(), name: championship.name,
      stages: championship.stages.map((stage) => ({
        id: stage.id.toString(), name: stage.name, eventDate: stage.eventDate, city: stage.track.city, track: stage.track.name,
        results: stage.stageResults.map((result) => ({
          place: result.finalPlace,
          driver: `${result.application.driver.firstName} ${result.application.driver.lastName}`,
          qualification: result.qualificationTotal === null ? null : Number(result.qualificationTotal),
          points: result.pointsAwarded === null ? null : Number(result.pointsAwarded),
        })),
      })),
    })) };
  }
}
