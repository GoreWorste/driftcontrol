import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { AuditService } from './audit.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { pageValue } from '../common/input';

@Controller('audit')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class AuditController {
  constructor(private audit: AuditService) {}

  @Get()
  @RequirePermission('audit.read')
  findAll(@Query('page') page?: string, @Query('size') size?: string, @Query('objectType') objectType?: string) {
    return this.audit.findMany({
      page: pageValue(page, 1),
      size: pageValue(size, 25, 100),
      objectType,
    });
  }
}
