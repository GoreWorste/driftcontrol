const { spawnSync } = require('node:child_process');
const { randomBytes } = require('node:crypto');
const { writeFileSync } = require('node:fs');
const { resolve } = require('node:path');
const { readConfig, requireDatabaseUrl, logins, root } = require('./db-config.cjs');
const { binary } = require('./pg-tools.cjs');

const roles = {
  APP_DATABASE_URL: 'dc_app_rw',
  DBA_DATABASE_URL: 'dc_dba',
  REPORTS_DATABASE_URL: 'dc_analyst_ro',
  MIGRATION_DATABASE_URL: 'dc_migrator',
  BACKUP_DATABASE_URL: 'dc_backup',
  RESTORE_DATABASE_URL: null,
};

const identifier = (value) => `"${value.replaceAll('"', '""')}"`;
const literal = (value) => `'${value.replaceAll("'", "''")}'`;

function bootstrapUrl(env) {
  // Older local profiles named their deployment credential DATABASE_URL.
  // Only this command uses that legacy setting.
  return requireDatabaseUrl({
    BOOTSTRAP_DATABASE_URL: env.BOOTSTRAP_DATABASE_URL || env.DATABASE_URL,
  }, 'BOOTSTRAP_DATABASE_URL');
}

function psql(url, env, args, input, secrets = []) {
  const executable = env.PG_BIN
    ? resolve(env.PG_BIN, process.platform === 'win32' ? 'psql.exe' : 'psql')
    : binary('psql');
  const result = spawnSync(executable, [
    '--no-psqlrc', '--quiet', '--no-password', '--set', 'ON_ERROR_STOP=1', ...args,
  ], {
    cwd: root, windowsHide: true, encoding: 'utf8', input,
    env: {
      ...process.env,
      PGHOST: url.hostname, PGPORT: url.port || '5432', PGDATABASE: decodeURIComponent(url.pathname.slice(1)),
      PGUSER: decodeURIComponent(url.username), PGPASSWORD: decodeURIComponent(url.password),
      PGSSLMODE: url.searchParams.get('sslmode') || 'prefer',
      PGCONNECT_TIMEOUT: '5', PGCLIENTENCODING: 'UTF8',
    },
  });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    const safe = [...secrets, decodeURIComponent(url.password)].filter(Boolean)
      .reduce((detail, value) => detail.replaceAll(value, '[скрыто]'), result.stderr || '');
    throw new Error(`PostgreSQL завершил настройку с ошибкой.\n${safe.trim()}`);
  }
}

function sqlFile(name) {
  return ['-f', resolve(root, 'packages/db/sql', name)];
}

function provision() {
  const { env, rolesPath } = readConfig();
  const url = bootstrapUrl(env);
  const db = decodeURIComponent(url.pathname.slice(1));
  const urls = {};
  const commands = ["BEGIN", "SET LOCAL standard_conforming_strings = on",
    "SELECT pg_advisory_xact_lock(hashtext('driftcontrol.rbac'))"];
  const secrets = [];
  for (const [key, group] of Object.entries(roles)) {
    const loginName = logins[key];
    if (!env[key] && env.NODE_ENV === 'production') throw new Error(`Задайте ${key} в конфигурации развёртывания.`);
    if (!env[key]) {
      const generated = new URL(url);
      generated.username = loginName;
      generated.password = randomBytes(24).toString('hex');
      if (key === 'RESTORE_DATABASE_URL') generated.pathname = '/postgres';
      generated.searchParams.delete('options');
      env[key] = generated.toString();
    }
    const service = requireDatabaseUrl(env, key);
    if (key !== 'RESTORE_DATABASE_URL' && decodeURIComponent(service.pathname.slice(1)) !== db) {
      throw new Error(`${key} должен указывать на базу, которую настраивает команда.`);
    }
    if (key === 'RESTORE_DATABASE_URL' && service.pathname === url.pathname) {
      throw new Error('RESTORE_DATABASE_URL должен использовать отдельную административную базу, например postgres.');
    }
    const password = decodeURIComponent(service.password);
    if (!password || password === decodeURIComponent(url.password) || secrets.includes(password)) {
      throw new Error(`Выделенной учётной записи ${loginName} нужен отдельный пароль.`);
    }
    const login = identifier(loginName);
    urls[key] = service.toString();
    secrets.push(password);
    commands.push(
      `DO $do$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${loginName}') THEN CREATE ROLE ${login}; END IF; END $do$`,
      `ALTER ROLE ${login} WITH LOGIN NOSUPERUSER NOCREATEROLE ${group ? 'NOCREATEDB' : 'CREATEDB'} INHERIT NOREPLICATION NOBYPASSRLS PASSWORD ${literal(password)}`,
      `DO $membership$
      DECLARE membership record;
      BEGIN
        FOR membership IN
          SELECT parent.rolname AS role_name, issuer.rolname AS grantor_name
            FROM pg_auth_members AS grant_link
            JOIN pg_roles AS parent ON parent.oid = grant_link.roleid
            JOIN pg_roles AS account ON account.oid = grant_link.member
            JOIN pg_roles AS issuer ON issuer.oid = grant_link.grantor
           WHERE account.rolname = '${loginName}'
             AND (parent.rolname <> ${literal(group || '')} OR issuer.rolname <> current_user)
        LOOP
          EXECUTE format('REVOKE %I FROM %I GRANTED BY %I', membership.role_name,
            '${loginName}', membership.grantor_name);
        END LOOP;
      END $membership$`,
    );
    if (group) {
      // The API switches to dc_app_rw for RLS context mode; that role is a subset of its own grants.
      const canAssume = key === 'MIGRATION_DATABASE_URL' || key === 'APP_DATABASE_URL';
      commands.push(`GRANT ${identifier(group)} TO ${login} WITH ADMIN FALSE, INHERIT TRUE, SET ${canAssume}`);
    }
    if (key === 'MIGRATION_DATABASE_URL') {
      commands.push(`ALTER ROLE ${login} IN DATABASE ${identifier(db)} SET role TO 'dc_migrator'`);
    }
  }
  commands.push("COMMIT");
  if (env.NODE_ENV !== 'production') {
    writeFileSync(rolesPath, Object.entries(urls).map(([key, value]) => `${key}=${JSON.stringify(value)}\n`).join(''),
      { encoding: 'utf8', mode: 0o600 });
  }
  psql(url, env, sqlFile('00_roles_privileges.sql'));
  psql(url, env, ['-f', '-'], `${commands.join(';\n')};\n`, secrets);
  psql(url, env, sqlFile('02_migrator_ownership.sql'));
  console.log('Созданы отдельные подключения PostgreSQL для API, отчётов, АБД, миграций и резервного копирования.');
}

function grantRuntime() {
  const { env } = readConfig();
  psql(bootstrapUrl(env), env, sqlFile('01_runtime_privileges.sql'));
}

module.exports = { provision, grantRuntime };
