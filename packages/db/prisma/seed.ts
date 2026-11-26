import { config } from 'dotenv';
import { resolve } from 'path';
import { PrismaClient } from '@prisma/client';
import * as argon2 from 'argon2';
import { ROLE_PERMISSIONS } from '../../shared/src/permissions';
import { APP_ROLES } from '../../shared/src/roles';

// prisma migrate подгружает .env сам; tsx — нет
config({ path: resolve(__dirname, '../.env') });

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding DriftControl...');

  // Permissions
  const allPerms = new Set<string>();
  Object.values(ROLE_PERMISSIONS).forEach((perms) => perms.forEach((p) => allPerms.add(p)));

  for (const code of allPerms) {
    const [object, action] = code.split('.');
    await prisma.permission.upsert({
      where: { code },
      update: {},
      create: { code, object, action },
    });
  }

  // Roles (без ADMIN — только DBA и CHIEF_ORGANIZER и др.)
  const roleDefs = [
    { code: APP_ROLES.DBA, name: 'Администратор БД', isSystem: true },
    { code: APP_ROLES.CHIEF_ORGANIZER, name: 'Главный организатор', isSystem: true },
    { code: APP_ROLES.ORGANIZER, name: 'Организатор', isSystem: true },
    { code: APP_ROLES.JUDGE, name: 'Судья', isSystem: true },
    { code: APP_ROLES.DRIVER, name: 'Пилот', isSystem: true },
    { code: APP_ROLES.GUEST, name: 'Гость', isSystem: true },
  ];

  for (const rd of roleDefs) {
    const role = await prisma.role.upsert({
      where: { code: rd.code },
      update: { name: rd.name },
      create: rd,
    });

    const perms = ROLE_PERMISSIONS[rd.code as keyof typeof ROLE_PERMISSIONS];
    await prisma.rolePermission.deleteMany({ where: { roleId: role.id } });
    for (const permCode of perms) {
      const perm = await prisma.permission.findUnique({ where: { code: permCode } });
      if (perm) {
        await prisma.rolePermission.upsert({
          where: { roleId_permissionId: { roleId: role.id, permissionId: perm.id } },
          update: {},
          create: { roleId: role.id, permissionId: perm.id },
        });
      }
    }
  }

  const passwordHash = await argon2.hash('password123', { type: argon2.argon2id });

  // Demo users
  const users = [
    { login: 'dba', email: 'dba@driftcontrol.local', fullName: 'Иванов Иван (АБД)', role: APP_ROLES.DBA },
    { login: 'chief', email: 'chief@driftcontrol.local', fullName: 'Петров Пётр (Гл. организатор)', role: APP_ROLES.CHIEF_ORGANIZER },
    { login: 'organizer', email: 'org@driftcontrol.local', fullName: 'Сидоров Сидор (Организатор)', role: APP_ROLES.ORGANIZER },
    { login: 'judge', email: 'judge@driftcontrol.local', fullName: 'Судья Алексей', role: APP_ROLES.JUDGE },
    { login: 'driver1', email: 'driver1@driftcontrol.local', fullName: 'Пилот Максим', role: APP_ROLES.DRIVER },
  ];

  for (const u of users) {
    const user = await prisma.user.upsert({
      where: { login: u.login },
      update: {},
      create: {
        login: u.login,
        email: u.email,
        fullName: u.fullName,
        passwordHash,
        phone: '+79001234567',
        settings: { create: { theme: u.role === APP_ROLES.DBA ? 'dark' : 'light' } },
      },
    });

    const role = await prisma.role.findUnique({ where: { code: u.role } });
    if (role) {
      await prisma.userRole.upsert({
        where: { userId_roleId: { userId: user.id, roleId: role.id } },
        update: {},
        create: { userId: user.id, roleId: role.id },
      });
    }
  }

  // Справочники
  const carClass = await prisma.carClass.upsert({
    where: { code: 'PRO' },
    update: {},
    create: { code: 'PRO', nameRu: 'Профессионалы', nameEn: 'Pro', sortOrder: 1 },
  });

  const statuses = ['DRAFT', 'SUBMITTED', 'IN_REVIEW', 'APPROVED', 'REJECTED', 'NEEDS_CORRECTION'];
  const statusNames: Record<string, string> = {
    DRAFT: 'Черновик', SUBMITTED: 'Подана', IN_REVIEW: 'На проверке',
    APPROVED: 'Одобрена', REJECTED: 'Отклонена', NEEDS_CORRECTION: 'Требует исправления',
  };
  const statusMap: Record<string, bigint> = {};
  for (let i = 0; i < statuses.length; i++) {
    const s = await prisma.applicationStatus.upsert({
      where: { code: statuses[i] },
      update: {},
      create: { code: statuses[i], nameRu: statusNames[statuses[i]], sortOrder: i + 1 },
    });
    statusMap[statuses[i]] = s.id;
  }

  // Сезон и чемпионат
  const season = await prisma.season.upsert({
    where: { id: 1 },
    update: {},
    create: {
      year: 2026,
      name: 'Сезон 2026',
      startsOn: new Date('2026-03-01'),
      endsOn: new Date('2026-11-30'),
    },
  });

  const championship = await prisma.championship.upsert({
    where: { id: 1 },
    update: {},
    create: {
      seasonId: season.id,
      name: 'RDS Drift Championship 2026',
      description: 'Российская серия дрифта 2026',
      pointsTable: { '1': 100, '2': 88, '3': 77, '4': 66, '5': 55 },
    },
  });

  // Трассы
  const tracks = [
    { name: 'ADM Raceway', city: 'Москва' },
    { name: 'Kazan Ring', city: 'Казань' },
    { name: 'Sochi Autodrom', city: 'Сочи' },
  ];
  const trackIds: bigint[] = [];
  for (const t of tracks) {
    const track = await prisma.track.create({ data: t });
    trackIds.push(track.id);
  }

  // Этапы
  const stageStatuses = ['DRAFT', 'REGISTRATION_OPEN', 'COMPLETED', 'PUBLISHED'];
  const stageIds: bigint[] = [];
  for (let i = 0; i < 4; i++) {
    const stage = await prisma.stage.create({
      data: {
        championshipId: championship.id,
        trackId: trackIds[i % trackIds.length],
        stageNo: i + 1,
        name: `Этап ${i + 1} — ${tracks[i % tracks.length].city}`,
        eventDate: new Date(`2026-0${4 + i}-15`),
        registrationOpensAt: new Date(`2026-0${3 + i}-01`),
        registrationClosesAt: new Date(`2026-0${4 + i}-10`),
        participantsLimit: 40,
        status: stageStatuses[i] ?? 'DRAFT',
      },
    });
    stageIds.push(stage.id);
  }

  // Команды
  const teamNames = ['Drift Kings', 'Smoke Squad', 'Angle Masters', 'Tire Burners', 'Sideways Co'];
  const teamIds: bigint[] = [];
  for (let index = 0; index < teamNames.length; index++) {
    const name = teamNames[index];
    const team = await prisma.team.create({ data: {
      name, city: 'Москва',
      coach: { create: { fullName: ['Александр Волков', 'Илья Смирнов', 'Денис Орлов', 'Павел Егоров', 'Михаил Крылов'][index], experienceYears: 8 + index } },
    } });
    teamIds.push(team.id);
  }

  // Пилоты и автомобили
  const driverIds: bigint[] = [];
  const carIds: bigint[] = [];
  const firstNames = ['Алексей', 'Дмитрий', 'Сергей', 'Андрей', 'Николай', 'Михаил', 'Владимир', 'Игорь'];
  const lastNames = ['Иванов', 'Петров', 'Сидоров', 'Козлов', 'Новиков', 'Морозов', 'Волков', 'Соколов'];

  for (let i = 0; i < 20; i++) {
    const driver = await prisma.driver.create({
      data: {
        firstName: firstNames[i % firstNames.length],
        lastName: lastNames[i % lastNames.length],
        city: ['Москва', 'СПб', 'Казань', 'Сочи'][i % 4],
        licenseNo: `LIC-2026-${String(i + 1).padStart(4, '0')}`,
        experienceYears: 3 + (i % 10),
        isProfileComplete: true,
      },
    });
    driverIds.push(driver.id);

    await prisma.teamMember.create({
      data: { teamId: teamIds[i % teamIds.length], driverId: driver.id, role: 'MEMBER' },
    });

    const car = await prisma.car.create({
      data: {
        ownerDriverId: driver.id,
        make: ['Toyota', 'Nissan', 'BMW', 'Mazda'][i % 4],
        model: ['Mark II', 'Silvia', 'E46', 'RX-7'][i % 4],
        year: 2000 + (i % 15),
        vin: `VIN${String(i).padStart(14, '0')}`,
        carClassId: carClass.id,
      },
    });
    carIds.push(car.id);
  }

  // Привязка пилота к пользователю driver1
  const driverUser = await prisma.user.findUnique({ where: { login: 'driver1' } });
  if (driverUser) {
    await prisma.driver.update({
      where: { id: driverIds[0] },
      data: { userId: driverUser.id },
    });
  }

  // Заявки (~60)
  const appStatuses = ['SUBMITTED', 'IN_REVIEW', 'APPROVED', 'REJECTED', 'DRAFT'];
  for (let i = 0; i < 60; i++) {
    const stageIdx = i % stageIds.length;
    const driverIdx = i % driverIds.length;
    const statusCode = appStatuses[i % appStatuses.length];

    try {
      await prisma.application.create({
        data: {
          stageId: stageIds[stageIdx],
          driverId: driverIds[driverIdx],
          carId: carIds[driverIdx],
          carNumber: 10 + i,
          statusId: statusMap[statusCode],
          submittedAt: statusCode !== 'DRAFT' ? new Date() : null,
          decidedAt: ['APPROVED', 'REJECTED'].includes(statusCode) ? new Date() : null,
        },
      });
    } catch {
      // skip duplicates
    }
  }

  // Результаты для завершённых этапов
  const completedStages = await prisma.stage.findMany({
    where: { status: { in: ['COMPLETED', 'PUBLISHED'] } },
    include: { applications: { where: { status: { code: 'APPROVED' } }, include: { status: true }, take: 10 } },
  });

  for (const stage of completedStages) {
    let rank = 1;
    for (const app of stage.applications) {
      await prisma.stageResult.create({
        data: {
          stageId: stage.id,
          applicationId: app.id,
          qualificationTotal: 70 + Math.random() * 30,
          qualificationRank: rank,
          finalPlace: rank,
          pointsAwarded: Math.max(0, 100 - rank * 10),
          calculatedAt: new Date(),
          isFinal: true,
        },
      });
      rank++;
    }
  }

  // DBA метрики
  const metrics = [
    { metric: 'cache_hit_ratio', value: 97.5, unit: '%' },
    { metric: 'active_connections', value: 12, unit: 'count' },
    { metric: 'db_size_mb', value: 256, unit: 'MB' },
    { metric: 'replication_lag_ms', value: 15, unit: 'ms' },
  ];
  for (const m of metrics) {
    await prisma.dbaMetric.create({ data: m });
  }

  // DBA бэкапы
  await prisma.dbaBackup.createMany({
    data: [
      { backupType: 'FULL', filePath: '/backups/driftcontrol_2026-09-14.dump', sizeBytes: BigInt(128000000), checksum: 'abc123', status: 'VERIFIED', verifiedAt: new Date() },
      { backupType: 'WAL', filePath: '/backups/wal/2026-09-15/', sizeBytes: BigInt(45000000), checksum: 'def456', status: 'COMPLETED' },
    ],
  });

  await prisma.dbaMaintenanceJob.createMany({
    data: [
      { jobName: 'verify_audit_chain', status: 'SUCCESS', message: 'Цепочка целостна', startedAt: new Date(), finishedAt: new Date() },
      { jobName: 'vacuum_analyze', status: 'SUCCESS', message: 'VACUUM ANALYZE applications', startedAt: new Date(), finishedAt: new Date() },
    ],
  });

  console.log('✅ Seed completed!');
  console.log('   Логины: dba / chief / organizer / judge / driver1');
  console.log('   Пароль: password123');
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(() => prisma.$disconnect());
