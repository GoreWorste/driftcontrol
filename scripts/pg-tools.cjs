const { execFile } = require('node:child_process');
const { promisify } = require('node:util');
const { createReadStream, existsSync } = require('node:fs');
const { join, resolve } = require('node:path');
const { mkdir, rename, rm, stat } = require('node:fs/promises');
const { createHash, randomUUID } = require('node:crypto');
const run = promisify(execFile);
function pgEnvironment(databaseUrl) {
  const url = new URL(databaseUrl);
  if (!['postgresql:', 'postgres:'].includes(url.protocol) || !url.hostname || !url.username || url.pathname.length < 2) {
    throw new Error('Укажите отдельный PostgreSQL URL с пользователем и именем базы.');
  }
  const env = {
    ...processEnvironment(),
    PGHOST: url.hostname.replace(/^\[|\]$/g, ''),
    PGPORT: url.port || '5432',
    PGUSER: decodeURIComponent(url.username),
    PGPASSWORD: decodeURIComponent(url.password),
    PGDATABASE: decodeURIComponent(url.pathname.slice(1)),
    PGCONNECT_TIMEOUT: '5',
  };
  if (url.searchParams.has('sslmode')) env.PGSSLMODE = url.searchParams.get('sslmode');
  return env;
}

function processEnvironment() {
  const defaults = new Set(['PATH', 'SYSTEMROOT', 'SYSTEMDRIVE', 'WINDIR', 'TMP', 'TEMP', 'TMPDIR',
    'APPDATA', 'USERPROFILE', 'HOME', 'LANG', 'LC_ALL', 'LD_LIBRARY_PATH']);
  return Object.fromEntries(Object.entries(process.env).filter(([key]) => defaults.has(key.toUpperCase())));
}

function binary(name, pgBin = process.env.PG_BIN) {
  if (pgBin) return join(pgBin, process.platform === 'win32' ? `${name}.exe` : name);
  if (process.platform === 'win32') {
    for (const version of ['17', '16', '18']) {
      const file = `C:/Program Files/PostgreSQL/${version}/bin/${name}.exe`;
      if (existsSync(file)) return file;
    }
  }
  return name;
}

async function pg(name, args, { databaseUrl, pgBin, timeout = 120_000 } = {}) {
  if (!databaseUrl && !(name === 'pg_restore' && args[0] === '--list')) {
    throw new Error('Утилите PostgreSQL необходимо передать отдельный URL соединения.');
  }
  return run(binary(name, pgBin), args, {
    env: databaseUrl ? pgEnvironment(databaseUrl) : processEnvironment(),
    windowsHide: true,
    timeout,
    maxBuffer: 4 * 1024 * 1024,
  });
}

async function backup(config = process.env) {
  const databaseUrl = config.BACKUP_DATABASE_URL;
  if (!databaseUrl) throw new Error('Требуется BACKUP_DATABASE_URL для отдельной роли dc_backup.');
  const pgBin = config.PG_BIN;
  const { stdout } = await pg('psql', ['-w', '-X', '-tA', '-v', 'ON_ERROR_STOP=1', '-c', `
    SELECT NOT (r.rolsuper OR r.rolcreatedb OR r.rolcreaterole OR r.rolbypassrls)
      AND EXISTS (SELECT FROM pg_roles g WHERE g.rolname='dc_backup' AND pg_has_role(r.oid,g.oid,'USAGE'))
      AND NOT EXISTS (SELECT FROM pg_roles g WHERE g.rolname IN ('dc_app_rw','dc_migrator','dc_dba')
        AND pg_has_role(r.oid,g.oid,'MEMBER'))
    FROM pg_roles r WHERE r.rolname=current_user`], { databaseUrl, pgBin });
  if (stdout.trim() !== 't') throw new Error('Резервное копирование требует выделенную роль dc_backup.');

  const directory = resolve(config.BACKUP_DIR || join(__dirname, '../backups'));
  await mkdir(directory, { recursive: true, mode: 0o700 });
  const filePath = join(directory, `driftcontrol_${Date.now()}_${randomUUID()}.dump`);
  const temporaryPath = `${filePath}.part`;
  try {
    await pg('pg_dump', ['--no-password', '--format=custom', '--no-owner', '--enable-row-security',
      '--rows-per-insert=500', '--file', temporaryPath],
      { databaseUrl, pgBin });
    await pg('pg_restore', ['--list', temporaryPath], { pgBin });
    const sizeBytes = (await stat(temporaryPath)).size;
    const hash = createHash('sha256');
    for await (const chunk of createReadStream(temporaryPath)) hash.update(chunk);
    const checksum = hash.digest('hex');
    await rename(temporaryPath, filePath);
    return { filePath, sizeBytes, checksum };
  } finally {
    await rm(temporaryPath, { force: true });
  }
}
module.exports = { pg, pgEnvironment, binary, backup };
