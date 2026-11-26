import { Body, Controller, Get, Param, Post, Req, UseGuards, BadRequestException } from '@nestjs/common';
import { Request } from 'express';
import { DbaService } from './dba.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { CurrentUser } from '../auth/current-user.decorator';
import { idValue } from '../common/input';

@Controller('dba')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class DbaController {
  constructor(private dba: DbaService) {}

  @Get('health')
  @RequirePermission('dba.health.read')
  getHealth() {
    return this.dba.getHealth();
  }

  @Get('backups')
  @RequirePermission('dba.backup.manage')
  getBackups() {
    return this.dba.getBackups();
  }

  @Post('backups')
  @RequirePermission('dba.backup.manage')
  createBackup(@CurrentUser('sub') userId: string) {
    return this.dba.createBackup(BigInt(userId));
  }

  @Get('maintenance')
  @RequirePermission('dba.maintenance.manage')
  getMaintenance() {
    return this.dba.getMaintenanceJobs();
  }

  @Post('maintenance')
  @RequirePermission('dba.maintenance.manage')
  runMaintenance(@CurrentUser('sub') userId: string, @Body() body: { operation?: string; table?: string }) {
    if (body?.operation !== 'VACUUM_ANALYZE' || typeof body.table !== 'string') {
      throw new BadRequestException('Выберите разрешённую операцию и таблицу');
    }
    return this.dba.runMaintenance(BigInt(userId), body.operation, body.table);
  }

  @Get('performance')
  @RequirePermission('dba.performance.read')
  getPerformance() {
    return this.dba.getPerformance();
  }

  @Get('privileges')
  @RequirePermission('dba.privileges.read')
  getPrivileges() {
    return this.dba.getPrivileges();
  }

  @Get('emergency')
  @RequirePermission('dba.breakglass.manage')
  getEmergency() {
    return this.dba.getEmergencyRequests();
  }

  @Post('emergency')
  @RequirePermission('dba.breakglass.manage')
  createEmergency(@CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[], @Req() req: Request) {
    const reason = req.body?.reason as string;
    if (!reason?.trim()) {
      throw new BadRequestException({ message: 'Укажите причину' });
    }
    return this.dba.createEmergencyRequest(BigInt(userId), roles, reason);
  }

  @Post('emergency/:id/decision')
  @RequirePermission('dba.breakglass.manage')
  decideEmergency(@Param('id') id: string, @CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[], @Body() body: { decision?: string; note?: string }) {
    if (!['APPROVE', 'REJECT'].includes(body?.decision ?? '') || (body.note !== undefined && (typeof body.note !== 'string' || body.note.length > 500))) {
      throw new BadRequestException('Некорректное решение по заявке');
    }
    return this.dba.decideEmergencyRequest(idValue(id), BigInt(userId), roles, body.decision!, body.note?.trim() || null);
  }
}
