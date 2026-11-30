const { existsSync, readFileSync } = require('node:fs');
const { basename, dirname, resolve } = require('node:path');
const { parse } = require('../apps/api/node_modules/dotenv');

const root = resolve(__dirname, '..');
const logins = {
  APP_DATABASE_URL: 'dc_app_login',
  DBA_DATABASE_URL: 'dc_dba_login',
  REPORTS_DATABASE_URL: 'dc_analyst_login',
  MIGRATION_DATABASE_URL: 'dc_migrate_login',
  BACKUP_DATABASE_URL: 'dc_backup_login',
  RESTORE_DATABASE_URL: 'dc_restore_login',
};

function readConfig(defaultFile = '.env') {
  const basePath = resolve(root, process.env.DRIFT_ENV_FILE || defaultFile);
  const rolesPath = resolve(root, process.env.DRIFT_RBAC_ENV_FILE ||
    resolve(dirname(basePath), `${basename(basePath)}.rbac`));
  const base = existsSync(basePath) ? parse(readFileSync(basePath)) : {};
  const roles = existsSync(rolesPath) ? parse(readFileSync(rolesPath)) : {};
  return { env: { ...base, ...roles, ...process.env }, rolesPath };
}

function requireDatabaseUrl(env, key) {
  if (!env[key]) throw new Error(`Задайте ${key} или выполните pnpm db:setup для локальной базы.`);
  let url;
  try {
    url = new URL(env[key]);
  } catch {
    throw new Error(`Некорректный URL в ${key}.`);
  }
  if (!['postgres:', 'postgresql:'].includes(url.protocol) || !url.hostname || url.pathname === '/') {
    throw new Error(`Укажите PostgreSQL и имя базы в ${key}.`);
  }
  if (logins[key] && decodeURIComponent(url.username) !== logins[key]) {
    throw new Error(`Для ${key} нужна выделенная учётная запись ${logins[key]}.`);
  }
  return url;
}

function loadServiceEnv(service) {
  const { env } = readConfig();
  const groups = {
    api: ['APP_DATABASE_URL', 'DBA_DATABASE_URL', 'BACKUP_DATABASE_URL', 'JWT_SECRET',
      'JWT_ACCESS_EXPIRES', 'JWT_REFRESH_EXPIRES', 'API_PORT', 'CORS_ORIGIN',
      'REPORTS_URL', 'REPORTS_TOKEN', 'PG_BIN', 'BACKUP_DIR'],
    reports: ['REPORTS_DATABASE_URL', 'REPORTS_TOKEN', 'REPORTS_PORT', 'REPORTS_HOST'],
  };
  for (const key of groups[service]) {
    if (env[key] !== undefined) process.env[key] = env[key];
  }
  if (service === 'api') {
    process.env.DATABASE_URL = requireDatabaseUrl(env, 'APP_DATABASE_URL').toString();
    requireDatabaseUrl(env, 'DBA_DATABASE_URL');
  } else {
    requireDatabaseUrl(env, 'REPORTS_DATABASE_URL');
  }
}

module.exports = { readConfig, requireDatabaseUrl, loadServiceEnv, logins, root };
