import { Injectable, UnauthorizedException, ForbiddenException, ConflictException } from '@nestjs/common';
import { APP_ROLES } from '@driftcontrol/shared';
import { JwtService } from '@nestjs/jwt';
import * as argon2 from 'argon2';
import * as crypto from 'crypto';
import { PrismaService } from '../prisma/prisma.service';
import { AuditService } from '../audit/audit.service';
import { ROLE_PERMISSIONS } from '@driftcontrol/shared';
import type { AppRole } from '@driftcontrol/shared';

const MAX_FAILED_ATTEMPTS = 5;
const LOCK_DURATION_MS = 15 * 60 * 1000;

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
    private audit: AuditService,
  ) {}

  async login(login: string, password: string, ip?: string, userAgent?: string) {
    const user = await this.prisma.user.findUnique({
      where: { login },
      include: {
        roles: { include: { role: true } },
        settings: true,
      },
    });

    if (!user || !user.isActive || user.archivedAt) {
      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Неверный логин или пароль' });
    }

    if (user.lockedUntil && user.lockedUntil > new Date()) {
      throw new ForbiddenException({
        code: 'ACCOUNT_LOCKED',
        message: `Аккаунт заблокирован до ${user.lockedUntil.toLocaleString('ru-RU')}`,
      });
    }

    const valid = await argon2.verify(user.passwordHash, password);
    if (!valid) {
      const attempts = user.failedAttempts + 1;
      const lockedUntil = attempts >= MAX_FAILED_ATTEMPTS
        ? new Date(Date.now() + LOCK_DURATION_MS)
        : null;

      await this.prisma.user.update({
        where: { id: user.id },
        data: { failedAttempts: attempts, lockedUntil },
      });

      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Неверный логин или пароль' });
    }

    await this.prisma.user.update({
      where: { id: user.id },
      data: { failedAttempts: 0, lockedUntil: null, lastLoginAt: new Date() },
    });

    const roles = user.roles.map((r) => r.role.code as AppRole);
    const permissions = new Set<string>();
    roles.forEach((role) => {
      const perms = ROLE_PERMISSIONS[role];
      if (perms) perms.forEach((p) => permissions.add(p));
    });

    const accessToken = this.jwt.sign({
      sub: user.id.toString(),
      login: user.login,
      roles,
      permissions: Array.from(permissions),
    });

    const refreshToken = crypto.randomBytes(32).toString('hex');
    const refreshHash = crypto.createHash('sha256').update(refreshToken).digest('hex');

    await this.prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: refreshHash,
        expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
        ip,
        userAgent,
      },
    });

    await this.audit.log({
      actorId: user.id,
      action: 'auth.login',
      objectType: 'user',
      objectId: user.id,
      after: { login: user.login },
      ip,
      userAgent,
    });

    return {
      accessToken,
      refreshToken,
      user: {
        id: user.id.toString(),
        login: user.login,
        email: user.email,
        fullName: user.fullName,
        roles,
        permissions: Array.from(permissions),
        settings: user.settings
          ? {
              theme: user.settings.theme,
              locale: user.settings.locale,
              dateFormat: user.settings.dateFormat,
              pageSize: user.settings.pageSize,
              defaultFilters: user.settings.defaultFilters,
            }
          : null,
      },
    };
  }

  async register(
    data: { login: string; email: string; password: string; fullName: string; phone?: string },
    ip?: string,
    userAgent?: string,
  ) {
    const existing = await this.prisma.user.findFirst({
      where: { OR: [{ login: data.login }, { email: data.email }] },
    });
    if (existing) {
      throw new ConflictException({
        code: 'ALREADY_EXISTS',
        message: existing.login === data.login ? 'Логин уже занят' : 'Email уже используется',
      });
    }

    const passwordHash = await argon2.hash(data.password, { type: argon2.argon2id });
    const driverRole = await this.prisma.role.findUnique({ where: { code: APP_ROLES.DRIVER } });
    if (!driverRole) throw new ConflictException({ code: 'CONFIG_ERROR', message: 'Роль пилота не настроена' });

    const nameParts = data.fullName.trim().split(/\s+/);
    const lastName = nameParts[0];
    const firstName = nameParts.slice(1).join(' ') || lastName;

    const user = await this.prisma.user.create({
      data: {
        login: data.login,
        email: data.email,
        fullName: data.fullName,
        phone: data.phone,
        passwordHash,
        settings: { create: { theme: 'dark', locale: 'ru' } },
        roles: { create: { roleId: driverRole.id } },
        driver: {
          create: {
            firstName,
            lastName,
            isProfileComplete: false,
          },
        },
      },
    });

    await this.audit.log({
      actorId: user.id,
      action: 'auth.register',
      objectType: 'user',
      objectId: user.id,
      after: { login: user.login },
      ip,
      userAgent,
    });

    return this.login(data.login, data.password, ip, userAgent);
  }

  async me(userId: bigint) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        roles: { include: { role: true } },
        settings: true,
      },
    });
    if (!user) throw new UnauthorizedException();

    const roles = user.roles.map((r) => r.role.code as AppRole);
    const permissions = new Set<string>();
    roles.forEach((role) => {
      const perms = ROLE_PERMISSIONS[role];
      if (perms) perms.forEach((p) => permissions.add(p));
    });

    return {
      id: user.id.toString(),
      login: user.login,
      email: user.email,
      fullName: user.fullName,
      roles,
      permissions: Array.from(permissions),
      settings: user.settings
        ? {
            theme: user.settings.theme,
            locale: user.settings.locale,
            dateFormat: user.settings.dateFormat,
            pageSize: user.settings.pageSize,
            defaultFilters: user.settings.defaultFilters,
          }
        : null,
    };
  }

  async logout(refreshToken: string, userId?: bigint) {
    if (refreshToken) {
      const hash = crypto.createHash('sha256').update(refreshToken).digest('hex');
      await this.prisma.refreshToken.updateMany({
        where: { tokenHash: hash },
        data: { revokedAt: new Date() },
      });
    }
    if (userId) {
      await this.audit.log({
        actorId: userId,
        action: 'auth.logout',
        objectType: 'user',
        objectId: userId,
      });
    }
  }
}
