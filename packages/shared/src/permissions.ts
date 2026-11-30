export const PERMISSIONS = {
  'account.read_own': 'account.read_own',
  'account.update_own': 'account.update_own',
  'dashboard.read': 'dashboard.read',
  'access_matrix.read': 'access_matrix.read',
  'public_results.read': 'public_results.read',
  'championship.read': 'championship.read',
  'stage.read': 'stage.read',
  'stage.read_assigned': 'stage.read_assigned',
  'stage.read_available': 'stage.read_available',
  'stage.create': 'stage.create',
  'stage.update': 'stage.update',
  'stage.close': 'stage.close',
  'stage.publish': 'stage.publish',
  'judge.assign': 'judge.assign',
  'application.read': 'application.read',
  'application.read_assigned': 'application.read_assigned',
  'application.read_own': 'application.read_own',
  'application.create': 'application.create',
  'application.update_own': 'application.update_own',
  'application.withdraw_own': 'application.withdraw_own',
  'application.approve': 'application.approve',
  'application.reject': 'application.reject',
  'driver.update_own': 'driver.update_own',
  'car.read_own': 'car.read_own',
  'car.write_own': 'car.write_own',
  'team.read': 'team.read',
  'import.manage': 'import.manage',
  'score.edit_assigned': 'score.edit_assigned',
  'score.edit_after_close': 'score.edit_after_close',
  'result.read_own': 'result.read_own',
  'result.publish': 'result.publish',
  'report.read': 'report.read',
  'dictionary.manage': 'dictionary.manage',
  'audit.read': 'audit.read',
  'ticket.manage': 'ticket.manage',
  'ticket.book_own': 'ticket.book_own',
  // Инфраструктурный контур (только АБД)
  'dba.health.read': 'dba.health.read',
  'dba.backup.manage': 'dba.backup.manage',
  'dba.maintenance.manage': 'dba.maintenance.manage',
  'dba.performance.read': 'dba.performance.read',
  'dba.sessions.manage': 'dba.sessions.manage',
  'dba.privileges.read': 'dba.privileges.read',
  'dba.audit.read': 'dba.audit.read',
  'dba.breakglass.manage': 'dba.breakglass.manage',
  'dba.migrations.read': 'dba.migrations.read',
} as const;

export type Permission = (typeof PERMISSIONS)[keyof typeof PERMISSIONS];
export const stageReadPermissions = ['stage.read', 'stage.read_assigned', 'stage.read_available'] as const;
export const applicationReadPermissions = ['application.read', 'application.read_assigned', 'application.read_own'] as const;

import { APP_ROLES, AppRole } from './roles';

const accountPermissions: Permission[] = ['account.read_own', 'account.update_own', 'dashboard.read'];

export const ROLE_PERMISSIONS: Record<AppRole, Permission[]> = {
  DBA: [
    ...accountPermissions, 'access_matrix.read',
    'dba.health.read',
    'dba.backup.manage',
    'dba.maintenance.manage',
    'dba.performance.read',
    'dba.sessions.manage',
    'dba.privileges.read',
    'dba.audit.read',
    'dba.breakglass.manage',
    'dba.migrations.read',
  ],
  CHIEF_ORGANIZER: [
    ...accountPermissions, 'access_matrix.read',
    'championship.read', 'stage.read', 'stage.close',
    'application.read', 'score.edit_after_close', 'result.publish',
    'team.read',
    'report.read', 'dictionary.manage', 'audit.read', 'ticket.manage', 'ticket.book_own',
  ],
  ORGANIZER: [
    ...accountPermissions,
    'championship.read', 'stage.read', 'stage.create', 'stage.update', 'stage.publish', 'judge.assign',
    'application.read', 'application.approve', 'application.reject',
    'team.read',
    'import.manage', 'ticket.manage', 'ticket.book_own',
  ],
  JUDGE: [...accountPermissions, 'stage.read_assigned', 'application.read_assigned', 'score.edit_assigned', 'ticket.book_own'],
  DRIVER: [
    ...accountPermissions, 'stage.read_available', 'application.read_own', 'application.create',
    'application.update_own', 'application.withdraw_own', 'driver.update_own',
    'car.read_own', 'car.write_own', 'result.read_own', 'ticket.book_own',
  ],
  // Без входа гость только смотрит опубликованное; аккаунт зрителя (та же роль) добавляет покупку своих билетов.
  GUEST: ['public_results.read', 'account.read_own', 'account.update_own', 'ticket.book_own'],
};

/** Each authenticated account belongs to exactly one application role. */
export function authenticatedRole(codes: readonly string[]): AppRole | null {
  if (codes.length !== 1) return null;
  const role = codes[0];
  return Object.values(APP_ROLES).some((code) => code === role) ? role as AppRole : null;
}
