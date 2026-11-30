const { basename } = require('node:path');
const { PrismaClient } = require('../apps/api/node_modules/@prisma/client');
const { readConfig, requireDatabaseUrl } = require('./db-config.cjs');
const { backup } = require('./pg-tools.cjs');

const { env } = readConfig();
const db = new PrismaClient({ datasourceUrl: requireDatabaseUrl(env, 'DBA_DATABASE_URL').toString() });
const intervalMs = 24 * 60 * 60 * 1000;
let timer;
let stopping = false;
let operation;

async function recordBackup() {
  const [role] = await db.$queryRaw`
    SELECT NOT (r.rolsuper OR r.rolcreatedb OR r.rolcreaterole OR r.rolbypassrls)
      AND EXISTS (SELECT FROM pg_roles g WHERE g.rolname='dc_dba' AND pg_has_role(r.oid,g.oid,'USAGE'))
      AND NOT EXISTS (SELECT FROM pg_roles g WHERE g.rolname IN ('dc_app_rw','dc_migrator','dc_backup')
        AND pg_has_role(r.oid,g.oid,'MEMBER')) AS allowed
    FROM pg_roles r WHERE r.rolname=current_user`;
  if (!role?.allowed) throw new Error('Журнал копирования требует отдельную роль dc_dba.');
  const artifact = await backup(env);
  await db.$transaction(async (tx) => {
    const row = await tx.dbaBackup.create({
      data: {
        backupType: 'FULL', filePath: artifact.filePath, sizeBytes: BigInt(artifact.sizeBytes),
        checksum: artifact.checksum, status: 'COMPLETED',
      },
    });
    await tx.$executeRaw`
      INSERT INTO public.audit_log (action, object_type, object_id, "after")
      VALUES ('dba.backup.scheduled', 'backup', ${row.id}, ${JSON.stringify({ file: basename(row.filePath) })}::jsonb)`;
  });
}

async function tick() {
  operation = recordBackup();
  try {
    await operation;
    console.log(new Date().toISOString(), 'Резервная копия создана.');
  } catch {
    console.error(new Date().toISOString(), 'Плановая копия не создана. Проверьте выделенные подключения и каталог копий.');
  }
  if (!stopping) timer = setTimeout(tick, intervalMs);
}

async function stop() {
  stopping = true;
  clearTimeout(timer);
  await operation?.catch(() => {});
  await db.$disconnect();
}

process.once('SIGINT', stop);
process.once('SIGTERM', stop);
void tick();
