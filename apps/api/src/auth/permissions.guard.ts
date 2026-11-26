import { Injectable, CanActivate, ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { PERMISSION_KEY } from './require-permission.decorator';
import { AuditService } from '../audit/audit.service';

@Injectable()
export class PermissionsGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    private audit: AuditService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const required = this.reflector.get<string[]>(PERMISSION_KEY, context.getHandler());
    if (!required?.length) return true;

    const req = context.switchToHttp().getRequest();
    const userPerms: string[] = req.user?.permissions || [];
    const hasPermission = required.some((p) => userPerms.includes(p));

    if (!hasPermission) {
      await this.audit.log({
        actorId: req.user?.sub ? BigInt(req.user.sub) : null,
        action: 'access.denied',
        objectType: 'permission',
        after: { required, user: req.user?.login },
        ip: req.ip,
        userAgent: req.headers['user-agent'],
      });
      throw new ForbiddenException({
        code: 'FORBIDDEN',
        message: 'Недостаточно прав для выполнения операции',
      });
    }
    return true;
  }
}
