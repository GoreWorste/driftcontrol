require('../apps/api/node_modules/dotenv').config({ path: require('node:path').join(__dirname, '..', process.env.DRIFT_ENV_FILE || '.env') });
const { pg, pgEnvironment, backup } = require('./pg-tools.cjs');
async function main() {
  if (process.argv[2] === 'backup') return console.log(JSON.stringify(await backup(), null, 2));
  if (process.argv[2] !== 'restore-test' || !process.argv[3]) throw new Error('Usage: node scripts/db-admin.cjs backup | restore-test <dump>');
  const file = require('node:path').resolve(process.argv[3]);
  await pg('pg_restore', ['--list', file]);
  // Восстановление только в новую БД. Исходная база не затрагивается.
  const database = `dc_restore_${Date.now()}`;
  await pg('createdb', ['--no-password', database]);
  await pg('pg_restore', ['--no-password', '--exit-on-error', '--no-owner', '--no-privileges', '--dbname', database, file]);
  const counts = await pg('psql', ['-w', '-X', '-v', 'ON_ERROR_STOP=1', '-d', database, '-c', 'SELECT count(*) AS users FROM users; SELECT count(*) AS applications FROM applications;']);
  console.log(counts.stdout);
  console.log(`Восстановление успешно. Проверочная БД: ${database}. Сохранена для проверки.`);
}
main().catch(error => { console.error('Операция не выполнена:', error.code || error.message); process.exitCode = 1; });
