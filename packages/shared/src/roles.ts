/** Роли приложения — суперпользователя «Администратор системы» нет */
export const APP_ROLES = {
  DBA: 'DBA',
  CHIEF_ORGANIZER: 'CHIEF_ORGANIZER',
  ORGANIZER: 'ORGANIZER',
  JUDGE: 'JUDGE',
  DRIVER: 'DRIVER',
  GUEST: 'GUEST',
} as const;

export type AppRole = (typeof APP_ROLES)[keyof typeof APP_ROLES];

export const ROLE_LABELS: Record<AppRole, string> = {
  DBA: 'Администратор БД',
  CHIEF_ORGANIZER: 'Главный организатор',
  ORGANIZER: 'Организатор',
  JUDGE: 'Судья',
  DRIVER: 'Пилот',
  GUEST: 'Гость',
};
