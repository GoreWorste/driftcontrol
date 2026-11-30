import { BadRequestException, Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { idValue } from '../common/input';
import { TICKET_CAPACITY, TICKET_PRICES, TicketsService, normalizePhone } from './tickets.service';

function fields(body: unknown): Record<string, unknown> {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw new BadRequestException('Некорректный запрос');
  return body as Record<string, unknown>;
}

function ticketCode(value: unknown): string {
  const code = typeof value === 'string' ? value.trim().toUpperCase() : '';
  if (!/^DC-[A-Z0-9]{6}$/.test(code)) throw new BadRequestException('Код брони имеет вид DC-XXXXXX');
  return code;
}

@Controller('tickets')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class TicketsController {
  constructor(private readonly tickets: TicketsService) {}

  @Get('my')
  @RequirePermission('ticket.book_own')
  mine(@CurrentUser('sub') userId: string) {
    return this.tickets.mine(BigInt(userId));
  }

  @Post('my')
  @RequirePermission('ticket.book_own')
  reserve(@Body() body: unknown, @CurrentUser('sub') userId: string) {
    const f = fields(body);
    const quantity = f.quantity;
    if (typeof quantity !== 'number' || !Number.isInteger(quantity) || quantity < 1 || quantity > TICKET_CAPACITY) {
      throw new BadRequestException(`Количество билетов — целое число от 1 до ${TICKET_CAPACITY}`);
    }
    const ticketType = f.ticketType ?? 'STANDARD';
    if (typeof ticketType !== 'string' || !(ticketType in TICKET_PRICES)) throw new BadRequestException('Неизвестный тип билета');
    const input = { stageId: idValue(String(f.stageId ?? '')), userId: BigInt(userId), phone: normalizePhone(f.phone), quantity, ticketType };
    this.tickets.limit(`reserve:${userId}`, Number(process.env.TICKET_RESERVE_LIMIT) || 20);
    return this.tickets.reserve(input);
  }

  @Post('my/:code/cancel')
  @RequirePermission('ticket.book_own')
  cancel(@Param('code') code: string, @CurrentUser('sub') userId: string) {
    return this.tickets.cancelOwn(BigInt(userId), ticketCode(code));
  }

  @Get()
  @RequirePermission('ticket.manage')
  list(@Query('stageId') stageId?: string, @Query('status') status?: string, @Query('q') q?: string) {
    if (status && !['RESERVED', 'ISSUED', 'CANCELLED', 'RETURNED'].includes(status)) throw new BadRequestException('Неизвестный статус брони');
    if (q && q.length > 120) throw new BadRequestException('Слишком длинный поисковый запрос');
    return this.tickets.list(stageId ? idValue(stageId) : undefined, status || undefined, q);
  }

  @Patch(':id')
  @RequirePermission('ticket.manage')
  change(@Param('id') id: string, @Body() body: unknown, @CurrentUser('sub') userId: string) {
    const status = fields(body).status;
    if (status !== 'ISSUED' && status !== 'CANCELLED' && status !== 'RETURNED') throw new BadRequestException('Статус может быть ISSUED, CANCELLED или RETURNED');
    return this.tickets.changeStatus(idValue(id), status, BigInt(userId));
  }
}
