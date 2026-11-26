import { Controller, Get, UseGuards } from '@nestjs/common';
import { DashboardService } from './dashboard.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';
import type { AppRole } from '@driftcontrol/shared';

@Controller('dashboard')
@UseGuards(JwtAuthGuard)
export class DashboardController {
  constructor(private dashboard: DashboardService) {}

  @Get('stats')
  stats(
    @CurrentUser('roles') roles: AppRole[],
    @CurrentUser('sub') userId: string,
  ) {
    return this.dashboard.getStats(roles ?? [], BigInt(userId));
  }
}
