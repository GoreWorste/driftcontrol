const { execFile } = require('node:child_process');
const { promisify } = require('node:util');
const { existsSync } = require('node:fs');
const { join, resolve } = require('node:path');
const { mkdir, stat, readFile } = require('node:fs/promises');
const { createHash, randomUUID } = require('node:crypto');
const run = promisify(execFile);
function pgEnvironment(databaseUrl = process.env.DATABASE_URL) {
  const url = new URL(databaseUrl);
  const env = { ...process.env, PGHOST: url.hostname, PGPORT: url.port || '5432', PGUSER: decodeURIComponent(url.username), PGPASSWORD: decodeURIComponent(url.password), PGDATABASE: url.pathname.slice(1), PGCONNECT_TIMEOUT: '5' };
  if (url.searchParams.has('sslmode')) env.PGSSLMODE = url.searchParams.get('sslmode');
  return env;
}
function binary(name) {
  if (process.env.PG_BIN) return join(process.env.PG_BIN, process.platform === 'win32' ? `${name}.exe` : name);
  if (process.platform === 'win32') {
    for (const version of ['17', '16', '18']) {
      const file = `C:/Program Files/PostgreSQL/${version}/bin/${name}.exe`;
      if (existsSync(file)) return file;
    }
  }
  return name;
}
async function pg(name, args, options = {}) {
  return run(binary(name), args, { env: pgEnvironment(), windowsHide: true, timeout: 120000, maxBuffer: 4 * 1024 * 1024, ...options });
}
async function backup() {
  const directory = resolve(process.env.BACKUP_DIR || join(__dirname, '../backups'));
  await mkdir(directory, { recursive: true });
  const filePath = join(directory, `driftcontrol_${Date.now()}_${randomUUID()}.dump`);
  await pg('pg_dump', ['--no-password', '--format=custom', '--no-owner', '--file', filePath]);
  await pg('pg_restore', ['--list', filePath]);
  const sizeBytes = (await stat(filePath)).size;
  const checksum = createHash('sha256').update(await readFile(filePath)).digest('hex');
  return { filePath, sizeBytes, checksum };
}
module.exports = { pg, pgEnvironment, binary, backup };
