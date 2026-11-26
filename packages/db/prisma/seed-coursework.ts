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
  const accounts: [string, string][] = [
    ['dba', 'DBA'], ['dba2', 'DBA'], ['chief', 'CHIEF_ORGANIZER'], ['organizer', 'ORGANIZER'], ['organizer2', 'ORGANIZER'],
    ['judge', 'JUDGE'], ['judge2', 'JUDGE'], ['judge3', 'JUDGE'], ['judge4', 'JUDGE'], ['judge5', 'JUDGE'],
    ['driver1', 'DRIVER'],
  ];
  for (let i = 2; i <= 91; i++) accounts.push([`driver${i}`, 'DRIVER']);
  for (const [login, roleCode] of accounts) {
    const user = await db.user.upsert({ where: { login }, update: { isActive: true, archivedAt: null }, create: { login, email:`${login}@driftcontrol.local`, fullName:`${ROLE_LABELS[roleCode as AppRole]} ${login}`, passwordHash, settings:{ create:{ theme:'dark' } } } });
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
    where: { login: { in: Array.from({ length: 91 }, (_, i) => `driver${i + 1}`) } },
    select: { login: true, id: true },
  })).map((user) => [user.login, user.id]));
  const existingLinked = await db.driver.findUnique({ where: { userId: driverUser.id } });
  if (existingLinked) {
    await db.driver.update({
      where: { id: existingLinked.id },
      data: {
        licenseNo: 'DEMO-1',
        firstName: 'Алексей',
        lastName: 'Пилотов 1',
        city: 'Москва',
        isProfileComplete: true,
        userId: driverUser.id,
      },
    });
  } else {
    await db.driver.upsert({
      where: { licenseNo: 'DEMO-1' },
      update: { userId: driverUser.id },
      create: {
        userId: driverUser.id,
        firstName: 'Алексей',
        lastName: 'Пилотов 1',
        licenseNo: 'DEMO-1',
        city: 'Москва',
        isProfileComplete: true,
      },
    });
  }
  const scoredApplicationIds: bigint[] = [];
  for (let i=0;i<91;i++) {
    const driver =
      i === 0
        ? await db.driver.findUniqueOrThrow({ where: { licenseNo: 'DEMO-1' } })
        : await db.driver.upsert({
            where: { licenseNo: `DEMO-${i + 1}` },
            update: { userId: pilotUsers.get(`driver${i + 1}`) },
            create: {
              userId: pilotUsers.get(`driver${i + 1}`),
              firstName: ['Алексей', 'Дмитрий', 'Сергей', 'Максим'][i % 4],
              lastName: `Пилотов ${i + 1}`,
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
    for (let j=0;j<3;j++) {
      const app = await db.application.upsert({ where:{ stageId_driverId:{ stageId:stageIds[j], driverId:driver.id } }, update:{}, create:{ stageId:stageIds[j], driverId:driver.id, carId:car.id, carNumber:i+10, statusId:statuses[j===0 ? ['SUBMITTED','IN_REVIEW','APPROVED','REJECTED'][i%4] : 'APPROVED'], submittedAt:new Date() } });
      if (j === 0 && app.statusId === statuses.APPROVED) scoredApplicationIds.push(app.id);
      if (j>0) await db.stageResult.upsert({ where:{ stageId_applicationId:{ stageId:stageIds[j], applicationId:app.id } }, update:{}, create:{ stageId:stageIds[j], applicationId:app.id, qualificationTotal:99-i, qualificationRank:i+1, finalPlace:i+1, pointsAwarded:Math.max(0,100-i*5), isFinal:true, calculatedAt:new Date() } });
    }
  }
  await db.stage.update({ where:{ id:stageIds[0] }, data:{ status:'IN_PROGRESS' } });
  await db.stage.update({ where:{ id:stageIds[1] }, data:{ status:'COMPLETED' } });
  await db.stage.update({ where:{ id:stageIds[2] }, data:{ status:'PUBLISHED' } });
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
  await db.$executeRaw`CALL pr_refresh_standings(${championship.id})`;
  console.log('Готово: 101 активный аккаунт (2 DBA, главный организатор, 2 организатора, 5 судей, 91 пилот), 4 этапа, 5 команд и тренеров, 91 пилот, 273 заявки, 182 результата и 100 оценок. Пароль: password123.');
}
main().catch(e=>{ console.error(e); process.exitCode=1; }).finally(()=>db.$disconnect());
