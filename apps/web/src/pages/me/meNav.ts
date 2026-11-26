import type { AppRole } from '@driftcontrol/shared';

export interface MeTab {
  to: string;
  label: string;
  end?: boolean;
  roles?: AppRole[];
  permissions?: string[];
}

export const meTabs: MeTab[] = [
  { to: '/me', label: 'Обзор', end: true },
  { to: '/me/profile', label: 'Профиль' },
  { to: '/me/settings', label: 'Настройки' },
  { to: '/me/cars', label: 'Автомобили', roles: ['DRIVER'] },
  { to: '/me/applications', label: 'Заявки', roles: ['DRIVER', 'ORGANIZER', 'CHIEF_ORGANIZER', 'JUDGE'] },
  { to: '/me/results', label: 'Результаты', roles: ['DRIVER'] },
  { to: '/me/work', label: 'Работа', roles: ['ORGANIZER', 'CHIEF_ORGANIZER'] },
  { to: '/me/judging', label: 'Судейство', roles: ['JUDGE'] },
  { to: '/me/reports', label: 'Отчёты', roles: ['CHIEF_ORGANIZER'], permissions: ['report.read'] },
  { to: '/me/admin', label: 'Роли и полномочия', roles: ['CHIEF_ORGANIZER'], permissions: ['dictionary.manage'] },
];

export function filterMeTabs(
  roles: AppRole[],
  hasPermission: (p: string) => boolean,
): MeTab[] {
  return meTabs.filter((tab) => {
    if (tab.roles && !tab.roles.some((r) => roles.includes(r))) return false;
    if (tab.permissions && !tab.permissions.some((p) => hasPermission(p))) return false;
    return true;
  });
}
