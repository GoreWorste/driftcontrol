import { PrismaClient } from '@prisma/client';
import * as argon2 from 'argon2';
import { ROLE_PERMISSIONS } from '../../shared/src/permissions';
import { ROLE_LABELS, AppRole } from '../../shared/src/roles';
const db = new PrismaClient();
async function main() {
  const passwordHash = await argon2.hash('password123', { type: argon2.argon2id });
  for (const [code, permissions] of Object.entries(ROLE_PERMISSIONS)) {
    const role = await db.role.upsert({ where: { code }, update: {}, create: { code, name: ROLE_LABELS[code as AppRole], isSystem: true } });
    await db.rolePermission.deleteMany({ where: { roleId: role.id } });
    for (const code of permissions) {
      const permission = await db.permission.upsert({ where: { code }, update: {}, create: { code, object: code.split('.')[0], action: code.split('.').slice(1).join('.') } });
      await db.rolePermission.upsert({ where: { roleId_permissionId: { roleId: role.id, permissionId: permission.id } }, update: {}, create: { roleId: role.id, permissionId: permission.id } });
    }
  }
  const PILOTS = 134;
  const accounts: [string, string][] = [
    ['dba', 'DBA'], ['dba2', 'DBA'], ['chief', 'CHIEF_ORGANIZER'], ['chief2', 'CHIEF_ORGANIZER'],
    ['organizer', 'ORGANIZER'], ['organizer2', 'ORGANIZER'], ['organizer3', 'ORGANIZER'], ['guest', 'GUEST'],
    ['judge', 'JUDGE'],
  ];
  for (let i = 2; i <= 8; i++) accounts.push([`judge${i}`, 'JUDGE']);
  for (let i = 1; i <= PILOTS; i++) accounts.push([`driver${i}`, 'DRIVER']);
  const firstNames = ['Алексей', 'Дмитрий', 'Сергей', 'Максим', 'Иван', 'Артём', 'Никита', 'Егор', 'Кирилл', 'Роман', 'Павел', 'Михаил'];
  const lastNames = ['Иванов', 'Смирнов', 'Кузнецов', 'Попов', 'Васильев', 'Петров', 'Соколов', 'Михайлов', 'Новиков', 'Фёдоров', 'Морозов', 'Волков', 'Алексеев', 'Лебедев', 'Семёнов', 'Егоров', 'Павлов'];
  const personName = (n: number) => `${lastNames[n % lastNames.length]} ${firstNames[(n * 7) % firstNames.length]}`;
  const staffCount = accounts.length - PILOTS;
  const pilotName = (i: number) => { const [lastName, firstName] = personName(staffCount + i).split(' '); return { firstName, lastName }; };
  // Бывший четвёртый организатор стал демо-аккаунтом зрителя: всего по-прежнему 150 учётных записей.
  if (!(await db.user.findUnique({ where: { login: 'guest' } }))) {
    await db.user.updateMany({ where: { login: 'organizer4' }, data: { login: 'guest', email: 'guest@driftcontrol.local' } });
  }
  for (const [index, [login, roleCode]] of accounts.entries()) {
    const fullName = personName(index);
    const user = await db.user.upsert({ where: { login }, update: { isActive: true, archivedAt: null, fullName }, create: { login, email:`${login}@driftcontrol.local`, fullName, passwordHash, settings:{ create:{ theme:'dark' } } } });
    const role = await db.role.findUniqueOrThrow({ where:{ code:roleCode } });
    await db.userRole.deleteMany({ where: { userId: user.id } });
    await db.userRole.upsert({ where:{ userId_roleId:{ userId:user.id, roleId:role.id } }, update:{}, create:{ userId:user.id, roleId:role.id } });
  }
  const carClass = await db.carClass.upsert({ where:{ code:'PRO' }, update:{}, create:{ code:'PRO', nameRu:'Профессионалы' } });
  const statuses: Record<string,bigint> = {};
  for (const [code,nameRu] of Object.entries({ DRAFT:'Черновик', SUBMITTED:'Подана', IN_REVIEW:'На проверке', APPROVED:'Одобрена', REJECTED:'Отклонена', NEEDS_CORRECTION:'Требует исправления' })) {
    statuses[code] = (await db.applicationStatus.upsert({ where:{ code }, update:{}, create:{ code,nameRu } })).id;
  }
  let season = await db.season.findFirst({ where:{ name:'Демонстрационный сезон' } });
  if (!season) season = await db.season.create({ data:{ year:2026, name:'Демонстрационный сезон', startsOn:new Date('2026-01-01'), endsOn:new Date('2026-12-31') } });
  let championship = await db.championship.findFirst({ where:{ name:'DriftControl Demo Cup' } });
  if (!championship) championship = await db.championship.create({ data:{ seasonId:season.id, name:'DriftControl Demo Cup', pointsTable:{ '1':100,'2':88,'3':77 } } });
  let track = await db.track.findFirst({ where:{ name:'Учебная трасса' } });
  if (!track) track = await db.track.create({ data:{ name:'Учебная трасса', city:'Москва' } });
  const stageIds: bigint[] = [];
  const now = Date.now();
  for (let i=0;i<4;i++) {
    const dates = { status:'REGISTRATION_OPEN', registrationOpensAt:new Date(now-86400000*7), registrationClosesAt:new Date(now+86400000*30) };
    const stage = await db.stage.upsert({ where:{ championshipId_stageNo:{ championshipId:championship.id, stageNo:i+1 } }, update:{ ...dates, participantsLimit:150 },
      create:{ ...dates, championshipId:championship.id, trackId:track.id, stageNo:i+1, name:`Этап ${i+1} — Москва`, eventDate:new Date(now+86400000*35), participantsLimit:150 } });
    stageIds.push(stage.id);
  }
  const teamFixtures = [
    { name: 'Drift Kings', coach: 'Александр Волков' },
    { name: 'Smoke Squad', coach: 'Илья Смирнов' },
    { name: 'Angle Masters', coach: 'Денис Орлов' },
    { name: 'Tire Burners', coach: 'Павел Егоров' },
    { name: 'Sideways Co', coach: 'Михаил Крылов' },
  ];
  const teamIds: bigint[] = [];
  for (let i = 0; i < teamFixtures.length; i++) {
    const fixture = teamFixtures[i];
    let team = await db.team.findFirst({ where: { name: fixture.name } });
    if (!team) {
      team = await db.team.create({ data: {
        name: fixture.name, city: 'Москва', foundedYear: 2018 + i,
        coach: { create: { fullName: fixture.coach, experienceYears: 8 + i } },
      } });
    } else {
      await db.team.update({ where: { id: team.id }, data: {
        coach: { update: { fullName: fixture.coach, experienceYears: 8 + i } },
      } });
    }
    teamIds.push(team.id);
  }
  const driverUser = await db.user.findUniqueOrThrow({ where:{ login:'driver1' } });
  const pilotUsers = new Map((await db.user.findMany({
    where: { login: { in: Array.from({ length: PILOTS }, (_, i) => `driver${i + 1}`) } },
    select: { login: true, id: true },
  })).map((user) => [user.login, user.id]));
  const existingLinked = await db.driver.findUnique({ where: { userId: driverUser.id } });
  if (existingLinked) {
    await db.driver.update({
      where: { id: existingLinked.id },
      data: {
        licenseNo: 'DEMO-1',
        ...pilotName(0),
        city: 'Москва',
        isProfileComplete: true,
        userId: driverUser.id,
      },
    });
  } else {
    await db.driver.upsert({
      where: { licenseNo: 'DEMO-1' },
      update: { userId: driverUser.id, ...pilotName(0) },
      create: {
        userId: driverUser.id,
        ...pilotName(0),
        licenseNo: 'DEMO-1',
        city: 'Москва',
        isProfileComplete: true,
      },
    });
  }
  const scoredApplicationIds: bigint[] = [];
  for (let i=0;i<PILOTS;i++) {
    const driver =
      i === 0
        ? await db.driver.findUniqueOrThrow({ where: { licenseNo: 'DEMO-1' } })
        : await db.driver.upsert({
            where: { licenseNo: `DEMO-${i + 1}` },
            update: { userId: pilotUsers.get(`driver${i + 1}`), ...pilotName(i) },
            create: {
              userId: pilotUsers.get(`driver${i + 1}`),
              ...pilotName(i),
              licenseNo: `DEMO-${i + 1}`,
              city: 'Москва',
              isProfileComplete: true,
            },
          });
    const vin = `DEMO${String(i+1).padStart(13,'0')}`;
    const car = await db.car.upsert({ where:{ vin }, update:{}, create:{ ownerDriverId:driver.id, make:['Toyota','Nissan','BMW','Mazda'][i%4], model:['Mark II','Silvia','E46','RX-7'][i%4], year:2005+i%10, vin, carClassId:carClass.id } });
    await db.teamMember.upsert({
      where: { teamId_driverId: { teamId: teamIds[i % teamIds.length], driverId: driver.id } },
      update: { role: i % teamIds.length === 0 ? 'CAPTAIN' : 'MEMBER', leftAt: null },
      create: { teamId: teamIds[i % teamIds.length], driverId: driver.id, role: i % teamIds.length === 0 ? 'CAPTAIN' : 'MEMBER' },
    });
    // Несколько пилотов состоят в двух командах, чтобы демо-данные явно
    // показывали обе стороны связи M:N, а не только 1:M.
    if (i < teamIds.length) {
      const secondTeamId = teamIds[(i + 1) % teamIds.length];
      await db.teamMember.upsert({
        where: { teamId_driverId: { teamId: secondTeamId, driverId: driver.id } },
        update: { role: 'MEMBER', leftAt: null },
        create: { teamId: secondTeamId, driverId: driver.id, role: 'MEMBER' },
      });
    }
    for (let j=0;j<3;j++) {
      const app = await db.application.upsert({ where:{ stageId_driverId:{ stageId:stageIds[j], driverId:driver.id } }, update:{}, create:{ stageId:stageIds[j], driverId:driver.id, carId:car.id, carNumber:i+10, statusId:statuses[j===0 ? ['SUBMITTED','IN_REVIEW','APPROVED','REJECTED'][i%4] : 'APPROVED'], submittedAt:new Date() } });
      if (j === 0 && app.statusId === statuses.APPROVED) scoredApplicationIds.push(app.id);
      if (j>0) await db.stageResult.upsert({ where:{ stageId_applicationId:{ stageId:stageIds[j], applicationId:app.id } }, update:{}, create:{ stageId:stageIds[j], applicationId:app.id, qualificationTotal:Number((99-i*0.6).toFixed(1)), qualificationRank:i+1, finalPlace:i+1, pointsAwarded:Math.max(0,100-i*5), isFinal:true, calculatedAt:new Date() } });
    }
  }
  await db.stage.update({ where:{ id:stageIds[0] }, data:{ status:'IN_PROGRESS' } });
  await db.stage.update({ where:{ id:stageIds[1] }, data:{ status:'COMPLETED' } });
  await db.stage.update({ where:{ id:stageIds[2] }, data:{ status:'PUBLISHED' } });
  await db.stage.update({
    where: { id: stageIds[3] },
    data: { schedulePublishedAt: new Date() },
  });
  const judges = await db.user.findMany({ where: { login: { in: ['judge', 'judge2', 'judge3', 'judge4', 'judge5'] } } });
  for (const judge of judges) {
    await db.judgeAssignment.upsert({ where:{ stageId_judgeUserId:{ stageId:stageIds[0], judgeUserId:judge.id } }, update:{}, create:{ stageId:stageIds[0], judgeUserId:judge.id } });
    for (let i = 0; i < Math.min(20, scoredApplicationIds.length); i++) {
      const applicationId = scoredApplicationIds[i];
      await db.qualificationScore.upsert({
        where: { stageId_applicationId_judgeUserId: { stageId: stageIds[0], applicationId, judgeUserId: judge.id } },
        update: { score: 70 + ((i * 7 + Number(judge.id)) % 31), reason: 'Демонстрационная оценка квалификационного заезда' },
        create: { stageId: stageIds[0], applicationId, judgeUserId: judge.id, score: 70 + ((i * 7 + Number(judge.id)) % 31), reason: 'Демонстрационная оценка квалификационного заезда' },
      });
    }
  }
  const reserveJudges = await db.user.findMany({ where: { login: { in: ['judge6', 'judge7', 'judge8'] } } });
  for (const judge of reserveJudges) {
    await db.judgeAssignment.upsert({ where:{ stageId_judgeUserId:{ stageId:stageIds[3], judgeUserId:judge.id } }, update:{}, create:{ stageId:stageIds[3], judgeUserId:judge.id } });
  }
  await db.$executeRaw`CALL pr_refresh_standings(${championship.id})`;
  await enrich(championship.id, stageIds, statuses, PILOTS);
  const activeUsers = await db.user.count({ where: { isActive: true, archivedAt: null } });
  const [stages, applications, results, scores, tickets] = await Promise.all([db.stage.count(), db.application.count(), db.stageResult.count(), db.qualificationScore.count(), db.ticketReservation.count()]);
  console.log(`Готово: ${accounts.length} демо-аккаунтов (2 АБД, 2 главных организатора, 3 организатора, 8 судей, ${PILOTS} пилотов, 1 зритель), всего активных пользователей в БД: ${activeUsers}. Этапов ${stages}, заявок ${applications}, результатов ${results}, оценок ${scores}, броней билетов ${tickets}. Пароль: password123.`);
}
const CITIES = ['Москва', 'Санкт-Петербург', 'Казань', 'Нижний Новгород', 'Екатеринбург', 'Красноярск', 'Сочи', 'Самара'];

async function upsertTrack(name: string, city: string, address: string, lengthM: number, surface: string) {
  const existing = await db.track.findFirst({ where: { name } });
  const data = { city, address, lengthM, surface };
  return existing ? db.track.update({ where: { id: existing.id }, data }) : db.track.create({ data: { name, ...data } });
}

// Справочники, прошлый сезон с итогами, заявки на открытый этап, профили пилотов и служебные журналы.
async function enrich(demoChampionshipId: bigint, demoStageIds: bigint[], statuses: Record<string, bigint>, pilots: number) {
  const classes = [['PRO', 'Профессионалы', 'Pro'], ['PRO2', 'Полупрофессионалы', 'Pro-2'], ['STREET', 'Стрит', 'Street'], ['JUNIOR', 'Юниоры', 'Junior']];
  const classIds: bigint[] = [];
  for (const [i, [code, nameRu, nameEn]] of classes.entries()) {
    classIds.push((await db.carClass.upsert({ where: { code }, update: { nameRu, nameEn, sortOrder: i + 1 }, create: { code, nameRu, nameEn, sortOrder: i + 1 } })).id);
  }

  const tracks = [
    await upsertTrack('Учебная трасса', 'Москва', 'Москва, ул. Автозаводская, 23', 900, 'асфальт'),
    await upsertTrack('Igora Drive', 'Санкт-Петербург', 'Ленинградская обл., Приозерское ш., 54 км', 1200, 'асфальт'),
    await upsertTrack('Нижегородское кольцо', 'Нижний Новгород', 'Нижегородская обл., Богородский р-н', 1100, 'асфальт'),
    await upsertTrack('Kazan Ring', 'Казань', 'Республика Татарстан, Высокогорский р-н', 1350, 'асфальт'),
    await upsertTrack('Moscow Raceway', 'Волоколамск', 'Московская обл., Волоколамский г.о.', 1500, 'асфальт'),
    await upsertTrack('Красное кольцо', 'Красноярск', 'Красноярский край, Емельяновский р-н', 1000, 'асфальт'),
    await upsertTrack('Уральское кольцо', 'Екатеринбург', 'Свердловская обл., Берёзовский г.о.', 1250, 'асфальт'),
    await upsertTrack('Sochi Autodrom', 'Сочи', 'Сочи, Олимпийский пр-т, 23', 1400, 'асфальт'),
  ];

  const demoPlan = [
    { name: 'Этап 1 — Москва', track: 0, date: '2026-11-29' },
    { name: 'Этап 2 — Санкт-Петербург', track: 1, date: '2026-09-20' },
    { name: 'Этап 3 — Нижний Новгород', track: 2, date: '2026-10-25' },
    { name: 'Этап 4 — Казань', track: 3, date: '2026-12-20' },
  ];
  for (const [i, plan] of demoPlan.entries()) {
    await db.stage.update({ where: { id: demoStageIds[i] }, data: { name: plan.name, trackId: tracks[plan.track].id, eventDate: new Date(plan.date) } });
  }

  const drivers = await db.driver.findMany({ where: { licenseNo: { startsWith: 'DEMO-' } }, include: { cars: true } });
  drivers.sort((a, b) => Number(a.licenseNo!.slice(5)) - Number(b.licenseNo!.slice(5)));
  for (const [i, driver] of drivers.entries()) {
    await db.driver.update({ where: { id: driver.id }, data: {
      city: CITIES[i % CITIES.length], experienceYears: 1 + (i * 3) % 12, birthDate: new Date(1985 + (i % 18), i % 12, 1 + (i % 27)),
    } });
    if (driver.cars[0]) await db.car.update({ where: { id: driver.cars[0].id }, data: { carClassId: classIds[i % classIds.length] } });
  }

  // Открытый этап: часть пилотов уже подала заявки, часть держит черновик.
  const openStage = demoStageIds[3];
  for (let i = 0; i < 60 && i < drivers.length; i++) {
    const d = drivers[i];
    if (!d.cars[0]) continue;
    const status = i % 5 === 0 ? 'DRAFT' : i % 5 === 1 ? 'IN_REVIEW' : 'SUBMITTED';
    await db.application.upsert({ where: { stageId_driverId: { stageId: openStage, driverId: d.id } }, update: {},
      create: { stageId: openStage, driverId: d.id, carId: d.cars[0].id, carNumber: 10 + i, statusId: statuses[status], submittedAt: status === 'DRAFT' ? null : new Date() } });
  }

  // Ещё два этапа текущего сезона: черновик и этап с закрытой регистрацией.
  const now0 = Date.now();
  await db.stage.upsert({ where: { championshipId_stageNo: { championshipId: demoChampionshipId, stageNo: 5 } }, update: { trackId: tracks[6].id },
    create: { championshipId: demoChampionshipId, trackId: tracks[6].id, stageNo: 5, name: 'Этап 5 — Екатеринбург', eventDate: new Date('2027-02-14'), participantsLimit: 100,
      status: 'DRAFT', registrationOpensAt: new Date('2027-01-10'), registrationClosesAt: new Date('2027-02-07') } });
  const closed = await db.stage.upsert({ where: { championshipId_stageNo: { championshipId: demoChampionshipId, stageNo: 6 } },
    update: { status: 'DRAFT', registrationOpensAt: new Date(now0 - 86400000), registrationClosesAt: new Date(now0 + 86400000) },
    create: { championshipId: demoChampionshipId, trackId: tracks[7].id, stageNo: 6, name: 'Этап 6 — Сочи', eventDate: new Date('2026-12-12'), participantsLimit: 60,
      status: 'DRAFT', registrationOpensAt: new Date(now0 - 86400000), registrationClosesAt: new Date(now0 + 86400000) } });
  for (let i = 20; i < 70 && i < drivers.length; i++) {
    const d = drivers[i];
    if (!d.cars[0]) continue;
    await db.application.upsert({ where: { stageId_driverId: { stageId: closed.id, driverId: d.id } }, update: {},
      create: { stageId: closed.id, driverId: d.id, carId: d.cars[0].id, carNumber: 10 + i, statusId: statuses[i % 7 === 0 ? 'REJECTED' : 'APPROVED'], submittedAt: new Date(now0 - 86400000 * 10) } });
  }
  await db.stage.update({ where: { id: closed.id }, data: { status: 'REGISTRATION_CLOSED', schedulePublishedAt: new Date(now0 - 86400000 * 3),
    registrationOpensAt: new Date('2026-10-20'), registrationClosesAt: new Date('2026-11-25') } });
  for (const judge of await db.user.findMany({ where: { login: { in: ['judge2', 'judge3'] } } })) {
    await db.judgeAssignment.upsert({ where: { stageId_judgeUserId: { stageId: closed.id, judgeUserId: judge.id } }, update: {}, create: { stageId: closed.id, judgeUserId: judge.id } });
  }

  // Прошлый сезон: три опубликованных этапа с итогами и общий зачёт.
  let season = await db.season.findFirst({ where: { year: 2025 } });
  if (!season) season = await db.season.create({ data: { year: 2025, name: 'Сезон 2025', startsOn: new Date('2025-03-01'), endsOn: new Date('2025-11-30') } });
  let cup = await db.championship.findFirst({ where: { name: 'Кубок регионов 2025' } });
  if (!cup) cup = await db.championship.create({ data: { seasonId: season.id, name: 'Кубок регионов 2025', description: 'Региональная серия прошлого сезона', status: 'COMPLETED', pointsTable: { '1': 100, '2': 88, '3': 77 } } });
  const history = [
    { no: 1, name: 'Этап 1 — Волоколамск', track: 4, date: '2025-05-18' },
    { no: 2, name: 'Этап 2 — Красноярск', track: 5, date: '2025-07-13' },
    { no: 3, name: 'Этап 3 — Сочи', track: 7, date: '2025-09-21' },
  ];
  const now = Date.now();
  for (const h of history) {
    const stage = await db.stage.upsert({ where: { championshipId_stageNo: { championshipId: cup.id, stageNo: h.no } },
      update: { status: 'DRAFT', registrationOpensAt: new Date(now - 86400000), registrationClosesAt: new Date(now + 86400000) },
      create: { championshipId: cup.id, trackId: tracks[h.track].id, stageNo: h.no, name: h.name, eventDate: new Date(h.date), participantsLimit: 80,
        status: 'DRAFT', registrationOpensAt: new Date(now - 86400000), registrationClosesAt: new Date(now + 86400000) } });
    const field = drivers.filter((_, i) => (i + h.no * 7) % 3 !== 0).slice(0, 70);
    for (const [place, d] of field.entries()) {
      if (!d.cars[0]) continue;
      const app = await db.application.upsert({ where: { stageId_driverId: { stageId: stage.id, driverId: d.id } }, update: {},
        create: { stageId: stage.id, driverId: d.id, carId: d.cars[0].id, carNumber: 10 + place, statusId: statuses.APPROVED, submittedAt: new Date(h.date) } });
      const total = Number((97 - place * 0.9 - (h.no % 2) * 0.3).toFixed(1));
      await db.stageResult.upsert({ where: { stageId_applicationId: { stageId: stage.id, applicationId: app.id } }, update: {},
        create: { stageId: stage.id, applicationId: app.id, qualificationTotal: Math.max(10, total), qualificationRank: place + 1, finalPlace: place + 1,
          pointsAwarded: Math.max(0, 100 - place * 3), isFinal: true, calculatedAt: new Date(h.date) } });
    }
    const opens = new Date(new Date(h.date).getTime() - 86400000 * 40);
    await db.stage.update({ where: { id: stage.id }, data: { status: 'PUBLISHED', registrationOpensAt: opens,
      registrationClosesAt: new Date(new Date(h.date).getTime() - 86400000 * 5), schedulePublishedAt: opens } });
  }
  await db.$executeRaw`CALL pr_refresh_standings(${cup.id})`;
  await db.$executeRaw`CALL pr_refresh_standings(${demoChampionshipId})`;

  const organizer = await db.user.findUniqueOrThrow({ where: { login: 'organizer' } });
  if (!(await db.importJob.count())) {
    const rows = Array.from({ length: 24 }, (_, i) => ({ rowNumber: i + 2, stageId: openStage, driverId: drivers[70 + i]?.id ?? null,
      carId: drivers[70 + i]?.cars[0]?.id ?? null, carNumber: 300 + i, error: i === 7 ? 'Автомобиль не принадлежит пилоту' : i === 15 ? 'Неизвестная лицензия пилота' : null }));
    await db.importJob.create({ data: { ownerId: organizer.id, status: 'FAILED', totalRows: 24, processedRows: 0, errorCount: 2,
      startedAt: new Date(now - 86400000 * 2), finishedAt: new Date(now - 86400000 * 2 + 4000), rows: { create: rows } } });
    await db.importJob.create({ data: { ownerId: organizer.id, status: 'READY', totalRows: 12, processedRows: 0, errorCount: 0,
      rows: { create: rows.slice(0, 12).map((r) => ({ ...r, error: null })) } } });
  }
  if ((await db.dbaMaintenanceJob.count({ where: { message: 'VACUUM ANALYZE завершено' } })) < 6) {
    const jobs = ['applications', 'audit_log', 'stage_results', 'qualification_scores', 'drivers', 'cars'].map((table) => `VACUUM_ANALYZE:${table}`);
    for (const [i, jobName] of jobs.entries()) {
      const startedAt = new Date(now - 86400000 * (i + 1));
      await db.dbaMaintenanceJob.create({ data: { jobName, status: 'SUCCESS', message: 'VACUUM ANALYZE завершено', startedAt, finishedAt: new Date(startedAt.getTime() + 1500 + i * 300) } });
    }
  }

  // Брони билетов из аккаунтов (пилоты и зритель guest) на ближайшие этапы; оплата и выдача в кассе.
  const guest = await db.user.update({ where: { login: 'guest' }, data: { phone: '+79001234567' } });
  if (!(await db.ticketReservation.count())) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    const code = (n: number) => 'DC-' + Array.from({ length: 6 }, (_, k) => alphabet[Math.floor(n / 32 ** k) % 32]).join('');
    const buyers = await db.user.findMany({ where: { login: { startsWith: 'driver' } }, orderBy: { id: 'asc' }, select: { id: true, fullName: true } });
    const upcoming = [openStage, closed.id];
    const rows = Array.from({ length: 118 }, (_, i) => {
      const buyer = buyers[(i * 7) % buyers.length];
      const status = i % 11 === 0 ? 'CANCELLED' : i % 5 === 1 ? 'ISSUED' : 'RESERVED';
      const createdAt = new Date(now - 3600000 * (2 + i * 5));
      return {
        code: code(123457 + i * 7919), stageId: upcoming[i % 2], userId: buyer.id, fullName: buyer.fullName,
        phone: `+79${String(10 + (i * 37) % 90)}${String(1000000 + i * 48271 % 9000000).slice(-7)}`,
        quantity: 1 + (i % 4), ticketType: i % 5 === 0 ? 'PADDOCK' : 'STANDARD', status, createdAt,
        issuedAt: status === 'ISSUED' ? new Date(createdAt.getTime() + 86400000) : null,
        issuedBy: status === 'RESERVED' ? null : organizer.id,
      };
    });
    const mine = { userId: guest.id, fullName: guest.fullName, phone: '+79001234567' };
    rows.push(
      { ...mine, code: 'DC-DEMO26', stageId: openStage, quantity: 2, ticketType: 'STANDARD', status: 'RESERVED', createdAt: new Date(now - 3600000), issuedAt: null, issuedBy: null },
      { ...mine, code: 'DC-GUEST1', stageId: closed.id, quantity: 3, ticketType: 'PADDOCK', status: 'ISSUED', createdAt: new Date(now - 86400000 * 4), issuedAt: new Date(now - 86400000 * 2), issuedBy: organizer.id },
      { ...mine, code: 'DC-GUEST2', stageId: closed.id, quantity: 1, ticketType: 'STANDARD', status: 'CANCELLED', createdAt: new Date(now - 86400000 * 6), issuedAt: null, issuedBy: null },
    );
    await db.ticketReservation.createMany({ data: rows });
  }
}

main().catch(e=>{ console.error(e); process.exitCode=1; }).finally(()=>db.$disconnect());
