import type { Prisma } from '@prisma/client';

export { stageReadPermissions, applicationReadPermissions } from '@driftcontrol/shared';

export function isOrganizer(roles: readonly string[]) {
  return roles.includes('CHIEF_ORGANIZER') || roles.includes('ORGANIZER');
}

export function visibleStages(userId: bigint, roles: readonly string[]): Prisma.StageWhereInput {
  const activeChampionship: Prisma.StageWhereInput = { archivedAt: null, championship: { archivedAt: null } };
  if (isOrganizer(roles)) return activeChampionship;
  if (roles.includes('JUDGE')) {
    return { ...activeChampionship, judgeAssignments: { some: { judgeUserId: userId } } };
  }
  if (roles.includes('DRIVER')) {
    return {
      ...activeChampionship,
      OR: [{ status: { in: ['REGISTRATION_OPEN', 'PUBLISHED'] } }, { schedulePublishedAt: { not: null } },
           { applications: { some: { archivedAt: null, driver: { userId, archivedAt: null } } } }],
    };
  }
  return { id: -1n };
}

export function visibleApplications(userId: bigint, roles: readonly string[]): Prisma.ApplicationWhereInput {
  const activeStage: Prisma.ApplicationWhereInput = {
    archivedAt: null,
    stage: { archivedAt: null, championship: { archivedAt: null } },
  };
  if (isOrganizer(roles)) return activeStage;
  if (roles.includes('JUDGE')) {
    return { archivedAt: null, stage: visibleStages(userId, roles), status: { code: 'APPROVED' } };
  }
  if (roles.includes('DRIVER')) return { ...activeStage, driver: { userId, archivedAt: null } };
  return { id: -1n };
}
