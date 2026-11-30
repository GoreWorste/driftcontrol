import { BadRequestException, Controller, Get, Query, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { applicationReadPermissions, stageReadPermissions } from '../common/business-scope';
import { SearchService } from './search.service';

@Controller('search')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class SearchController {
  constructor(private readonly search: SearchService) {}

  @Get()
  @RequirePermission('championship.read', ...stageReadPermissions, ...applicationReadPermissions)
  find(@Query('q') query: string, @CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[]) {
    const value = typeof query === 'string' ? query.trim() : '';
    if (value.length < 2 || value.length > 80) throw new BadRequestException('Введите от 2 до 80 символов');
    return this.search.find(value, BigInt(userId), roles);
  }
}
