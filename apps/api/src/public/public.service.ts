import { Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { FREED_STATUSES, TICKET_CAPACITY, TICKET_PRICES, bookableStages } from '../tickets/tickets.service';

interface StandingRow { championship_id: bigint; driver_id: bigint; first_name: string; last_name: string; city: string | null; points: number; starts: number; best: number | null; wins: number }

@Injectable()
export class PublicService {
  constructor(private readonly prisma: PrismaService) {}

  async published() {
    const visibleStage: Prisma.StageWhereInput = {
      archivedAt: null,
      OR: [{ schedulePublishedAt: { not: null } }, { status: 'PUBLISHED' }],
    };
    const bookable = bookableStages();
    const [championships, bookableIds, taken, standings, tracks, approvedDrivers] = await Promise.all([
      this.prisma.championship.findMany({
        where: { archivedAt: null, stages: { some: visibleStage } },
        orderBy: { name: 'asc' },
        include: {
          season: { select: { year: true } },
          stages: {
            where: visibleStage, orderBy: { eventDate: 'desc' },
            include: {
              track: { select: { name: true, city: true } },
              _count: { select: { applications: { where: { archivedAt: null, status: { code: 'APPROVED' } } } } },
              stageResults: {
                where: { isFinal: true, stage: { status: 'PUBLISHED' }, application: { archivedAt: null } },
                orderBy: { finalPlace: 'asc' }, take: 20,
                include: { application: { include: { driver: { select: { firstName: true, lastName: true, city: true } } } } },
              },
            },
          },
        },
      }),
      this.prisma.stage.findMany({ where: bookable, select: { id: true } }),
      this.prisma.ticketReservation.groupBy({ by: ['stageId'], where: { status: { notIn: FREED_STATUSES } }, _sum: { quantity: true } }),
      this.prisma.$queryRaw<StandingRow[]>`
        SELECT s.championship_id, d.id AS driver_id, d.first_name, d.last_name, d.city,
               COALESCE(SUM(r.points_awarded), 0)::float AS points, COUNT(*)::int AS starts,
               MIN(r.final_place)::int AS best, COUNT(*) FILTER (WHERE r.final_place = 1)::int AS wins
          FROM stage_results r
          JOIN stages s ON s.id = r.stage_id AND s.status = 'PUBLISHED' AND s.archived_at IS NULL
          JOIN championships c ON c.id = s.championship_id AND c.archived_at IS NULL
          JOIN applications a ON a.id = r.application_id AND a.archived_at IS NULL
          JOIN drivers d ON d.id = a.driver_id
         WHERE r.is_final
         GROUP BY s.championship_id, d.id, d.first_name, d.last_name, d.city
         ORDER BY points DESC, wins DESC, best ASC NULLS LAST`,
      this.prisma.track.findMany({
        where: { stages: { some: visibleStage } }, orderBy: { name: 'asc' },
        select: { id: true, name: true, city: true, lengthM: true, surface: true, _count: { select: { stages: { where: visibleStage } } } },
      }),
      this.prisma.application.findMany({
        where: { archivedAt: null, status: { code: 'APPROVED' }, stage: visibleStage },
        distinct: ['driverId'], select: { driverId: true },
      }),
    ]);

    const bookableSet = new Set(bookableIds.map((s) => s.id));
    const left = (id: bigint) => TICKET_CAPACITY - (taken.find((t) => t.stageId === id)?._sum.quantity ?? 0);
    const allStages = championships.flatMap((c) => c.stages.map((stage) => ({ stage, championship: c.name })));
    const upcoming = allStages
      .filter(({ stage }) => bookableSet.has(stage.id))
      .sort((a, b) => a.stage.eventDate.getTime() - b.stage.eventDate.getTime())
      .map(({ stage, championship }) => ({
        id: stage.id.toString(), name: stage.name, championship, eventDate: stage.eventDate, status: stage.status,
        city: stage.track.city, track: stage.track.name, participants: stage._count.applications, ticketsLeft: Math.max(0, left(stage.id)),
      }));

    return {
      tickets: { capacity: TICKET_CAPACITY, prices: TICKET_PRICES },
      stats: {
        championships: championships.length,
        stages: allStages.length,
        published: allStages.filter(({ stage }) => stage.status === 'PUBLISHED').length,
        drivers: approvedDrivers.length,
        tracks: tracks.length,
      },
      upcoming,
      tracks: tracks.map((t) => ({ id: t.id.toString(), name: t.name, city: t.city, lengthM: t.lengthM, surface: t.surface, stages: t._count.stages })),
      championships: championships.map((championship) => ({
        id: championship.id.toString(), name: championship.name, year: championship.season.year,
        standings: standings.filter((row) => row.championship_id === championship.id).slice(0, 15).map((row, index) => ({
          place: index + 1, driver: `${row.first_name} ${row.last_name}`, city: row.city,
          points: row.points, starts: row.starts, wins: row.wins, best: row.best,
        })),
        stages: championship.stages.map((stage) => ({
          id: stage.id.toString(), name: stage.name, eventDate: stage.eventDate, city: stage.track.city, track: stage.track.name,
          status: stage.status, participants: stage._count.applications,
          resultsPublished: stage.status === 'PUBLISHED',
          bookable: bookableSet.has(stage.id),
          ticketsLeft: bookableSet.has(stage.id) ? Math.max(0, left(stage.id)) : null,
          results: stage.stageResults.map((result) => ({
            place: result.finalPlace,
            driver: `${result.application.driver.firstName} ${result.application.driver.lastName}`,
            city: result.application.driver.city,
            qualification: result.qualificationTotal === null ? null : Number(result.qualificationTotal),
            points: result.pointsAwarded === null ? null : Number(result.pointsAwarded),
          })),
        })),
      })),
    };
  }
}
