const assert = require('node:assert/strict');
const { resolve } = require('node:path');
const { mkdirSync,writeFileSync } = require('node:fs');
const { spawn } = require('node:child_process');
require('../apps/api/node_modules/dotenv').config({path:resolve(__dirname,'..',process.env.DRIFT_ENV_FILE || '.env')});
const { PrismaClient } = require('../apps/api/node_modules/@prisma/client');
const db = new PrismaClient();
const base = process.env.TEST_API_URL || 'http://127.0.0.1:3001';
const results=[]; const children=[];
async function check(name,fn) { const start=Date.now(); try {await fn(); results.push({name,status:'PASS',ms:Date.now()-start});console.log('PASS',name);} catch(e){results.push({name,status:'FAIL',message:e.message});console.error('FAIL',name,e.message);throw e;} }
async function request(path,token,method='GET',body) {
  const res=await fetch(base+path,{method,headers:{'content-type':'application/json',...(token?{authorization:`Bearer ${token}`}:{})},body:body?JSON.stringify(body):undefined,signal:AbortSignal.timeout(8000)});
  return {status:res.status,body:await res.json()};
}
async function login(login) { const r=await request('/auth/login',null,'POST',{login,password:'password123'});assert.equal(r.status,201);return r.body.accessToken; }
async function main() {
  if(process.argv.includes('--start')) {
    for(const file of ['apps/api/dist/main.js','apps/reports/src/server.cjs']) children.push(spawn(process.execPath,[resolve(__dirname,'..',file)],{env:process.env,stdio:'ignore',windowsHide:true}));
    let ready=false;
    for(let i=0;i<100;i++){try {const r=await fetch(base+'/health');const s=await fetch('http://127.0.0.1:3002/health');if(r.ok&&s.ok){ready=true;break;}}catch{} await new Promise(r=>setTimeout(r,200));}
    assert(ready,'Services did not start');
  }
  let driver,organizer,dba,judge,chief;
  await check('API и PostgreSQL доступны',async()=>assert.equal((await request('/health')).status,200));
  await check('Гостевая витрина показывает только опубликованные итоги без входа',async()=>{
    const r=await request('/public');assert.equal(r.status,200);
    const stages=r.body.championships.flatMap(c=>c.stages);assert(stages.length>0);
    for(const item of stages){const dbStage=await db.stage.findUniqueOrThrow({where:{id:BigInt(item.id)},select:{status:true}});assert.equal(dbStage.status,'PUBLISHED');}
  });
  await check('Без JWT доступ запрещён',async()=>assert.equal((await request('/applications')).status,401));
  await check('Некорректный JSON DTO отклоняется',async()=>assert.equal((await request('/auth/login',null,'POST',{login:[],password:{}})).status,400));
  await check('SQL-инъекция в логин не даёт входа',async()=>assert.equal((await request('/auth/login',null,'POST',{login:"' OR 1=1 --",password:'wrong'})).status,401));
  await check('Вход бизнес- и инфраструктурных ролей',async()=>{driver=await login('driver1');organizer=await login('organizer');dba=await login('dba');judge=await login('judge');chief=await login('chief');});
  await check('Пилот не может создавать копии',async()=>assert.equal((await request('/dba/backups',driver,'POST')).status,403));
  await check('DBA не читает бизнес-реестр',async()=>assert.equal((await request('/applications',dba)).status,403));
  await check('Некорректная пагинация возвращает 400',async()=>assert.equal((await request('/applications?page=-1',driver)).status,400));
  await check('Пилот видит только собственные заявки',async()=>{const mine=await request('/me/applications',driver);const all=await request('/applications',driver);assert(mine.body.items.every(a=>a.isOwn));assert.equal(all.body.total,mine.body.total);});
  await check('Глобальный поиск ограничивает заявки областью доступа пилота',async()=>{const r=await request('/search?q=Пилотов',driver);assert.equal(r.status,200);assert(r.body.items.filter(x=>x.kind==='Заявка').every(x=>x.title.includes('Пилотов 1')));});
  await check('CSV-импорт закрыт для пилота',async()=>assert.equal((await request('/imports/preview',driver,'POST',{csv:'stage_id,driver_license,car_vin,car_number\n'})).status,403));
  await check('Отчётный сервис вызывается через ядро',async()=>{const r=await request('/reports/summary',organizer);assert.equal(r.status,200);assert(Array.isArray(r.body.applicationsByStatus));});
  await check('Управленческие отчёты содержат этапы, рейтинг и загрузку судей',async()=>{const r=await request('/dashboard/stats',organizer);assert.equal(r.status,200);assert(r.body.business.judgeWorkload.length>0);assert('topStandings' in r.body.business);assert('applicationsPerStage' in r.body.business);});
  await check('Отчётный сервис требует служебный токен',async()=>assert.equal((await fetch('http://127.0.0.1:3002/summary')).status,401));
  const owner=await db.driver.findFirstOrThrow({where:{user:{login:'driver1'}},include:{cars:true}});
  const template=await db.stage.findFirstOrThrow();
  let stage;
  try {
    const used=new Set((await db.stage.findMany({where:{championshipId:template.championshipId},select:{stageNo:true}})).map(x=>x.stageNo));
    let stageNo=990;while(used.has(stageNo))stageNo--;
    await check('Организатор создаёт этап через API и открывает регистрацию',async()=>{
      const now=Date.now();
      const created=await request('/stages',organizer,'POST',{championshipId:String(template.championshipId),trackId:String(template.trackId),stageNo,name:'Integration fixture',eventDate:new Date(now+86400000*3).toISOString(),registrationOpensAt:new Date(now-3600000).toISOString(),registrationClosesAt:new Date(now+3600000).toISOString(),participantsLimit:1});
      assert.equal(created.status,201,JSON.stringify(created.body));assert.equal(created.body.status,'DRAFT');
      stage=await db.stage.findUniqueOrThrow({where:{id:BigInt(created.body.id)}});
      const opened=await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'REGISTRATION_OPEN'});assert.equal(opened.status,200,JSON.stringify(opened.body));assert.equal(opened.body.status,'REGISTRATION_OPEN');
      const judgeUser=await db.user.findUniqueOrThrow({where:{login:'judge'}});
      const assignment=await request(`/stages/${stage.id}/judges`,organizer,'POST',{judgeUserId:String(judgeUser.id)});assert.equal(assignment.status,201,JSON.stringify(assignment.body));
    });
    await check('Открытый этап проходит проверку периода регистрации',async()=>{
      const state=await db.$queryRaw`SELECT fn_stage_registration_is_open(${stage.id}) AS open`;
      assert.equal(state[0].open,true,JSON.stringify(state[0]));
      const driverState=await db.driver.findUniqueOrThrow({where:{id:owner.id},select:{isProfileComplete:true,archivedAt:true}});assert.equal(driverState.isProfileComplete,true);assert.equal(driverState.archivedAt,null);
      assert(owner.cars.length>0);
    });
    const data={stageId:String(stage.id),carId:String(owner.cars[0].id),carNumber:800};
    await check('CRUD заявки и запись аудита',async()=>{
      const created=await request('/applications',driver,'POST',data); assert.equal(created.status,201,JSON.stringify(created.body));
      const id=created.body.id;
      assert.equal((await request(`/applications/${id}`,driver,'PATCH',{comment:'Тестовый комментарий'})).status,200);
      assert.equal((await request(`/applications/${id}`,driver,'DELETE')).status,200);
      assert.equal(await db.application.count({where:{id:BigInt(id),archivedAt:null}}),0);
      assert.equal(await db.auditLog.count({where:{objectId:BigInt(id),objectType:'application'}}),3);
      await db.application.delete({where:{id:BigInt(id)}});
    });
    await check('Чужой автомобиль отклоняется без частичной записи',async()=>{
      const other=await db.car.findFirstOrThrow({where:{ownerDriverId:{not:owner.id}}});
      const r=await request('/applications',driver,'POST',{...data,carId:String(other.id)});assert.equal(r.status,400);
      assert.equal(await db.application.count({where:{stageId:stage.id}}),0);
    });
    await check('Две параллельные заявки не превышают лимит',async()=>{
      const people=await db.driver.findMany({where:{isProfileComplete:true},include:{cars:true},take:2});
      const outcomes=await Promise.allSettled(people.map((p,i)=>db.application.create({data:{stageId:stage.id,driverId:p.id,carId:p.cars[0].id,carNumber:900+i,statusId:1n}})));
      assert.equal(outcomes.filter(r=>r.status==='fulfilled').length,1);
      assert.equal(await db.application.count({where:{stageId:stage.id,archivedAt:null}}),1);
    });
    await check('Обработка заявки организатором и запрет пилоту',async()=>{
      const a=await db.application.findFirstOrThrow({where:{stageId:stage.id}});
      const submitted=await db.applicationStatus.findUniqueOrThrow({where:{code:'SUBMITTED'}});
      await db.application.update({where:{id:a.id},data:{statusId:submitted.id}});
      assert.equal((await request(`/applications/${a.id}/status`,driver,'PATCH',{status:'APPROVED'})).status,403);
      assert.equal((await request(`/applications/${a.id}/status`,organizer,'PATCH',{status:'APPROVED'})).status,200);
    });
    await check('Судья видит назначенный этап, сохраняет балл и запускает пересчёт',async()=>{
      assert.equal((await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'REGISTRATION_CLOSED'})).status,200);
      await db.stage.update({where:{id:stage.id},data:{eventDate:new Date(Date.now()-86400000)}});
      assert.equal((await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'IN_PROGRESS'})).status,200);
      await check('Нельзя завершить этап, пока не оценён каждый одобренный участник',async()=>assert.equal((await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'COMPLETED'})).status,400));
      const assigned=await request('/judging/assignments',judge);assert.equal(assigned.status,200);
      const entry=assigned.body.find(s=>s.stage.id===String(stage.id));assert(entry);assert.equal(entry.applications.length,1);
      const app=entry.applications[0];
      const saved=await request(`/judging/stages/${entry.stage.id}/scores`,judge,'POST',{applicationId:app.id,score:83.5,reason:'Интеграционная проверка'});
      assert.equal(saved.status,201,JSON.stringify(saved.body));assert.equal(saved.body.score,83.5);
      const result=await db.stageResult.findUniqueOrThrow({where:{stageId_applicationId:{stageId:stage.id,applicationId:BigInt(app.id)}}});assert.equal(Number(result.qualificationTotal),83.5);
      assert.equal((await request(`/judging/stages/${entry.stage.id}/scores`,driver,'POST',{applicationId:app.id,score:101})).status,403);
      assert.equal((await request(`/judging/stages/${entry.stage.id}/scores`,judge,'POST',{applicationId:app.id,score:101})).status,400);
    });
    await check('Завершение этапа проверяет оценки и публикует итоговый рейтинг',async()=>{
      const completed=await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'COMPLETED'});assert.equal(completed.status,200,JSON.stringify(completed.body));
      const result=await db.stageResult.findFirstOrThrow({where:{stageId:stage.id}});assert.equal(result.isFinal,true);assert.equal(result.finalPlace,1);assert.notEqual(result.pointsAwarded,null);
      const published=await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'PUBLISHED'});assert.equal(published.status,200,JSON.stringify(published.body));
      const guest=await request('/public');assert(guest.body.championships.flatMap(c=>c.stages).some(s=>s.id===String(stage.id)));
      const corrected=await request(`/judging/stages/${stage.id}/scores`,chief,'POST',{applicationId:String(result.applicationId),score:75,reason:'Корректировка после протеста'});assert.equal(corrected.status,201,JSON.stringify(corrected.body));
      assert.equal((await db.stage.findUniqueOrThrow({where:{id:stage.id},select:{status:true}})).status,'COMPLETED');
      const correction=await db.auditLog.findFirstOrThrow({where:{objectType:'qualification_score',action:'qualification.score.revision',reason:'Корректировка после протеста'}});assert(correction);
      assert.equal((await request('/public')).body.championships.flatMap(c=>c.stages).some(s=>s.id===String(stage.id)),false);
      assert.equal((await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'PUBLISHED'})).status,200);
    });
  } finally { if(stage){await db.qualificationScore.deleteMany({where:{stageId:stage.id}});await db.stageResult.deleteMany({where:{stageId:stage.id}});await db.judgeAssignment.deleteMany({where:{stageId:stage.id}});await db.application.deleteMany({where:{stageId:stage.id}});await db.stage.delete({where:{id:stage.id}});await db.championshipStanding.deleteMany({where:{championshipId:stage.championshipId}});const totals=await db.$queryRaw`SELECT a.driver_id, SUM(sr.points_awarded)::numeric(8,2) AS total_points, COUNT(DISTINCT sr.stage_id)::int AS stages_counted FROM stage_results sr JOIN applications a ON a.id=sr.application_id JOIN stages s ON s.id=sr.stage_id WHERE s.championship_id=${stage.championshipId} AND s.status IN ('COMPLETED','PUBLISHED') AND sr.is_final=true AND sr.points_awarded IS NOT NULL GROUP BY a.driver_id ORDER BY SUM(sr.points_awarded) DESC, a.driver_id ASC`;for(let i=0;i<totals.length;i++)await db.championshipStanding.create({data:{championshipId:stage.championshipId,driverId:totals[i].driver_id,totalPoints:totals[i].total_points,stagesCounted:totals[i].stages_counted,position:i+1}});} }
  await check('SQL функции, процедуры, триггеры и откат',async()=>{
    const before=await db.auditLog.count();
    await assert.rejects(db.$transaction(async tx=>{
      const objects=await tx.$queryRaw`SELECT count(*)::int AS count FROM pg_proc WHERE pronamespace='public'::regnamespace AND prokind='p'`;
      assert(objects[0].count>=3);
      const opened=await tx.$queryRaw`SELECT fn_count_active_applications(${template.id}) AS n`;
      assert.equal(typeof opened[0].n,'number');
      const log=await tx.auditLog.create({data:{action:'test.rollback',objectType:'test'}});
      await tx.$executeRawUnsafe('SAVEPOINT immutable');
      await assert.rejects(tx.auditLog.update({where:{id:log.id},data:{action:'tamper'}}));
      await tx.$executeRawUnsafe('ROLLBACK TO SAVEPOINT immutable');
      const app=await tx.application.findFirstOrThrow();
      await tx.$executeRawUnsafe('SAVEPOINT score');
      await assert.rejects(tx.stageResult.create({data:{stageId:app.stageId,applicationId:app.id,qualificationTotal:101}}));
      await tx.$executeRawUnsafe('ROLLBACK TO SAVEPOINT score');
      throw Error('EXPECTED_ROLLBACK');
    }),/EXPECTED_ROLLBACK/);
    assert.equal(await db.auditLog.count(),before);
  });
  await check('Роль SQL отчётности читает представление, но не таблицы',async()=>{
    await db.$transaction(async tx=>{
      await tx.$executeRawUnsafe('SET LOCAL ROLE dc_reports');
      const rows=await tx.$queryRaw`SELECT count(*)::int AS n FROM v_applications_registry`;
      assert(rows[0].n>=60);
      await tx.$executeRawUnsafe('SAVEPOINT role_test');
      await assert.rejects(tx.$queryRaw`SELECT password_hash FROM users LIMIT 1`);
      await tx.$executeRawUnsafe('ROLLBACK TO SAVEPOINT role_test');
    });
  });
  await check('Роль dc_dba не читает таблицу судейских оценок',async()=>{
    await db.$transaction(async tx=>{
      await tx.$executeRawUnsafe('SET LOCAL ROLE dc_dba');
      await tx.$executeRawUnsafe('SAVEPOINT score_access');
      await assert.rejects(tx.$queryRaw`SELECT score FROM qualification_scores LIMIT 1`);
      await tx.$executeRawUnsafe('ROLLBACK TO SAVEPOINT score_access');
    });
  });
  await check('RLS ограничивает прямой SQL-выбор заявок пилота',async()=>{
    const ownDriver=await db.driver.findFirstOrThrow({where:{user:{login:'driver1'}},select:{id:true}});
    await db.$transaction(async tx=>{
      await tx.$executeRawUnsafe('SET LOCAL ROLE dc_app_rw');
      await tx.$queryRaw`SELECT set_config('app.roles','DRIVER',true)`;
      await tx.$queryRaw`SELECT set_config('app.driver_id',${ownDriver.id.toString()},true)`;
      const visible=await tx.$queryRaw`SELECT DISTINCT driver_id::text AS driver_id FROM applications WHERE archived_at IS NULL`;
      assert(visible.length>0);assert(visible.every(row=>row.driver_id===ownDriver.id.toString()));
    });
  });
  await check('Аварийная заявка требует подтверждения второго контура и истекает через час',async()=>{
    const created=await request('/dba/emergency',dba,'POST',{reason:'Проверка двухстороннего согласования'});assert.equal(created.status,201);
    const selfApproval=await request(`/dba/emergency/${created.body.id}/decision`,dba,'POST',{decision:'APPROVE'});assert.equal(selfApproval.status,403);
    const approved=await request(`/dba/emergency/${created.body.id}/decision`,chief,'POST',{decision:'APPROVE'});assert.equal(approved.status,201,JSON.stringify(approved.body));
    assert.equal(approved.body.status,'ACTIVE');assert(approved.body.expiresAt);
    await db.emergencyAccessRequest.update({where:{id:BigInt(created.body.id)},data:{expiresAt:new Date(Date.now()-1000)}});
    const expired=await request('/dba/emergency',dba);assert.equal(expired.status,200);assert.equal(expired.body.find(x=>x.id===created.body.id).status,'EXPIRED');
    await db.emergencyAccessRequest.delete({where:{id:BigInt(created.body.id)}});
  });
  await check('Реальная резервная копия через API',async()=>{
    const r=await request('/dba/backups',dba,'POST');assert.equal(r.status,201,JSON.stringify(r.body));
    assert(require('node:fs').statSync(r.body.filePath).size>0);assert.match(r.body.checksum,/^[a-f0-9]{64}$/);
  });
}
main().catch(()=>{process.exitCode=1;}).finally(async()=>{
  await db.$disconnect();for(const child of children)child.kill();
  mkdirSync(resolve(__dirname,'../delivery'),{recursive:true});writeFileSync(resolve(__dirname,'../delivery/integration-results.json'),JSON.stringify({date:new Date().toISOString(),results},null,2));
  console.log(`${results.filter(r=>r.status==='PASS').length}/${results.length} passed`);
});
