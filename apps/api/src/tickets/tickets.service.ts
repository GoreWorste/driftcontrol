import { BadRequestException, ConflictException, HttpException, HttpStatus, Injectable, NotFoundException } from '@nestjs/common';
import { randomInt } from 'crypto';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

export const TICKET_CAPACITY = 300;
export const TICKET_PRICES: Record<string, number> = { STANDARD: 1500, PADDOCK: 3500 };
const CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

export interface ReservationInput { stageId: bigint; userId: bigint; phone: string; quantity: number; ticketType: string }

export function normalizePhone(value: unknown): string {
  const digits = typeof value === 'string' ? value.replace(/\D/g, '') : '';
  if (digits.length === 11 && (digits.startsWith('7') || digits.startsWith('8'))) return `+7${digits.slice(1)}`;
  if (digits.length === 10 && digits.startsWith('9')) return `+7${digits}`;
  throw new BadRequestException('Укажите российский номер телефона, например +7 900 123-45-67');
}

export function ticketsWord(n: number) {
  const mod10 = n % 10, mod100 = n % 100;
  const word = mod10 === 1 && mod100 !== 11 ? 'билет' : mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14) ? 'билета' : 'билетов';
  return `${n} ${word}`;
}

export const FREED_STATUSES = ['CANCELLED', 'RETURNED'];

/** Box-office search: a DC- code, phone digits (4+) or part of the viewer's name. */
export function searchFilter(q?: string): Prisma.TicketReservationWhereInput {
  const text = q?.trim();
  if (!text) return {};
  const digits = text.replace(/\D/g, '');
  if (/^dc-?/i.test(text)) return { code: { contains: text.toUpperCase().replace(/^DC-?/, 'DC-') } };
  if (digits.length >= 4 && /^[\d\s()+-]+$/.test(text)) {
    return { phone: { contains: digits.length === 11 && /^[78]/.test(digits) ? digits.slice(1) : digits } };
  }
  return { OR: [{ fullName: { contains: text, mode: 'insensitive' } }, { code: { contains: text.toUpperCase() } }] };
}

export const maskPhone = (phone: string) => `${phone.slice(0, 2)} ${phone.slice(2, 5)} ***-**-${phone.slice(-2)}`;

/** Bookable: schedule is published, the stage has not finished and the event day has not passed. */
export function bookableStages(): Prisma.StageWhereInput {
  const today = new Date();
  today.setUTCHours(0, 0, 0, 0);
  return {
    archivedAt: null, championship: { archivedAt: null }, schedulePublishedAt: { not: null },
    status: { notIn: ['COMPLETED', 'PUBLISHED'] }, eventDate: { gte: today },
  };
}

const ticketInclude = { stage: { include: { track: { select: { name: true, city: true } }, championship: { select: { name: true } } } } } as const;
type TicketRow = Prisma.TicketReservationGetPayload<{ include: typeof ticketInclude }>;

@Injectable()
export class TicketsService {
  private readonly hits = new Map<string, number[]>();

  constructor(private readonly prisma: PrismaService) {}

  /** Sliding window per account so one user cannot drain a stage with a script. */
  limit(key: string, max: number, windowMs = 10 * 60_000) {
    const now = Date.now();
    const recent = (this.hits.get(key) ?? []).filter((t) => now - t < windowMs);
    if (recent.length >= max) throw new HttpException('Слишком много запросов. Повторите позже.', HttpStatus.TOO_MANY_REQUESTS);
    recent.push(now);
    this.hits.set(key, recent);
  }

  view(row: TicketRow) {
    return {
      code: row.code,
      fullName: row.fullName,
      phone: maskPhone(row.phone),
      quantity: row.quantity,
      ticketType: row.ticketType,
      price: TICKET_PRICES[row.ticketType] * row.quantity,
      status: row.status,
      createdAt: row.createdAt,
      issuedAt: row.issuedAt,
      stage: {
        id: row.stage.id.toString(), name: row.stage.name, eventDate: row.stage.eventDate,
        championship: row.stage.championship.name, track: row.stage.track.name, city: row.stage.track.city,
      },
    };
  }

  async reserve(input: ReservationInput) {
    const owner = await this.prisma.user.findUniqueOrThrow({ where: { id: input.userId }, select: { fullName: true } });
    for (let attempt = 0; attempt < 3; attempt++) {
      const code = `DC-${Array.from({ length: 6 }, () => CODE_ALPHABET[randomInt(CODE_ALPHABET.length)]).join('')}`;
      try {
        return await this.prisma.$transaction(async (tx) => {
          const locked = await tx.$queryRaw<{ id: bigint }[]>`SELECT id FROM stages WHERE id = ${input.stageId} FOR UPDATE`;
          const stage = locked.length ? await tx.stage.findFirst({ where: { id: input.stageId, ...bookableStages() } }) : null;
          if (!stage) throw new BadRequestException('Бронь на этот этап недоступна');
          const taken = await tx.ticketReservation.aggregate({ where: { stageId: stage.id, status: { notIn: FREED_STATUSES } }, _sum: { quantity: true } });
          const left = TICKET_CAPACITY - (taken._sum.quantity ?? 0);
          if (input.quantity > left) {
            throw new ConflictException(left > 0 ? `На этот этап осталось только ${ticketsWord(left)}` : 'Билеты на этот этап закончились');
          }
          const row = await tx.ticketReservation.create({
            data: { code, stageId: stage.id, userId: input.userId, fullName: owner.fullName, phone: input.phone, quantity: input.quantity, ticketType: input.ticketType },
            include: ticketInclude,
          });
          await tx.auditLog.create({
            data: { actorId: input.userId, action: 'ticket.reserve', objectType: 'ticket_reservation', objectId: row.id, after: { code, stageId: stage.id.toString(), quantity: input.quantity, ticketType: input.ticketType } },
          });
          return this.view(row);
        });
      } catch (error) {
        if ((error as { code?: string }).code === 'P2002' && attempt < 2) continue;
        throw error;
      }
    }
    throw new ConflictException('Не удалось выдать код брони, повторите попытку');
  }

  async mine(userId: bigint) {
    const rows = await this.prisma.ticketReservation.findMany({ where: { userId }, include: ticketInclude, orderBy: { createdAt: 'desc' } });
    return { items: rows.map((row) => this.view(row)) };
  }

  /** The owner returns an unpaid reservation online; paid tickets are returned at the box office. */
  async cancelOwn(userId: bigint, code: string) {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.ticketReservation.findFirst({ where: { code, userId } });
      if (!row) throw new NotFoundException('Бронь не найдена в вашем аккаунте');
      if (row.status === 'ISSUED') throw new ConflictException('Билет уже оплачен — вернуть его можно в кассе, назовите код брони');
      if (row.status !== 'RESERVED') throw new ConflictException('Бронь уже отменена');
      await tx.ticketReservation.update({ where: { id: row.id }, data: { status: 'CANCELLED' } });
      await tx.auditLog.create({
        data: { actorId: userId, action: 'ticket.cancel.own', objectType: 'ticket_reservation', objectId: row.id, before: { status: 'RESERVED' }, after: { status: 'CANCELLED' } },
      });
      return this.view(await tx.ticketReservation.findUniqueOrThrow({ where: { id: row.id }, include: ticketInclude }));
    });
  }

  async list(stageId?: bigint, status?: string, q?: string) {
    const where: Prisma.TicketReservationWhereInput = { ...(stageId ? { stageId } : {}), ...(status ? { status } : {}), ...searchFilter(q) };
    const [rows, byStage] = await Promise.all([
      this.prisma.ticketReservation.findMany({ where, include: ticketInclude, orderBy: { createdAt: 'desc' }, take: 300 }),
      this.prisma.ticketReservation.groupBy({ by: ['stageId', 'status'], _sum: { quantity: true } }),
    ]);
    const stages = await this.prisma.stage.findMany({ where: { tickets: { some: {} } }, select: { id: true, name: true, eventDate: true }, orderBy: { eventDate: 'asc' } });
    return {
      capacity: TICKET_CAPACITY,
      stages: stages.map((s) => {
        const sum = (st: string) => byStage.find((g) => g.stageId === s.id && g.status === st)?._sum.quantity ?? 0;
        return { id: s.id.toString(), name: s.name, eventDate: s.eventDate, reserved: sum('RESERVED'), issued: sum('ISSUED'), cancelled: sum('CANCELLED') + sum('RETURNED') };
      }),
      items: rows.map((row) => ({ id: row.id.toString(), ...this.view(row) })),
    };
  }

  async changeStatus(id: bigint, status: 'ISSUED' | 'CANCELLED' | 'RETURNED', actorId: bigint) {
    const from = status === 'RETURNED' ? 'ISSUED' : 'RESERVED';
    return this.prisma.$transaction(async (tx) => {
      const { count } = await tx.ticketReservation.updateMany({
        where: { id, status: from },
        data: status === 'RETURNED' ? { status } : { status, issuedAt: status === 'ISSUED' ? new Date() : null, issuedBy: actorId },
      });
      if (!count) throw new ConflictException(status === 'RETURNED' ? 'Вернуть можно только выданный билет' : 'Бронь уже выдана или отменена');
      const action = { ISSUED: 'ticket.issue', CANCELLED: 'ticket.cancel', RETURNED: 'ticket.return' }[status];
      await tx.auditLog.create({
        data: { actorId, action, objectType: 'ticket_reservation', objectId: id, before: { status: from }, after: { status } },
      });
      const row = await tx.ticketReservation.findUniqueOrThrow({ where: { id }, include: ticketInclude });
      return { id: row.id.toString(), ...this.view(row) };
    });
  }
}
