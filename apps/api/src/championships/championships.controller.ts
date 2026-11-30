import { Controller, Get, Param, UseGuards } from '@nestjs/common';
import { ChampionshipsService } from './championships.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { idValue } from '../common/input';
import { CurrentUser } from '../auth/current-user.decorator';
import { stageReadPermissions } from '../common/business-scope';

@Controller('championships')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class ChampionshipsController {
  constructor(private service: ChampionshipsService) {}

  @Get()
  @RequirePermission('championship.read', ...stageReadPermissions)
  findAll(@CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[]) {
    return this.service.findAll(BigInt(userId), roles);
  }

  @Get(':id/standings')
  @RequirePermission('report.read')
  getStandings(@Param('id') id: string) {
    return this.service.getStandings(idValue(id));
  }
}
