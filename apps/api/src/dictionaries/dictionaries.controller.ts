import { BadRequestException, Body, Controller, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { idValue } from '../common/input';
import { DictionariesService, type TrackInput } from './dictionaries.service';

function trackText(value: unknown, label: string, min: number, max: number): string {
  const text = typeof value === 'string' ? value.trim() : '';
  if (text.length < min || text.length > max || typeof value !== 'string') {
    throw new BadRequestException(`${label} должно содержать от ${min} до ${max} символов`);
  }
  return text;
}

function trackInput(body: unknown): Partial<TrackInput> {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw new BadRequestException('Укажите данные трассы');
  const fields = body as Record<string, unknown>;
  const result: Partial<TrackInput> = {};
  if ('name' in fields) result.name = trackText(fields.name, 'Название', 2, 120);
  if ('city' in fields) result.city = trackText(fields.city, 'Название города', 2, 120);
  if ('address' in fields) result.address = fields.address === null ? null : trackText(fields.address, 'Поле адреса', 0, 240) || null;
  if ('surface' in fields) result.surface = fields.surface === null ? null : trackText(fields.surface, 'Поле покрытия', 0, 80) || null;
  if ('lengthM' in fields) {
    const length = fields.lengthM;
    if (length !== null && (typeof length !== 'number' || !Number.isInteger(length) || length < 1 || length > 100000)) {
      throw new BadRequestException('Длина трассы должна быть целым числом от 1 до 100 000 метров');
    }
    result.lengthM = length;
  }
  return result;
}

@Controller('dictionaries')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class DictionariesController {
  constructor(private readonly dictionaries: DictionariesService) {}

  @Get()
  @RequirePermission('dictionary.manage')
  findAll() {
    return this.dictionaries.findAll();
  }

  @Post('car-classes')
  @RequirePermission('dictionary.manage')
  createCarClass(@Body() body: Record<string, unknown>) {
    const code = typeof body.code === 'string' ? body.code.trim().toUpperCase() : '';
    const nameRu = typeof body.nameRu === 'string' ? body.nameRu.trim() : '';
    const nameEn = typeof body.nameEn === 'string' ? body.nameEn.trim() : null;
    if (!/^[A-Z0-9_-]{2,20}$/.test(code)) throw new BadRequestException('Код: 2–20 латинских букв, цифр, дефисов или подчёркиваний');
    if (nameRu.length < 2 || nameRu.length > 80) throw new BadRequestException('Название класса должно содержать от 2 до 80 символов');
    if (nameEn !== null && (nameEn.length < 2 || nameEn.length > 80)) throw new BadRequestException('Английское название должно содержать от 2 до 80 символов');
    return this.dictionaries.createCarClass({ code, nameRu, nameEn });
  }

  @Patch('car-classes/:id')
  @RequirePermission('dictionary.manage')
  updateCarClass(@Param('id') id: string, @Body() body: Record<string, unknown>) {
    const input: { nameRu?: string; isActive?: boolean } = {};
    if (body.nameRu !== undefined) {
      if (typeof body.nameRu !== 'string' || body.nameRu.trim().length < 2 || body.nameRu.trim().length > 80) {
        throw new BadRequestException('Название класса должно содержать от 2 до 80 символов');
      }
      input.nameRu = body.nameRu.trim();
    }
    if (body.isActive !== undefined) {
      if (typeof body.isActive !== 'boolean') throw new BadRequestException('isActive должен быть логическим значением');
      input.isActive = body.isActive;
    }
    if (!Object.keys(input).length) throw new BadRequestException('Укажите новое название или состояние класса');
    return this.dictionaries.updateCarClass(idValue(id), input);
  }

  @Post('tracks')
  @RequirePermission('dictionary.manage')
  createTrack(@CurrentUser('sub') sub: string, @Body() body: unknown) {
    const { name, city, ...details } = trackInput(body);
    if (!name || !city) throw new BadRequestException('Название трассы и город обязательны');
    return this.dictionaries.createTrack(BigInt(sub), { name, city, ...details });
  }

  @Patch('tracks/:id')
  @RequirePermission('dictionary.manage')
  updateTrack(@CurrentUser('sub') sub: string, @Param('id') id: string, @Body() body: unknown) {
    const input = trackInput(body);
    if (!Object.keys(input).length) throw new BadRequestException('Укажите данные для изменения');
    return this.dictionaries.updateTrack(BigInt(sub), idValue(id), input);
  }
}
