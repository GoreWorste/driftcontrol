const { randomUUID } = require('node:crypto');
const { resolve } = require('node:path');
const { readFile, writeFile, rm } = require('node:fs/promises');
const { readConfig, requireDatabaseUrl } = require('./db-config.cjs');
const { pg, pgEnvironment, backup } = require('./pg-tools.cjs');

async function main() {
  const { env } = readConfig();
  const [command, archive] = process.argv.slice(2);
  if (command === 'backup') return console.log(JSON.stringify(await backup(env), null, 2));
  if (command !== 'restore-test' || !archive) throw new Error('Запуск: node scripts/db-admin.cjs backup | restore-test <dump>');

  const databaseUrl = requireDatabaseUrl(env, 'RESTORE_DATABASE_URL').toString();
  const config = { databaseUrl, pgBin: env.PG_BIN };
  if (pgEnvironment(databaseUrl).PGDATABASE !== 'postgres') {
    throw new Error('RESTORE_DATABASE_URL должен указывать на служебную БД postgres.');
  }
  const { stdout } = await pg('psql', ['-w', '-X', '-tA', '-v', 'ON_ERROR_STOP=1', '-c', `
    SELECT rolname = 'dc_restore_login' AND rolcreatedb AND NOT (rolsuper OR rolcreaterole OR rolbypassrls)
      AND NOT EXISTS (SELECT FROM pg_roles g WHERE g.rolname IN ('dc_app_rw','dc_dba','dc_migrator','dc_backup')
        AND pg_has_role(r.oid,g.oid,'MEMBER'))
    FROM pg_roles r WHERE rolname=current_user`], config);
  if (stdout.trim() !== 't') throw new Error('Восстановление требует отдельную роль dc_restore_login с CREATEDB.');

  const file = resolve(archive);
  await pg('pg_restore', ['--list', file], { pgBin: config.pgBin });
  const database = `dc_restore_${randomUUID().replace(/-/g, '')}`;
  const connArgs = ['--no-password', '--maintenance-db', 'postgres'];
  await pg('createdb', [...connArgs, '--', database], config);
  try {
    // The generated UUID makes both the new database and any cleanup specific to this run.
    await pg('psql', ['-w', '-X', '-v', 'ON_ERROR_STOP=1', '-c', `REVOKE CONNECT, TEMPORARY ON DATABASE "${database}" FROM PUBLIC`], config);
    // Client tools may be newer than the server: pg_dump 17 emits SET transaction_timeout, unknown to PostgreSQL 16.
    const script = `${file}.${database}.sql`;
    try {
      await pg('pg_restore', ['--no-owner', '--no-privileges', '--file', script, '--', file], config);
      const sql = (await readFile(script, 'utf8')).replace(/^SET transaction_timeout = .*$/gm, '');
      await writeFile(script, sql, 'utf8');
      await pg('psql', ['-w', '-X', '-q', '-1', '-v', 'ON_ERROR_STOP=1', '-d', database, '-f', script], config);
    } finally {
      await rm(script, { force: true });
    }
    const counts = await pg('psql', ['-w', '-X', '-v', 'ON_ERROR_STOP=1', '-d', database, '-c',
      'SELECT count(*) AS users FROM public.users; SELECT count(*) AS applications FROM public.applications;'], config);
    console.log(counts.stdout);
    console.log(`Восстановление успешно. Проверочная БД сохранена под именем ${database}.`);
  } catch (error) {
    await pg('dropdb', [...connArgs, '--if-exists', '--', database], config).catch(() => {
      console.error(`Не удалось удалить незавершённую проверочную БД ${database}.`);
    });
    throw error;
  }
}

main().catch((error) => {
  console.error(error.code ? `Утилита PostgreSQL завершилась с кодом ${error.code}.` : error.message);
  if (error.stderr) console.error(String(error.stderr).trim());
  process.exitCode = 1;
});
