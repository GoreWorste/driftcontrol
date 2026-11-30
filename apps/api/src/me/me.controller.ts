import { Body, Controller, Delete, Get, Param, Patch, Post, Put, Query, Req, UseGuards, BadRequestException } from '@nestjs/common';
import { Request } from 'express';
import { MeService } from './me.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';
import { idValue, pageValue } from '../common/input';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';
import { applicationReadPermissions } from '../common/business-scope';

@Controller('me')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class MeController {
  constructor(private me: MeService) {}

  @Get('cabinet')
  @RequirePermission('account.read_own')
  cabinet(@CurrentUser('sub') userId: string) {
    return this.me.getCabinet(BigInt(userId));
  }

  @Get('profile')
  @RequirePermission('account.read_own')
  profile(@CurrentUser('sub') userId: string) {
    return this.me.getProfile(BigInt(userId));
  }

  @Patch('profile')
  @RequirePermission('account.update_own')
  updateProfile(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const { fullName, phone, email } = req.body ?? {};
    if ((fullName !== undefined && (typeof fullName !== 'string' || fullName.trim().length < 2 || fullName.length > 200)) || (phone !== undefined && (typeof phone !== 'string' || phone.length > 32)) || (email !== undefined && (typeof email !== 'string' || email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)))) throw new BadRequestException('Некорректные данные профиля');
    if (fullName === undefined && phone === undefined && email === undefined) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Нет данных для обновления' });
    }
    return this.me.updateProfile(BigInt(userId), { fullName, phone, email });
  }

  @Put('settings')
  @RequirePermission('account.update_own')
  updateSettings(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const { theme, locale, dateFormat, pageSize } = req.body ?? {};
    if ((theme !== undefined && !['dark','light'].includes(theme)) || (locale !== undefined && !['ru','en'].includes(locale)) || (dateFormat !== undefined && !['DD.MM.YYYY','YYYY-MM-DD','MM/DD/YYYY'].includes(dateFormat)) || (pageSize !== undefined && (!Number.isInteger(pageSize) || pageSize < 1 || pageSize > 100))) throw new BadRequestException('Некорректные настройки');
    return this.me.updateSettings(BigInt(userId), { theme, locale, dateFormat, pageSize });
  }

  @Patch('driver')
  @RequirePermission('driver.update_own')
  updateDriver(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const { firstName, lastName, birthDate, licenseNo, city, experienceYears } = req.body ?? {};
    for (const value of [firstName,lastName,licenseNo,city]) if (value !== undefined && (typeof value !== 'string' || value.length > 100)) throw new BadRequestException('Некорректные данные пилота');
    if (birthDate !== undefined && (typeof birthDate !== 'string' || (birthDate !== '' && (!/^\d{4}-\d{2}-\d{2}$/.test(birthDate) || Number.isNaN(Date.parse(birthDate)))))) throw new BadRequestException('Некорректная дата рождения');
    if (experienceYears !== undefined && (!Number.isInteger(experienceYears) || experienceYears < 0 || experienceYears > 80)) throw new BadRequestException('Некорректный стаж');
    return this.me.updateDriver(BigInt(userId), {
      firstName,
      lastName,
      birthDate,
      licenseNo,
      city,
      experienceYears,
    });
  }

  @Get('cars')
  @RequirePermission('car.read_own')
  cars(@CurrentUser('sub') userId: string) {
    return this.me.getCars(BigInt(userId));
  }

  @Get('cars/classes')
  @RequirePermission('car.read_own')
  carClasses() {
    return this.me.getCarClasses();
  }

  @Post('cars')
  @RequirePermission('car.write_own')
  createCar(@CurrentUser('sub') userId: string, @Body() body: Record<string, unknown>) {
    return this.me.saveCar(BigInt(userId), this.carInput(body));
  }

  @Put('cars/:id')
  @RequirePermission('car.write_own')
  updateCar(@CurrentUser('sub') userId: string, @Param('id') id: string, @Body() body: Record<string, unknown>) {
    return this.me.saveCar(BigInt(userId), this.carInput(body), idValue(id));
  }

  @Delete('cars/:id')
  @RequirePermission('car.write_own')
  archiveCar(@CurrentUser('sub') userId: string, @Param('id') id: string) {
    return this.me.archiveCar(BigInt(userId), idValue(id));
  }

  private carInput(body: Record<string, unknown> | undefined) {
    const { make, model, year, vin, carClassId } = body ?? {};
    if (typeof make !== 'string' || !make.trim() || make.trim().length > 80 ||
        typeof model !== 'string' || !model.trim() || model.trim().length > 80 ||
        typeof year !== 'number' || !Number.isInteger(year) || year < 1900 || year > new Date().getUTCFullYear() + 1 ||
        typeof carClassId !== 'string' ||
        (vin !== undefined && vin !== null && (typeof vin !== 'string' || !/^[A-Z0-9]{0,32}$/i.test(vin.trim())))) {
      throw new BadRequestException('Проверьте марку, модель, год, класс и VIN автомобиля');
    }
    return {
      make: make.trim(), model: model.trim(), year, carClassId: idValue(carClassId),
      vin: typeof vin === 'string' ? vin.trim().toUpperCase() || null : null,
    };
  }

  @Get('applications')
  @RequirePermission(...applicationReadPermissions)
  applications(
    @CurrentUser('sub') userId: string,
    @Query('page') page?: string,
    @Query('size') size?: string,
  ) {
    return this.me.getApplications(BigInt(userId), pageValue(page, 1), pageValue(size, 25, 100));
  }

  @Get('results')
  @RequirePermission('result.read_own')
  results(@CurrentUser('sub') userId: string) {
    return this.me.getResults(BigInt(userId));
  }
}
