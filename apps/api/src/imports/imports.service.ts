import { ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

type CsvLine = { rowNumber: number; fields: string[]; error?: string };
type StagedRow = { rowNumber: number; stageId: bigint | null; driverId: bigint | null; carId: bigint | null; carNumber: number | null; error: string | null };
type QueryDb = PrismaService | Prisma.TransactionClient;

function parseLine(line: string): string[] | null {
  const values: string[] = [];
  let value = '';
  let quoted = false;
  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (ch === '"') {
      if (quoted && line[i + 1] === '"') { value += '"'; i++; }
      else if (quoted) quoted = false;
      else if (value.length === 0) quoted = true;
      else return null;
    } else if (ch === ',' && !quoted) {
      values.push(value.trim()); value = '';
    } else value += ch;
  }
  if (quoted) return null;
  values.push(value.trim());
  return values;
}

function parseCsv(csv: string): CsvLine[] {
  const physical = csv.replace(/^\uFEFF/, '').split(/\r?\n/);
  const header = parseLine(physical[0] ?? '');
  const expected = ['stage_id', 'driver_license', 'car_vin', 'car_number'];
  if (!header || header.map((v) => v.toLowerCase()).join(',') !== expected.join(',')) {
    throw new ConflictException(`Ожидаемый заголовок: ${expected.join(',')}`);
  }
  const records: CsvLine[] = [];
  for (let i = 1; i < physical.length; i++) {
    if (!physical[i].trim()) continue;
    const fields = parseLine(physical[i]);
    records.push({ rowNumber: i + 1, fields: fields ?? [], ...(fields ? {} : { error: 'Некорректное экранирование CSV' }) });
  }
  if (records.length === 0) throw new ConflictException('В CSV нет строк данных');
  if (records.length > 20_000) throw new ConflictException('Лимит одного задания — 20 000 строк');
  return records;
}

function key(stage: bigint, value: bigint | number) { return `${stage}:${value}`; }

@Injectable()
export class ImportsService {
  constructor(private readonly prisma: PrismaService) {}

  private async validateCsv(db: QueryDb, records: CsvLine[]): Promise<StagedRow[]> {
    const prepared = records.map((record) => {
      const errors: string[] = record.error ? [record.error] : [];
      const [stageText, licenseText, vinText, numberText] = record.fields;
      if (record.fields.length !== 4) errors.push('В строке должно быть ровно 4 поля');
      const stageId = /^\d+$/.test(stageText ?? '') && BigInt(stageText) > 0n ? BigInt(stageText) : null;
      if (!stageId) errors.push('Некорректный stage_id');
      const licenseNo = (licenseText ?? '').trim();
      if (!licenseNo || licenseNo.length > 100) errors.push('Не указан номер лицензии');
      const vin = (vinText ?? '').trim().toUpperCase();
      if (!vin || vin.length > 100) errors.push('Не указан VIN автомобиля');
      const number = /^\d+$/.test(numberText ?? '') ? Number(numberText) : NaN;
      const carNumber = Number.isSafeInteger(number) && number >= 1 && number <= 9999 ? number : null;
      if (carNumber === null) errors.push('Стартовый номер должен быть от 1 до 9999');
      return { record, errors, stageId, licenseNo, vin, carNumber, driverId: null as bigint | null, carId: null as bigint | null };
    });

    const stageIds = [...new Set(prepared.flatMap((r) => r.stageId ? [r.stageId] : []))];
    const licenses = [...new Set(prepared.map((r) => r.licenseNo).filter(Boolean))];
    const vins = [...new Set(prepared.map((r) => r.vin).filter(Boolean))];
    const [stages, drivers, cars] = await Promise.all([
      stageIds.length ? db.stage.findMany({ where: { id: { in: stageIds } } }) : [],
      licenses.length ? db.driver.findMany({ where: { licenseNo: { in: licenses } }, select: { id: true, licenseNo: true, isProfileComplete: true, archivedAt: true } }) : [],
      vins.length ? db.car.findMany({ where: { vin: { in: vins } }, select: { id: true, vin: true, ownerDriverId: true, archivedAt: true } }) : [],
    ]);
    const stageById = new Map(stages.map((s) => [s.id, s]));
    const driverByLicense = new Map(drivers.map((d) => [d.licenseNo, d]));
    const carByVin = new Map(cars.map((c) => [c.vin?.toUpperCase() ?? '', c]));
    const now = Date.now();
    for (const item of prepared) {
      if (item.stageId) {
        const stage = stageById.get(item.stageId);
        if (!stage || stage.archivedAt || stage.status !== 'REGISTRATION_OPEN' || stage.registrationOpensAt.getTime() > now || stage.registrationClosesAt.getTime() < now) item.errors.push('Этап не найден или регистрация закрыта');
      }
      const driver = driverByLicense.get(item.licenseNo);
      if (!driver || driver.archivedAt || !driver.isProfileComplete) item.errors.push('Пилот не найден или профиль не заполнен');
      else item.driverId = driver.id;
      const car = carByVin.get(item.vin);
      if (!car || car.archivedAt || !driver || car.ownerDriverId !== driver.id) item.errors.push('Автомобиль не найден или не принадлежит пилоту');
      else item.carId = car.id;
    }

    const existing = stageIds.length ? await db.application.findMany({
      where: { stageId: { in: stageIds }, archivedAt: null }, select: { stageId: true, driverId: true, carNumber: true },
    }) : [];
    const driverKeys = new Set(existing.map((r) => key(r.stageId, r.driverId)));
    const numberKeys = new Set(existing.map((r) => key(r.stageId, r.carNumber)));
    const newCounts = new Map<bigint, number>();
    for (const item of prepared) {
      if (!item.stageId || !item.driverId || !item.carId || item.carNumber === null) continue;
      const driverKey = key(item.stageId, item.driverId);
      const numberKey = key(item.stageId, item.carNumber);
      if (driverKeys.has(driverKey)) item.errors.push('У пилота уже есть активная заявка на этап');
      if (numberKeys.has(numberKey)) item.errors.push('Стартовый номер уже занят на этапе');
      driverKeys.add(driverKey); numberKeys.add(numberKey);
      newCounts.set(item.stageId, (newCounts.get(item.stageId) ?? 0) + 1);
      if (item.errors.length === 0) {
        const stage = stageById.get(item.stageId)!;
        const existingCount = existing.filter((r) => r.stageId === item.stageId).length;
        if (existingCount + (newCounts.get(item.stageId) ?? 0) > stage.participantsLimit) item.errors.push('Превышен лимит участников этапа');
      }
    }

    return prepared.map((item) => ({
      rowNumber: item.record.rowNumber,
      stageId: item.stageId,
      driverId: item.driverId,
      carId: item.carId,
      carNumber: item.carNumber,
      error: item.errors.length ? item.errors.join('; ').slice(0, 1000) : null,
    }));
  }

  async preview(ownerId: bigint, csv: string) {
    const records = parseCsv(csv);
    const rows = await this.validateCsv(this.prisma, records);
    const errors = rows.filter((r) => r.error);
    const status = errors.length ? 'INVALID' : 'READY';
    const job = await this.prisma.$transaction(async (tx) => {
      const created = await tx.importJob.create({ data: { ownerId, status, totalRows: rows.length, errorCount: errors.length } });
      for (let i = 0; i < rows.length; i += 1000) {
        await tx.importRow.createMany({ data: rows.slice(i, i + 1000).map((r) => ({ ...r, importJobId: created.id })) });
      }
      await tx.auditLog.create({ data: {
        actorId: ownerId, action: 'import.preview', objectType: 'import_job', objectId: created.id,
        after: { status, totalRows: rows.length, errorCount: errors.length },
      } });
      return created;
    });
    return { id: job.id.toString(), status, totalRows: rows.length, validRows: rows.length - errors.length, errorCount: errors.length, errors: errors.slice(0, 200).map(({ rowNumber, error }) => ({ rowNumber, error })) };
  }

  async getJob(id: bigint, userId: bigint, roles: string[]) {
    const job = await this.prisma.importJob.findUnique({ where: { id }, include: { rows: { where: { error: { not: null } }, orderBy: { rowNumber: 'asc' }, take: 200, select: { rowNumber: true, error: true } } } });
    if (!job) throw new NotFoundException('Задание импорта не найдено');
    if (job.ownerId !== userId && !roles.includes('ORGANIZER') && !roles.includes('CHIEF_ORGANIZER')) throw new ForbiddenException();
    return { id: job.id.toString(), status: job.status, totalRows: job.totalRows, processedRows: job.processedRows, errorCount: job.errorCount, createdAt: job.createdAt, startedAt: job.startedAt, finishedAt: job.finishedAt, errors: job.rows };
  }

  async enqueue(id: bigint, userId: bigint, roles: string[]) {
    const job = await this.prisma.importJob.findUnique({ where: { id }, select: { id: true, ownerId: true, status: true } });
    if (!job) throw new NotFoundException('Задание импорта не найдено');
    if (job.ownerId !== userId && !roles.includes('ORGANIZER') && !roles.includes('CHIEF_ORGANIZER')) throw new ForbiddenException();
    const changed = await this.prisma.importJob.updateMany({ where: { id, status: { in: ['READY', 'INVALID'] } }, data: { status: 'QUEUED', processedRows: 0 } });
    if (!changed.count) throw new ConflictException('Задание уже поставлено в очередь или завершено');
    setImmediate(() => void this.applyInBackground(id));
    return { id: id.toString(), status: 'QUEUED', totalRows: 0 };
  }

  private async applyInBackground(id: bigint) {
    try {
      const job = await this.prisma.importJob.update({ where: { id }, data: { status: 'RUNNING', startedAt: new Date() } });
      const staged = await this.prisma.importRow.findMany({ where: { importJobId: id }, orderBy: { rowNumber: 'asc' } });
      const errors = staged.filter((r) => r.error).map((r) => ({ rowNumber: r.rowNumber, error: r.error ?? 'Ошибка валидации' }));

      await this.prisma.$transaction(async (tx) => {
        if (errors.length) throw Object.assign(new Error('В предварительной проверке найдены ошибки'), { importErrors: errors });
        const current = await this.validateStaged(tx, staged);
        const invalid = current.filter((r) => r.error);
        if (invalid.length) throw Object.assign(new Error('Данные изменились после предпросмотра; повторите проверку'), { importErrors: invalid.map((r) => ({ rowNumber: r.rowNumber, error: r.error })) });
        const submitStatus = await tx.applicationStatus.findUniqueOrThrow({ where: { code: 'SUBMITTED' } });
        const applications = current.map((r) => ({ stageId: r.stageId!, driverId: r.driverId!, carId: r.carId!, carNumber: r.carNumber!, statusId: submitStatus.id, submittedAt: new Date() }));
        for (let i = 0; i < applications.length; i += 500) {
          await tx.application.createMany({ data: applications.slice(i, i + 500) });
          await this.prisma.importJob.update({ where: { id }, data: { processedRows: Math.min(i + 500, applications.length) } });
        }
        await tx.importJob.update({ where: { id }, data: { status: 'COMPLETED', processedRows: job.totalRows, errorCount: 0, finishedAt: new Date() } });
        await tx.auditLog.create({ data: {
          actorId: job.ownerId, action: 'import.apply.completed', objectType: 'import_job', objectId: id,
          after: { insertedRows: current.length },
        } });
      });
    } catch (error) {
      const importErrors = (error as { importErrors?: { rowNumber: number; error: string | null }[] }).importErrors;
      const message = importErrors?.[0]?.error ?? 'Транзакция импорта отменена; новые заявки не сохранены';
      await this.prisma.$transaction(async (tx) => {
        if (importErrors?.length) {
          const grouped = new Map<string, number[]>();
          for (const item of importErrors) { const text = item.error ?? 'Ошибка проверки'; grouped.set(text, [...(grouped.get(text) ?? []), item.rowNumber]); }
          for (const [text, rowNumbers] of grouped) await tx.importRow.updateMany({ where: { importJobId: id, rowNumber: { in: rowNumbers } }, data: { error: text } });
        }
        const count = importErrors?.length ?? 1;
        const job = await tx.importJob.update({ where: { id }, data: { status: 'FAILED', processedRows: 0, errorCount: count, finishedAt: new Date() } });
        await tx.auditLog.create({ data: {
          actorId: job.ownerId, action: 'import.apply.rolled_back', objectType: 'import_job', objectId: id,
          after: { insertedRows: 0, errorCount: count, message },
        } });
      });
      if (!(error instanceof Error && 'importErrors' in error)) console.error('Import transaction rolled back', error);
    }
  }

  private async validateStaged(db: QueryDb, rows: Array<Pick<Prisma.ImportRowGetPayload<{}>, 'rowNumber' | 'stageId' | 'driverId' | 'carId' | 'carNumber' | 'error'>>): Promise<StagedRow[]> {
    const staged: StagedRow[] = rows.map((r) => ({ rowNumber: r.rowNumber, stageId: r.stageId, driverId: r.driverId, carId: r.carId, carNumber: r.carNumber, error: r.error }));
    const errors = staged.filter((r) => r.error);
    if (errors.length) return staged;
    const stageIds = [...new Set(staged.map((r) => r.stageId!))];
    const driverIds = [...new Set(staged.map((r) => r.driverId!))];
    const carIds = [...new Set(staged.map((r) => r.carId!))];
    const [stages, drivers, cars, existing] = await Promise.all([
      db.stage.findMany({ where: { id: { in: stageIds } } }),
      db.driver.findMany({ where: { id: { in: driverIds } }, select: { id: true, isProfileComplete: true, archivedAt: true } }),
      db.car.findMany({ where: { id: { in: carIds } }, select: { id: true, ownerDriverId: true, archivedAt: true } }),
      db.application.findMany({ where: { stageId: { in: stageIds }, archivedAt: null }, select: { stageId: true, driverId: true, carNumber: true } }),
    ]);
    const now = Date.now();
    const stageMap = new Map(stages.map((s) => [s.id, s]));
    const driverMap = new Map(drivers.map((d) => [d.id, d]));
    const carMap = new Map(cars.map((c) => [c.id, c]));
    const driverKeys = new Set(existing.map((r) => key(r.stageId, r.driverId)));
    const numberKeys = new Set(existing.map((r) => key(r.stageId, r.carNumber)));
    const existingCount = new Map<bigint, number>();
    for (const r of existing) existingCount.set(r.stageId, (existingCount.get(r.stageId) ?? 0) + 1);
    const incoming = new Map<bigint, number>();
    for (const row of staged) {
      const stage = stageMap.get(row.stageId!); const driver = driverMap.get(row.driverId!); const car = carMap.get(row.carId!);
      if (!stage || stage.archivedAt || stage.status !== 'REGISTRATION_OPEN' || stage.registrationOpensAt.getTime() > now || stage.registrationClosesAt.getTime() < now) row.error = 'Этап недоступен на момент применения';
      if (!driver || driver.archivedAt || !driver.isProfileComplete || !car || car.archivedAt || car.ownerDriverId !== driver.id) row.error = 'Профиль или автомобиль изменился после предпросмотра';
      if (!row.stageId || !row.driverId || row.carNumber === null) row.error = 'В строке отсутствуют обязательные поля';
      if (row.stageId && row.driverId && row.carNumber !== null) {
        const dKey = key(row.stageId, row.driverId); const nKey = key(row.stageId, row.carNumber);
        if (driverKeys.has(dKey)) row.error = 'У пилота уже есть заявка или дубликат в CSV';
        if (numberKeys.has(nKey)) row.error = 'Стартовый номер уже занят или повторяется в CSV';
        driverKeys.add(dKey); numberKeys.add(nKey);
        incoming.set(row.stageId, (incoming.get(row.stageId) ?? 0) + 1);
      }
    }
    for (const row of staged) {
      if (row.stageId && stageMap.has(row.stageId) && (existingCount.get(row.stageId) ?? 0) + (incoming.get(row.stageId) ?? 0) > stageMap.get(row.stageId)!.participantsLimit) row.error = 'Превышен лимит участников этапа';
    }
    return staged;
  }
}
