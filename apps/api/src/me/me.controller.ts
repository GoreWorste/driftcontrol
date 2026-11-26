import { Controller, Get, Patch, Put, Query, Req, UseGuards, BadRequestException } from '@nestjs/common';
import { Request } from 'express';
import { MeService } from './me.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';
import { pageValue } from '../common/input';

@Controller('me')
@UseGuards(JwtAuthGuard)
export class MeController {
  constructor(private me: MeService) {}

  @Get('cabinet')
  cabinet(@CurrentUser('sub') userId: string) {
    return this.me.getCabinet(BigInt(userId));
  }

  @Get('profile')
  profile(@CurrentUser('sub') userId: string) {
    return this.me.getProfile(BigInt(userId));
  }

  @Patch('profile')
  updateProfile(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const { fullName, phone, email } = req.body ?? {};
    if ((fullName !== undefined && (typeof fullName !== 'string' || fullName.trim().length < 2 || fullName.length > 200)) || (phone !== undefined && (typeof phone !== 'string' || phone.length > 32)) || (email !== undefined && (typeof email !== 'string' || email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)))) throw new BadRequestException('Некорректные данные профиля');
    if (fullName === undefined && phone === undefined && email === undefined) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Нет данных для обновления' });
    }
    return this.me.updateProfile(BigInt(userId), { fullName, phone, email });
  }

  @Put('settings')
  updateSettings(@CurrentUser('sub') userId: string, @Req() req: Request) {
    const { theme, locale, dateFormat, pageSize } = req.body ?? {};
    if ((theme !== undefined && !['dark','light'].includes(theme)) || (locale !== undefined && !['ru','en'].includes(locale)) || (dateFormat !== undefined && !['DD.MM.YYYY','YYYY-MM-DD','MM/DD/YYYY'].includes(dateFormat)) || (pageSize !== undefined && (!Number.isInteger(pageSize) || pageSize < 1 || pageSize > 100))) throw new BadRequestException('Некорректные настройки');
    return this.me.updateSettings(BigInt(userId), { theme, locale, dateFormat, pageSize });
  }

  @Patch('driver')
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
  cars(@CurrentUser('sub') userId: string) {
    return this.me.getCars(BigInt(userId));
  }

  @Get('applications')
  applications(
    @CurrentUser('sub') userId: string,
    @Query('page') page?: string,
    @Query('size') size?: string,
  ) {
    return this.me.getApplications(BigInt(userId), pageValue(page, 1), pageValue(size, 25, 100));
  }

  @Get('results')
  results(@CurrentUser('sub') userId: string) {
    return this.me.getResults(BigInt(userId));
  }
}
