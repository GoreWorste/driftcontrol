const assert = require('node:assert/strict');
const { resolve } = require('node:path');
const { writeFileSync, mkdirSync } = require('node:fs');
require('../apps/api/node_modules/dotenv').config({ path: resolve(__dirname, '..', process.env.DRIFT_ENV_FILE || '.env') });
const { PrismaClient } = require('../apps/api/node_modules/@prisma/client');
const db = new PrismaClient();
const base = process.env.TEST_API_URL || 'http://127.0.0.1:3001';
const results = [];
async function measured(name, fn) {
  const start = Date.now();
  const result = await fn();
  results.push({ name, milliseconds: Date.now() - start, ...result });
}
async function api(path, token, method = 'GET', body) {
  const response = await fetch(base + path, {
    method,
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(120000),
  });
  return { status: response.status, body: await response.json() };
}

async function main() {
  const login = await api('/auth/login', null, 'POST', { login: 'organizer', password: 'password123' });
  assert.equal(login.status, 201);
  const token = login.body.accessToken;
  const suffix = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 5)}`.toUpperCase();
  const template = await db.stage.findFirstOrThrow();
  const carClass = await db.carClass.findFirstOrThrow();
  const stage = await db.stage.create({ data: {
    championshipId: template.championshipId, trackId: template.trackId, stageNo: 700000 + Math.floor(Math.random() * 200000),
    name: '10k import rollback test', eventDate: new Date(Date.now() + 86400000 * 3),
    registrationOpensAt: new Date(Date.now() - 86400000), registrationClosesAt: new Date(Date.now() + 86400000),
    participantsLimit: 9999, status: 'REGISTRATION_OPEN',
  } });
  const licenses = Array.from({ length: 9999 }, (_, i) => `IMP-${suffix}-${i + 1}`);
  const vins = Array.from({ length: 9999 }, (_, i) => `IMP${suffix}${String(i + 1).padStart(8, '0')}`);
  let jobId;
  try {
    await measured('Создание временных пилотов и авто', async () => {
      const drivers = licenses.map((licenseNo, i) => ({ firstName: 'Import', lastName: `Pilot${i + 1}`, licenseNo, isProfileComplete: true }));
      const cars = licenses.map((_, i) => ({ ownerDriverId: 0n, make: 'Test', model: 'Car', year: 2020, vin: vins[i], carClassId: carClass.id }));
      await db.driver.createMany({ data: drivers });
      const loaded = await db.driver.findMany({ where: { licenseNo: { in: licenses } }, select: { id: true, licenseNo: true } });
      const idByLicense = new Map(loaded.map((d) => [d.licenseNo, d.id]));
      for (let i = 0; i < cars.length; i++) cars[i].ownerDriverId = idByLicense.get(licenses[i]);
      await db.car.createMany({ data: cars });
      return { pilots: loaded.length };
    });

    const lines = ['stage_id,driver_license,car_vin,car_number'];
    for (let i = 0; i < 9999; i++) lines.push(`${stage.id},${licenses[i]},${vins[i]},${i + 1}`);
    lines.push(`${stage.id},NO-SUCH-LICENSE,NO-SUCH-VIN,9999`);
    const csv = lines.join('\n');
    await measured('Предпросмотр 10 000 строк с ошибкой в последней строке', async () => {
      const preview = await api('/imports/preview', token, 'POST', { csv });
      assert.equal(preview.status, 201, JSON.stringify(preview.body).slice(0, 500));
      assert.equal(preview.body.totalRows, 10000);
      assert.equal(preview.body.errorCount, 1);
      assert.equal(preview.body.errors[0].rowNumber, 10001);
      jobId = preview.body.id;
      return { rows: preview.body.totalRows, errors: preview.body.errorCount, finalErrorLine: preview.body.errors[0].rowNumber };
    });
    await measured('Атомарное применение и откат из-за ошибки', async () => {
      assert.equal(await db.application.count({ where: { stageId: stage.id } }), 0);
      const queued = await api(`/imports/${jobId}/apply`, token, 'POST', {});
      assert.equal(queued.status, 202);
      let job;
      for (let i = 0; i < 120; i++) {
        await new Promise((r) => setTimeout(r, 250));
        const response = await api(`/imports/${jobId}`, token);
        assert.equal(response.status, 200);
        job = response.body;
        if (['FAILED', 'COMPLETED'].includes(job.status)) break;
      }
      assert.equal(job.status, 'FAILED');
      assert.equal(await db.application.count({ where: { stageId: stage.id } }), 0);
      assert(await db.auditLog.count({ where: { objectType: 'import_job', objectId: BigInt(jobId), action: 'import.apply.rolled_back' } }) === 1);
      return { status: job.status, insertedRows: 0, errorCount: job.errorCount };
    });
  } finally {
    if (jobId) await db.importJob.deleteMany({ where: { id: BigInt(jobId) } });
    await db.application.deleteMany({ where: { stageId: stage.id } });
    await db.car.deleteMany({ where: { vin: { in: vins } } });
    await db.driver.deleteMany({ where: { licenseNo: { in: licenses } } });
    await db.stage.delete({ where: { id: stage.id } });
  }
  mkdirSync(resolve(__dirname, '../delivery'), { recursive: true });
  writeFileSync(resolve(__dirname, '../delivery/import-10k-results.json'), JSON.stringify({ date: new Date().toISOString(), results }, null, 2));
  console.log('Import acceptance passed');
}
main().catch((error) => { console.error(error); process.exitCode = 1; }).finally(() => db.$disconnect());
