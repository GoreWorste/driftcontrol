const { createServer } = require('node:http');
const { timingSafeEqual } = require('node:crypto');
const { resolve } = require('node:path');
require('dotenv').config({ path: resolve(__dirname, '../../../.env') });
const { PrismaClient } = require('@prisma/client');
const db = new PrismaClient({ datasources: { db: { url: process.env.REPORTS_DATABASE_URL || process.env.DATABASE_URL } } });
const token = process.env.REPORTS_TOKEN || 'local-reports-token';
if (process.env.NODE_ENV === 'production' && token.length < 32) throw new Error('Set REPORTS_TOKEN with at least 32 characters');
function authorized(header = '') {
  const a = Buffer.from(header); const b = Buffer.from(`Bearer ${token}`);
  return a.length === b.length && timingSafeEqual(a, b);
}
const server = createServer(async (req, res) => {
  res.setHeader('content-type', 'application/json; charset=utf-8');
  res.setHeader('cache-control', 'no-store');
  const send = (status, body) => { res.writeHead(status); res.end(JSON.stringify(body)); };
  if (req.method !== 'GET') return send(405, { message: 'Method not allowed' });
  if (!['/health', '/summary'].includes(req.url)) return send(404, { message: 'Not found' });
  if (req.url !== '/health' && !authorized(req.headers.authorization)) return send(401, { message: 'Unauthorized' });
  try {
    // Только чтение и ограничение времени каждого запроса на стороне PostgreSQL.
    const rows = await db.$transaction(async tx => {
      await tx.$executeRaw`SET TRANSACTION READ ONLY`;
      await tx.$executeRaw`SET LOCAL statement_timeout = '2000ms'`;
      if (req.url === '/health') { await tx.$queryRaw`SELECT 1`; return null; }
      return tx.$queryRaw`SELECT status_code AS status, count(*)::int AS count FROM v_applications_registry GROUP BY status_code ORDER BY status_code`;
    }, { timeout: 2500 });
    send(200, req.url === '/health' ? { status: 'ok', service: 'reports' } : { generatedAt: new Date().toISOString(), applicationsByStatus: rows });
  } catch { send(503, { message: 'Database unavailable' }); }
});
server.listen(Number(process.env.REPORTS_PORT || 3002), process.env.REPORTS_HOST || '127.0.0.1', () => console.log('Reports service ready'));
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close(async () => { await db.$disconnect(); process.exit(0); }));
