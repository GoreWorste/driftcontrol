import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { isOrganizer, visibleApplications, visibleStages } from '../common/business-scope';

@Injectable()
export class SearchService {
  constructor(private readonly prisma: PrismaService) {}

  async find(query: string, userId: bigint, roles: string[]) {
    const items: { kind: string; title: string; description: string; href: string }[] = [];
    const text = { contains: query, mode: 'insensitive' as const };
    const staff = isOrganizer(roles);
    const visibleStage = visibleStages(userId, roles);

    const championships = await this.prisma.championship.findMany({
      where: {
        archivedAt: null, name: text,
        ...(!staff ? { stages: { some: visibleStage } } : {}),
      }, take: 5, orderBy: { name: 'asc' }, select: { id: true, name: true },
    });
    for (const row of championships) items.push({ kind: 'Чемпионат', title: row.name, description: 'Чемпионат DriftControl', href: '/championships' });

    const stages = await this.prisma.stage.findMany({
      where: { AND: [visibleStage, { OR: [{ name: text }, { track: { name: text } }, { track: { city: text } }] }] },
      take: 7, orderBy: { eventDate: 'desc' }, include: { championship: { select: { name: true } }, track: { select: { city: true } } },
    });
    for (const row of stages) items.push({ kind: 'Этап', title: row.name, description: `${row.championship.name} · ${row.track.city}`, href: `/stages/${row.id}` });

    if (staff || roles.includes('JUDGE') || roles.includes('DRIVER')) {
      const applications = await this.prisma.application.findMany({
        where: {
          ...visibleApplications(userId, roles),
          OR: [
            { driver: { firstName: text } }, { driver: { lastName: text } },
            { car: { make: text } }, { car: { model: text } },
            ...(/^\d{1,4}$/.test(query) ? [{ carNumber: Number(query) }] : []),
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
