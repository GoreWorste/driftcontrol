import { Injectable, CanActivate, ExecutionContext, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma/prisma.service';
import { ROLE_PERMISSIONS, AppRole } from '@driftcontrol/shared';

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private jwt: JwtService, private prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const req = context.switchToHttp().getRequest();
    const auth = req.headers.authorization;
    if (!auth?.startsWith('Bearer ')) {
      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Требуется авторизация' });
    }
    try {
      const token = auth.slice(7);
      const payload = this.jwt.verify(token);
      if (typeof payload.sub !== 'string' || !/^[1-9]\d*$/.test(payload.sub)) throw new Error('Invalid subject');
      const user = await this.prisma.user.findUnique({ where: { id: BigInt(payload.sub) }, include: { roles: { include: { role: true } } } });
      if (!user || !user.isActive || user.archivedAt) throw new Error('Inactive user');
      const roles = user.roles.map(r => r.role.code as AppRole);
      req.user = { ...payload, roles, permissions: [...new Set(roles.flatMap(r => ROLE_PERMISSIONS[r] ?? []))] };
      return true;
    } catch {
      throw new UnauthorizedException({ code: 'UNAUTHENTICATED', message: 'Токен недействителен' });
    }
  }
}
