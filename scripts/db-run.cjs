const { spawnSync } = require('node:child_process');
const { resolve } = require('node:path');
const { freePort } = require('./kill-port.js');
const { readConfig, requireDatabaseUrl, root } = require('./db-config.cjs');
const { provision, grantRuntime } = require('./db-rbac.cjs');

const dbCwd = resolve(__dirname, '../packages/db');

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
  const { env } = readConfig();
  // Prisma CLI expects DATABASE_URL. Only the isolated deploy command receives it.
  const connection = command === 'generate' ? {} : {
    DATABASE_URL: requireDatabaseUrl(env, 'MIGRATION_DATABASE_URL').toString(),
  };
  return spawnSync(process.execPath, [executable, ...args], {
    cwd: dbCwd,
    env: { ...process.env, ...connection },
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

try {
  if (command === 'migrate') provision();
  const result = runOnce();
  if (result.error) throw result.error;
  if (result.status !== 0) process.exit(result.status ?? 1);
  if (command === 'migrate') grantRuntime();
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
