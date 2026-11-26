import { BadRequestException, Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { idValue } from '../common/input';
import { JudgingService } from './judging.service';

@Controller('judging')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class JudgingController {
  constructor(private readonly judging: JudgingService) {}

  @Get('assignments')
  @RequirePermission('score.edit', 'score.edit_after_close')
  assignments(@CurrentUser('sub') userId: string) {
    return this.judging.assignments(BigInt(userId));
  }

  @Post('stages/:stageId/scores')
  @RequirePermission('score.edit', 'score.edit_after_close')
  saveScore(
    @Param('stageId') rawStageId: string,
    @CurrentUser('sub') userId: string,
    @CurrentUser('roles') roles: string[],
    @Body() body: { applicationId?: string; score?: number; reason?: string },
  ) {
    if (!body || typeof body.applicationId !== 'string' || !/^\d+$/.test(body.applicationId)) {
      throw new BadRequestException('Укажите заявку');
    }
    if (typeof body.score !== 'number' || !Number.isFinite(body.score) || body.score < 0 || body.score > 100) {
      throw new BadRequestException('Оценка должна быть числом от 0 до 100');
    }
    if (body.reason !== undefined && (typeof body.reason !== 'string' || body.reason.length > 500)) {
      throw new BadRequestException('Причина не должна превышать 500 символов');
    }
    return this.judging.saveScore({
      stageId: idValue(rawStageId),
      applicationId: BigInt(body.applicationId),
      judgeUserId: BigInt(userId),
      roles,
      score: body.score,
      reason: body.reason?.trim() || null,
    });
  }
}
