export const PERMISSIONS = {
  // Бизнес-контур
  'championship.read': 'championship.read',
  'championship.create': 'championship.create',
  'championship.update': 'championship.update',
  'stage.read': 'stage.read',
  'stage.create': 'stage.create',
  'stage.update': 'stage.update',
  'stage.close': 'stage.close',
  'stage.publish': 'stage.publish',
  'judge.assign': 'judge.assign',
  'application.read': 'application.read',
  'application.create': 'application.create',
  'application.approve': 'application.approve',
  'application.reject': 'application.reject',
  'team.read': 'team.read',
  'import.manage': 'import.manage',
  'score.edit': 'score.edit',
  'score.edit_after_close': 'score.edit_after_close',
  'result.recalculate': 'result.recalculate',
  'report.read': 'report.read',
  'user.manage': 'user.manage',
  'role.manage': 'role.manage',
  'dictionary.manage': 'dictionary.manage',
  'audit.read': 'audit.read',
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

import { APP_ROLES, AppRole } from './roles';

export const ROLE_PERMISSIONS: Record<AppRole, Permission[]> = {
  DBA: [
    'dba.health.read',
    'dba.backup.manage',
    'dba.maintenance.manage',
    'dba.performance.read',
    'dba.sessions.manage',
    'dba.privileges.read',
    'dba.audit.read',
    'dba.breakglass.manage',
    'dba.migrations.read',
    'audit.read',
  ],
  CHIEF_ORGANIZER: [
    'championship.read', 'stage.read', 'stage.close',
    'application.read', 'score.edit_after_close', 'result.recalculate',
    'team.read',
    'report.read', 'dictionary.manage', 'audit.read',
  ],
  ORGANIZER: [
    'championship.read', 'stage.read', 'stage.create', 'stage.update', 'stage.publish', 'judge.assign',
    'application.read', 'application.approve', 'application.reject',
    'team.read',
    'import.manage',
  ],
  JUDGE: ['stage.read', 'application.read', 'score.edit'],
  DRIVER: ['stage.read', 'application.read', 'application.create'],
  // Публичный режим не использует JWT; гостевая запись не открывает API.
  GUEST: [],
};
