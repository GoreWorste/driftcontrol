import { BadRequestException, Controller, ForbiddenException, Get, Param, Patch, Post, Req, UseGuards } from '@nestjs/common';
import { Request } from 'express';
import { StagesService } from './stages.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { CurrentUser } from '../auth/current-user.decorator';
import { idValue } from '../common/input';
import { stageReadPermissions } from '../common/business-scope';

@Controller('stages')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class StagesController {
  constructor(private service: StagesService) {}

  @Get('references')
  @RequirePermission('stage.create')
  references() {
    return this.service.references();
  }

  @Post()
  @RequirePermission('stage.create')
  create(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const body = req.body ?? {};
    const date = (value: unknown, label: string) => {
      if (typeof value !== 'string' || value.length > 32 || Number.isNaN(new Date(value).getTime())) throw new BadRequestException(`Некорректная дата: ${label}`);
      return new Date(value);
    };
    if (typeof body.name !== 'string' || !Number.isInteger(body.stageNo) || !Number.isInteger(body.participantsLimit)) throw new BadRequestException('Заполните название, номер и лимит участников');
    return this.service.create({
      championshipId: idValue(body.championshipId), trackId: idValue(body.trackId), stageNo: body.stageNo,
      name: body.name, eventDate: date(body.eventDate, 'соревнования'),
      registrationOpensAt: date(body.registrationOpensAt, 'начала регистрации'),
      registrationClosesAt: date(body.registrationClosesAt, 'окончания регистрации'), participantsLimit: body.participantsLimit,
    }, BigInt(userId));
  }

  @Get()
  @RequirePermission(...stageReadPermissions)
  findAll(@CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[]) {
    return this.service.findAll(BigInt(userId), roles);
  }

  @Get(':id')
  @RequirePermission(...stageReadPermissions)
  findOne(@Param('id') id: string, @CurrentUser('sub') userId: string, @CurrentUser('roles') roles: string[]) {
    return this.service.findOne(idValue(id), BigInt(userId), roles);
  }

  @Get(':id/judges')
  @RequirePermission('judge.assign')
  assignedJudges(@Param('id') id: string) {
    return this.service.assignedJudges(idValue(id));
  }

  @Post(':id/judges')
  @RequirePermission('judge.assign')
  assignJudge(@Param('id') id: string, @CurrentUser('sub') userId: string, @Req() req: Request) {
    if (typeof req.body?.judgeUserId !== 'string') throw new BadRequestException('Выберите судью');
    return this.service.assignJudge(idValue(id), idValue(req.body.judgeUserId), BigInt(userId));
  }

  @Patch(':id/status')
  @RequirePermission('stage.update', 'stage.close', 'result.publish')
  changeStatus(@Param('id') id: string, @CurrentUser('sub') userId: string, @CurrentUser('permissions') permissions: string[], @Req() req: Request) {
    const nextStatus = req.body?.status;
    const needed = {
      REGISTRATION_OPEN: 'stage.update', REGISTRATION_CLOSED: 'stage.update',
      IN_PROGRESS: 'stage.update', COMPLETED: 'stage.close', PUBLISHED: 'result.publish',
    };
    if (typeof nextStatus !== 'string' || !Object.hasOwn(needed, nextStatus)) throw new BadRequestException('Неизвестный статус этапа');
    if (!permissions.includes(needed[nextStatus as keyof typeof needed])) throw new ForbiddenException('Недостаточно прав для этого перехода');
    return this.service.changeStatus(idValue(id), nextStatus, BigInt(userId));
  }

  @Patch(':id/schedule')
  @RequirePermission('stage.publish')
  publishSchedule(@Param('id') id: string, @CurrentUser('sub') userId: string, @Req() req: Request) {
    const published = req.body?.published;
    if (typeof published !== 'boolean') throw new BadRequestException('Выберите действие с расписанием');
    return this.service.publishSchedule(idValue(id), published, BigInt(userId));
  }
}
