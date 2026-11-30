import { BadRequestException, Controller, ForbiddenException, Get, Post, Patch, Delete, Param, Req, Query, UseGuards } from '@nestjs/common';
import { Request } from 'express';
import { CurrentUser } from '../auth/current-user.decorator';
import { idValue, pageValue } from '../common/input';
import { ApplicationsService } from './applications.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { applicationReadPermissions } from '../common/business-scope';

@Controller('applications')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class ApplicationsController {
  constructor(private service: ApplicationsService) {}

  @Get()
  @RequirePermission(...applicationReadPermissions)
  findAll(
    @CurrentUser('sub') userId: string,
    @CurrentUser('roles') roles: string[],
    @Query('stage') stageId?: string,
    @Query('status') status?: string,
    @Query('page') page?: string,
    @Query('size') size?: string,
  ) {
    return this.service.findAll({
      stageId: stageId ? idValue(stageId).toString() : undefined,
      status,
      page: pageValue(page, 1),
      size: pageValue(size, 25, 100),
    }, BigInt(userId), roles);
  }

  @Post()
  @RequirePermission('application.create')
  create(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const { stageId, carId, carNumber } = req.body ?? {};
    if (typeof stageId !== 'string' || typeof carId !== 'string' || !Number.isInteger(carNumber) || carNumber < 1 || carNumber > 9999) throw new BadRequestException('Укажите этап, автомобиль и номер 1–9999');
    return this.service.create(BigInt(userId), idValue(stageId), idValue(carId), carNumber);
  }

  @Patch(':id')
  @RequirePermission('application.update_own')
  update(@Param('id') id: string, @CurrentUser('sub') userId: string, @Req() req: Request) {
    const { comment } = req.body ?? {};
    if (typeof comment !== 'string' || comment.length > 1000) throw new BadRequestException('Комментарий — до 1000 символов');
    return this.service.update(idValue(id), BigInt(userId), comment);
  }

  @Delete(':id')
  @RequirePermission('application.withdraw_own')
  archive(@Param('id') id: string, @CurrentUser('sub') userId: string) {
    return this.service.archive(idValue(id), BigInt(userId));
  }

  @Patch(':id/status')
  @RequirePermission('application.approve', 'application.reject')
  changeStatus(@Param('id') id: string, @CurrentUser('sub') userId: string, @CurrentUser('permissions') permissions: string[], @Req() req: Request) {
    const { status, reason } = req.body ?? {};
    if (!['IN_REVIEW', 'APPROVED', 'REJECTED', 'NEEDS_CORRECTION'].includes(status) || (reason !== undefined && (typeof reason !== 'string' || reason.length > 1000))) throw new BadRequestException('Некорректный статус или причина');
    const isRejection = ['REJECTED', 'NEEDS_CORRECTION'].includes(status);
    if (!permissions.includes(isRejection ? 'application.reject' : 'application.approve')) {
      throw new ForbiddenException('Недостаточно прав для обработки заявки');
    }
    if (isRejection && !reason?.trim()) throw new BadRequestException('Укажите причину');
    return this.service.changeStatus(idValue(id), BigInt(userId), status, reason);
  }
}
