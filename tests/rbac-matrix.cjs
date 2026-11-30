// Снимает фактическую матрицу «роль × эндпоинт → HTTP-статус» с работающего API.
const { writeFileSync, mkdirSync } = require('node:fs');
const { resolve } = require('node:path');

const base = process.env.TEST_API_URL || 'http://127.0.0.1:3001';
const roles = { 'Гость': null, 'Пилот': 'driver1', 'Судья': 'judge', 'Организатор': 'organizer', 'Главный организатор': 'chief', 'Администратор БД': 'dba' };
const endpoints = [
  ['GET', '/public'], ['GET', '/stages'], ['GET', '/applications'], ['GET', '/me/applications'],
  ['GET', '/judging/assignments'], ['GET', '/dictionaries'], ['GET', '/audit'],
  ['GET', '/dba/health'], ['GET', '/dba/privileges'], ['POST', '/dba/backups'],
  ['POST', '/stages'], ['POST', '/dictionaries/tracks'],
];

async function token(login) {
  const response = await fetch(`${base}/auth/login`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ login, password: 'password123' }) });
  if (!response.ok) throw new Error(`login ${login}: ${response.status}`);
  return (await response.json()).accessToken;
}

async function main() {
  const matrix = {};
  for (const [label, login] of Object.entries(roles)) {
    const auth = login ? { authorization: `Bearer ${await token(login)}` } : {};
    matrix[label] = {};
    for (const [method, path] of endpoints) {
      // Пустое тело: для разрешённых POST ожидается 400 (валидация), для запрещённых — 401/403 до валидации.
      const response = await fetch(base + path, { method, headers: { ...auth, 'content-type': 'application/json' }, body: method === 'GET' ? undefined : '{}' });
      if (method === 'POST' && path === '/dba/backups' && response.status < 300) await response.arrayBuffer();
      matrix[label][`${method} ${path}`] = response.status;
    }
  }
  mkdirSync(resolve(__dirname, '../delivery'), { recursive: true });
  writeFileSync(resolve(__dirname, '../delivery/rbac-matrix.json'), JSON.stringify({ date: new Date().toISOString(), endpoints: endpoints.map(([m, p]) => `${m} ${p}`), matrix }, null, 2));
  console.table(matrix);
}
main().catch((error) => { console.error(error.message); process.exitCode = 1; });
