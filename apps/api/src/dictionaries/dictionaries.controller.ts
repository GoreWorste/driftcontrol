import { BadRequestException, Body, Controller, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { idValue } from '../common/input';
import { DictionariesService } from './dictionaries.service';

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
}
