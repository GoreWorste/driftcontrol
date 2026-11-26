const { spawn, spawnSync } = require('node:child_process');
const { resolve } = require('node:path');
const { existsSync } = require('node:fs');
const root = resolve(__dirname, '..');
for (const port of ['3001', '3002', '5173']) {
  spawnSync(process.execPath, [resolve(__dirname, 'kill-port.js'), port], { cwd: root, stdio: 'ignore', windowsHide: true });
}
require('../apps/api/node_modules/dotenv').config({ path: resolve(root, process.env.DRIFT_ENV_FILE || (existsSync(resolve(root, '.env.demo')) ? '.env.demo' : '.env')) });
if (existsSync(resolve(root,'.local-pg/data/PG_VERSION')) && process.env.DATABASE_URL?.includes('127.0.0.1:5433/')) {
  const { binary } = require('./pg-tools.cjs');
  const data = resolve(root,'.local-pg/data');
  const databaseUrl = new URL(process.env.DATABASE_URL);
  const ready = spawnSync(binary('pg_isready'),['-h',databaseUrl.hostname,'-p',databaseUrl.port || '5432'],{stdio:'ignore',windowsHide:true}).status === 0;
  if (!ready) {
    const result=spawnSync(binary('pg_ctl'),['-D',data,'-l',resolve(root,'.local-pg/server.log'),'-o','-h 127.0.0.1 -p 5433','-w','start'],{stdio:'inherit',windowsHide:true});
    if(result.status!==0)process.exit(1);
  }
}
const children = [];
function start(script, args, cwd = root) {
  const child = spawn(process.execPath, [resolve(root, script), ...args], { cwd, env: process.env, stdio: 'inherit', windowsHide: true });
  children.push(child);
  child.on('error', error => { console.error(error.message); stop(1); });
  child.on('exit', code => { if (code) stop(code); });
}
function stop(code = 0) { for (const child of children) child.kill(); process.exit(code); }
process.on('SIGINT', () => stop()); process.on('SIGTERM', () => stop());
start('apps/api/dist/main.js', []);
start('apps/reports/src/server.cjs', []);
start('apps/web/node_modules/vite/bin/vite.js', ['--host','127.0.0.1'], resolve(root,'apps/web'));
console.log('Сайт: http://localhost:5173; API: http://localhost:3001; отчётность: http://127.0.0.1:3002');
