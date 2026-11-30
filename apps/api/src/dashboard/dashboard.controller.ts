import { Controller, Get, UseGuards } from '@nestjs/common';
import { DashboardService } from './dashboard.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';
import type { AppRole } from '@driftcontrol/shared';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';

@Controller('dashboard')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class DashboardController {
  constructor(private dashboard: DashboardService) {}

  @Get('stats')
  @RequirePermission('dashboard.read')
  stats(
    @CurrentUser('roles') roles: AppRole[],
    @CurrentUser('sub') userId: string,
  ) {
    return this.dashboard.getStats(roles ?? [], BigInt(userId));
  }
}
