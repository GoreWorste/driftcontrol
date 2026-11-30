import { SetMetadata } from '@nestjs/common';
import type { Permission } from '@driftcontrol/shared';

export const PERMISSION_KEY = 'permissions';
/** The route requires at least one of these permissions. */
export const RequirePermission = (...permissions: Permission[]) =>
  SetMetadata(PERMISSION_KEY, permissions);
