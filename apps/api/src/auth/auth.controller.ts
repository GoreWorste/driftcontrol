import { Controller, Post, Get, Req, Res, UseGuards, BadRequestException } from '@nestjs/common';
import { Request, Response } from 'express';
import { AuthService } from './auth.service';
import { JwtAuthGuard } from './jwt-auth.guard';
import { PermissionsGuard } from './permissions.guard';
import { RequirePermission } from './require-permission.decorator';
import { CurrentUser } from './current-user.decorator';
import { loginSchema, registerSchema } from '@driftcontrol/shared';

@Controller('auth')
export class AuthController {
  constructor(private auth: AuthService) {}

  @Post('register')
  async register(
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ) {
    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: parsed.error.issues[0].message });
    const { login, email, password, fullName, phone, accountType } = parsed.data;
    if (!login || !email || !password || !fullName) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Заполните все обязательные поля' });
    }
    if (password.length < 8) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Пароль — минимум 8 символов' });
    }

    const result = await this.auth.register(
      { login, email, password, fullName, phone, accountType },
      req.ip,
      req.headers['user-agent'],
    );

    res.cookie('refresh_token', result.refreshToken, {
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'lax',
      maxAge: 7 * 24 * 60 * 60 * 1000,
    });

    return { accessToken: result.accessToken, user: result.user };
  }

  @Post('login')
  async login(
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ) {
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: parsed.error.issues[0].message });
    const { login, password } = parsed.data;
    if (!login || !password) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Укажите логин и пароль' });
    }
    const result = await this.auth.login(
      login,
      password,
      req.ip,
      req.headers['user-agent'],
    );

    res.cookie('refresh_token', result.refreshToken, {
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'lax',
      maxAge: 7 * 24 * 60 * 60 * 1000,
    });

    return { accessToken: result.accessToken, user: result.user };
  }

  @Get('me')
  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermission('account.read_own')
  async me(@CurrentUser('sub') userId: string) {
    return this.auth.me(BigInt(userId));
  }

  @Post('logout')
  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermission('account.read_own')
  async logout(
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
    @CurrentUser('sub') userId: string,
  ) {
    await this.auth.logout(req.cookies?.refresh_token, BigInt(userId));
    res.clearCookie('refresh_token');
    return { success: true };
  }
}
