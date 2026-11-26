import { BadRequestException, Body, Controller, Get, HttpCode, Param, Post, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { idValue } from '../common/input';
import { ImportsService } from './imports.service';

@Controller('imports')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class ImportsController {
  constructor(private readonly imports: ImportsService) {}

  @Post('preview')
  @RequirePermission('import.manage')
  preview(@CurrentUser('sub') userId: string, @Body() body: { csv?: string }) {
    if (typeof body?.csv !== 'string' || body.csv.length === 0 || body.csv.length > 10_000_000) {
      throw new BadRequestException('Передайте CSV размером до 10 МБ');
    }
    return this.imports.preview(BigInt(userId), body.csv);
  }

  @Get(':id')
  @RequirePermission('import.manage')
  get(@Param('id') id: string, @CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[]) {
    return this.imports.getJob(idValue(id), BigInt(userId), roles);
  }

  @Post(':id/apply')
  @HttpCode(202)
  @RequirePermission('import.manage')
  apply(@Param('id') id: string, @CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[]) {
    return this.imports.enqueue(idValue(id), BigInt(userId), roles);
  }
}
