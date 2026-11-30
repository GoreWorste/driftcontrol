import { Body, Controller, Get, Param, Post, Query, UseGuards, BadRequestException } from '@nestjs/common';
import { DbaService } from './dba.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { CurrentUser } from '../auth/current-user.decorator';
import { idValue, pageValue } from '../common/input';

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

  @Get('schema')
  @RequirePermission('dba.migrations.read')
  getSchema() {
    return this.dba.getSchema();
  }

  @Get('audit')
  @RequirePermission('dba.audit.read')
  getAudit(@Query('page') page?: string, @Query('size') size?: string, @Query('objectType') objectType?: string) {
    if (objectType !== undefined && (typeof objectType !== 'string' || !/^[a-z_]{1,60}$/.test(objectType))) {
      throw new BadRequestException('Некорректный тип объекта.');
    }
    return this.dba.getAudit(pageValue(page, 1), pageValue(size, 25, 100), objectType);
  }

  @Get('emergency')
  @RequirePermission('dba.breakglass.manage')
  getEmergency() {
    return this.dba.getEmergencyRequests();
  }

  @Post('emergency')
  @RequirePermission('dba.breakglass.manage')
  createEmergency(@CurrentUser('sub') userId: string, @Body() body: { reason?: unknown }) {
    const reason = body?.reason;
    if (typeof reason !== 'string' || !reason.trim() || reason.length > 2000) {
      throw new BadRequestException('Укажите причину длиной до 2000 символов.');
    }
    return this.dba.createEmergencyRequest(BigInt(userId), reason.trim());
  }

  @Post('emergency/:id/decision')
  @RequirePermission('dba.breakglass.manage')
  decideEmergency(@Param('id') id: string, @CurrentUser('sub') userId: string, @Body() body: { decision?: string; note?: string }) {
    if ((body?.decision !== 'APPROVE' && body?.decision !== 'REJECT') || (body.note !== undefined && (typeof body.note !== 'string' || body.note.length > 500))) {
      throw new BadRequestException('Некорректное решение по заявке');
    }
    return this.dba.decideEmergencyRequest(idValue(id), BigInt(userId), body.decision, body.note?.trim() || null);
  }
}
