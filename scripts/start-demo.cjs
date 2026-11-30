const { spawn, spawnSync } = require('node:child_process');
const { resolve } = require('node:path');
const { existsSync } = require('node:fs');
const { readConfig } = require('./db-config.cjs');
const root = resolve(__dirname, '..');
process.env.DRIFT_ENV_FILE ||= existsSync(resolve(root, '.env.demo')) ? '.env.demo' : '.env';
const { env: config } = readConfig();
const bootstrap = config.BOOTSTRAP_DATABASE_URL || config.DATABASE_URL;
if (existsSync(resolve(root,'.local-pg/data/PG_VERSION')) && bootstrap?.includes('127.0.0.1:5433/')) {
  const { binary } = require('./pg-tools.cjs');
  const data = resolve(root,'.local-pg/data');
  const databaseUrl = new URL(bootstrap);
  const ready = spawnSync(binary('pg_isready'),['-h',databaseUrl.hostname,'-p',databaseUrl.port || '5432'],{stdio:'ignore',windowsHide:true}).status === 0;
  if (!ready) {
    const result=spawnSync(binary('pg_ctl'),['-D',data,'-l',resolve(root,'.local-pg/server.log'),'-o','-h 127.0.0.1 -p 5433','-w','start'],{stdio:'inherit',windowsHide:true});
    if(result.status!==0)process.exit(1);
  }
}
if (!process.argv.includes('--skip-setup') && bootstrap) {
  const result = spawnSync(process.execPath, [resolve(root, 'scripts/db-run.cjs'), 'migrate'], {
    cwd: root, stdio: 'inherit', windowsHide: true,
  });
  if (result.status !== 0) process.exit(result.status ?? 1);
}
if (!existsSync(resolve(root, 'apps/api/dist/main.js'))) {
  console.error('Соберите проект командой pnpm build.');
  process.exit(1);
}
const children = [];
const { BOOTSTRAP_DATABASE_URL, MIGRATION_DATABASE_URL, RESTORE_DATABASE_URL, DATABASE_URL, ...runtimeEnv } = process.env;
function start(script, args, cwd = root) {
  const child = spawn(process.execPath, [resolve(root, script), ...args], { cwd, env: runtimeEnv, stdio: 'inherit', windowsHide: true });
  children.push(child);
  child.on('error', error => { console.error(error.message); stop(1); });
  child.on('exit', code => stop(code ?? 1));
}
function stop(code = 0) { for (const child of children) child.kill(); process.exit(code); }
process.on('SIGINT', () => stop()); process.on('SIGTERM', () => stop());
start('apps/api/dist/main.js', []);
start('apps/reports/src/server.cjs', []);
if (!process.argv.includes('--no-web')) {
  start('apps/web/node_modules/vite/bin/vite.js', ['--host','127.0.0.1', '--strictPort'], resolve(root,'apps/web'));
}
console.log('Сайт: http://localhost:5173; API: http://localhost:3001; отчётность: http://127.0.0.1:3002');
