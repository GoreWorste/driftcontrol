import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

const PII_FIELDS = ['phone', 'email', 'birth_date', 'birthDate', 'license_no', 'licenseNo', 'passwordHash'];

@Injectable()
export class AuditService {
  constructor(private prisma: PrismaService) {}

  private maskPii(obj: unknown): unknown {
    if (!obj || typeof obj !== 'object') return obj;
    if (Array.isArray(obj)) return obj.map((i) => this.maskPii(i));
    const result: Record<string, unknown> = {};
    for (const [key, value] of Object.entries(obj as Record<string, unknown>)) {
      if (PII_FIELDS.includes(key) && typeof value === 'string') {
        if (key.includes('phone')) result[key] = value.replace(/(\+7)(\d{3})(\d+)/, '$1***$3');
        else if (key.includes('email')) result[key] = value.replace(/(.).+@/, '$1***@');
        else result[key] = '***';
      } else if (typeof value === 'object') {
        result[key] = this.maskPii(value);
      } else {
        result[key] = value;
      }
    }
    return result;
  }

  async log(data: {
    actorId?: bigint | null;
    action: string;
    objectType: string;
    objectId?: bigint | null;
    before?: unknown;
    after?: unknown;
    reason?: string;
    ip?: string;
    userAgent?: string;
  }) {
    return this.prisma.auditLog.create({
      data: {
        actorId: data.actorId,
        action: data.action,
        objectType: data.objectType,
        objectId: data.objectId,
        before: data.before ? (this.maskPii(data.before) as object) : undefined,
        after: data.after ? (this.maskPii(data.after) as object) : undefined,
        reason: data.reason,
        ip: data.ip,
        userAgent: data.userAgent,
      },
    });
  }

  async findMany(params: { page?: number; size?: number; objectType?: string; infrastructure?: boolean }) {
    const page = params.page || 1;
    const size = Math.min(params.size || 25, 100);
    const where = { ...(params.objectType ? { objectType: params.objectType } : {}), ...(params.infrastructure ? { action: { startsWith: 'dba.' } } : {}) };

    const [items, total] = await Promise.all([
      this.prisma.auditLog.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * size,
        take: size,
        include: { actor: { select: { login: true, fullName: true } } },
      }),
      this.prisma.auditLog.count({ where }),
    ]);

    return {
      items: items.map((i) => ({
        ...i,
        id: i.id.toString(),
        actorId: i.actorId?.toString(),
        objectId: i.objectId?.toString(),
      })),
      total,
      page,
      size,
    };
  }
}
