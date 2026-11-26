const { spawnSync } = require('node:child_process');
const { resolve } = require('node:path');
const { freePort } = require('./kill-port.js');

const root = resolve(__dirname, '..');
const dbCwd = resolve(__dirname, '../packages/db');
const envFile = process.env.DRIFT_ENV_FILE || '.env';
const envPath = resolve(root, envFile);
require(resolve(root, 'apps/api/node_modules/dotenv')).config({ path: envPath });
if (process.env.DATABASE_URL) {
  require('node:fs').writeFileSync(
    resolve(dbCwd, '.env'),
    `DATABASE_URL="${process.env.DATABASE_URL}"\n`,
  );
}

const command = process.argv[2];
const commands = {
  generate: ['prisma', 'generate'],
  migrate: ['prisma', 'migrate', 'deploy'],
  seed: ['tsx', 'prisma/seed-coursework.ts'],
};
if (!commands[command]) throw new Error('Expected generate, migrate, or seed');

const [tool, ...args] = commands[command];
const executable =
  tool === 'prisma'
    ? resolve(__dirname, '../packages/db/node_modules/prisma/build/index.js')
    : resolve(__dirname, '../packages/db/node_modules/tsx/dist/cli.mjs');

function runOnce() {
  return spawnSync(process.execPath, [executable, ...args], {
    cwd: dbCwd,
    env: { ...process.env, DATABASE_URL: process.env.DATABASE_URL },
    stdio: 'inherit',
    windowsHide: true,
  });
}

function stopDevServers() {
  for (const port of ['3001', '3002', '5173']) {
    const killed = freePort(port);
    for (const pid of killed) console.log(`Stopped process ${pid} on port ${port}`);
  }
}

if (command === 'generate') {
  stopDevServers();
  let last = runOnce();
  let attempt = 1;
  while (last.status !== 0 && attempt < 4) {
    attempt += 1;
    console.log(`Prisma generate failed (file lock?). Retry ${attempt}/4 in 3s... Close other run.bat windows.`);
    spawnSync('timeout', ['/t', '3', '/nobreak'], { shell: true, stdio: 'ignore', windowsHide: true });
    stopDevServers();
    last = runOnce();
  }
  process.exit(last.status ?? 1);
}

if (command === 'migrate' || command === 'seed') {
  stopDevServers();
}

const result = runOnce();
process.exit(result.status ?? 1);
