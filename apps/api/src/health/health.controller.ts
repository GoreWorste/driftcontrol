import { Controller, Get, ServiceUnavailableException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

type DbHost = { host: string; port: string; database: string };

function parseDatabaseUrl(url: string | undefined): DbHost | null {
  if (!url) return null;
  try {
    const parsed = new URL(url);
    const database = parsed.pathname.replace(/^\//, '').split('?')[0] || 'driftcontrol';
    return {
      host: parsed.hostname || 'localhost',
      port: parsed.port || '5432',
      database,
    };
  } catch {
    return null;
  }
}

@Controller('health')
export class HealthController {
  constructor(private prisma: PrismaService) {}

  @Get()
  async health() {
    const started = Date.now();
    const dbMeta = parseDatabaseUrl(process.env.DATABASE_URL);

    try {
      const ping = await this.prisma.$queryRaw<{ ok: number }[]>`SELECT 1 AS ok`;
      if (!ping?.[0]?.ok) throw new Error('Ping failed');

      const [users, stages, applications, championships, migrations] = await Promise.all([
        this.prisma.user.count(),
        this.prisma.stage.count({ where: { archivedAt: null } }),
        this.prisma.application.count({ where: { archivedAt: null } }),
        this.prisma.championship.count({ where: { archivedAt: null } }),
        this.prisma.$queryRaw<{ count: bigint }[]>`
          SELECT COUNT(*)::bigint AS count FROM _prisma_migrations WHERE finished_at IS NOT NULL
        `,
      ]);

      const versionRows = await this.prisma.$queryRaw<{ version: string }[]>`SELECT version()`;
      const pgVersion = versionRows[0]?.version?.split(' ')[0] ?? 'PostgreSQL';

      return {
        status: 'ok',
        service: 'driftcontrol-api',
        database: {
          connected: true,
          provider: 'postgresql',
          host: dbMeta?.host ?? 'localhost',
          port: dbMeta?.port ?? '5432',
          name: dbMeta?.database ?? 'driftcontrol',
          latencyMs: Date.now() - started,
          serverVersion: pgVersion,
          migrationsApplied: Number(migrations[0]?.count ?? 0),
          tableCounts: {
            users,
            stages,
            applications,
            championships,
          },
        },
        checkedAt: new Date().toISOString(),
        adminerUrl: 'http://127.0.0.1:8080',
        hints: {
          adminerLogin: 'Система: PostgreSQL, сервер: postgres, пользователь: driftcontrol, пароль: driftcontrol, БД: driftcontrol',
        },
      };
    } catch (error) {
      throw new ServiceUnavailableException({
        status: 'unavailable',
        service: 'driftcontrol-api',
        database: {
          connected: false,
          host: dbMeta?.host ?? null,
          port: dbMeta?.port ?? null,
          name: dbMeta?.database ?? null,
          error: error instanceof Error ? error.message : 'Database unreachable',
        },
        checkedAt: new Date().toISOString(),
        hints: {
          fix: 'Запустите Docker и run-adminer-demo.bat или pnpm adminer:up && pnpm db:setup',
        },
      });
    }
  }
}
