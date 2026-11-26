import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class SearchService {
  constructor(private readonly prisma: PrismaService) {}

  async find(query: string, userId: bigint, roles: string[]) {
    const items: { kind: string; title: string; description: string; href: string }[] = [];
    const text = { contains: query, mode: 'insensitive' as const };
    const isOrganizer = roles.some((role) => ['CHIEF_ORGANIZER', 'ORGANIZER'].includes(role));
    const isJudge = !isOrganizer && roles.includes('JUDGE');
    const isDriver = !isOrganizer && !isJudge && roles.includes('DRIVER');
    const visibleStage: Prisma.StageWhereInput = isJudge
      ? { judgeAssignments: { some: { judgeUserId: userId } } }
      : isDriver
        ? { status: { in: ['REGISTRATION_OPEN', 'COMPLETED', 'PUBLISHED'] } }
        : {};

    const championships = await this.prisma.championship.findMany({
      where: {
        archivedAt: null, name: text,
        ...(!isOrganizer ? { stages: { some: { archivedAt: null, ...visibleStage } } } : {}),
      }, take: 5, orderBy: { name: 'asc' }, select: { id: true, name: true },
    });
    for (const row of championships) items.push({ kind: 'Чемпионат', title: row.name, description: 'Чемпионат DriftControl', href: '/championships' });

    const stages = await this.prisma.stage.findMany({
      where: { archivedAt: null, ...visibleStage, OR: [{ name: text }, { track: { name: text } }, { track: { city: text } }] },
      take: 7, orderBy: { eventDate: 'desc' }, include: { championship: { select: { name: true } }, track: { select: { city: true } } },
    });
    for (const row of stages) items.push({ kind: 'Этап', title: row.name, description: `${row.championship.name} · ${row.track.city}`, href: `/stages/${row.id}` });

    if (isOrganizer || isJudge || isDriver) {
      const driver = isDriver ? await this.prisma.driver.findFirst({ where: { userId }, select: { id: true } }) : null;
      const applications = await this.prisma.application.findMany({
        where: {
          archivedAt: null,
          ...(isJudge ? { stage: { judgeAssignments: { some: { judgeUserId: userId } } }, status: { code: 'APPROVED' } } : {}),
          ...(isDriver ? { driverId: driver?.id ?? -1n } : {}),
          OR: [
            { driver: { firstName: text } }, { driver: { lastName: text } },
            { car: { make: text } }, { car: { model: text } },
            ...( /^\d+$/.test(query) ? [{ carNumber: Number(query) }] : []),
          ],
        },
        take: 5, orderBy: { submittedAt: 'desc' },
        include: { driver: { select: { firstName: true, lastName: true } }, stage: { select: { name: true } }, status: { select: { nameRu: true } } },
      });
      for (const row of applications) items.push({ kind: 'Заявка', title: `${row.driver.firstName} ${row.driver.lastName} · №${row.carNumber}`, description: `${row.stage.name} · ${row.status.nameRu}`, href: '/applications' });
    }
    return { items: items.slice(0, 15) };
  }
}
