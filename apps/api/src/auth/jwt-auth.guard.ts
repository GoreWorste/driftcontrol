import { Injectable, CanActivate, ExecutionContext, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma/prisma.service';
import { ROLE_PERMISSIONS, authenticatedRole } from '@driftcontrol/shared';

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private jwt: JwtService, private prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const req = context.switchToHttp().getRequest();
    const auth = req.headers.authorization;
    if (!auth?.startsWith('Bearer ')) {
      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Требуется авторизация' });
    }
    let sub: string;
    try {
      const payload = this.jwt.verify(auth.slice(7), { algorithms: ['HS256'] });
      if (typeof payload.sub !== 'string' || !/^[1-9]\d{0,17}$/.test(payload.sub)) throw new Error('Invalid subject');
      sub = payload.sub;
    } catch {
      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Токен недействителен' });
    }
    const user = await this.prisma.user.findUnique({
      where: { id: BigInt(sub) },
      select: { login: true, isActive: true, archivedAt: true, roles: { select: { role: { select: { code: true } } } } },
    });
    const role = user && authenticatedRole(user.roles.map((link) => link.role.code));
    if (!user || !user.isActive || user.archivedAt || !role) {
      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Доступ этой учётной записи отключён' });
    }
    req.user = { sub, login: user.login, roles: [role], permissions: ROLE_PERMISSIONS[role] };
    return true;
  }
}
