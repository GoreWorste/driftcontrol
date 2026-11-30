const assert = require('node:assert/strict');
const { resolve } = require('node:path');
const { mkdirSync,writeFileSync } = require('node:fs');
const { spawn } = require('node:child_process');
const { readConfig, requireDatabaseUrl } = require('../scripts/db-config.cjs');
const { PrismaClient } = require('../apps/api/node_modules/@prisma/client');
const { env } = readConfig();
function databaseClient(variable) {
  return new PrismaClient({ datasources: { db: { url: requireDatabaseUrl(env, variable).toString() } } });
}
const db = databaseClient('MIGRATION_DATABASE_URL');
const appDb = databaseClient('APP_DATABASE_URL');
const analystDb = databaseClient('REPORTS_DATABASE_URL');
const dbaDb = databaseClient('DBA_DATABASE_URL');
const base = env.TEST_API_URL || 'http://127.0.0.1:3001';
const results=[]; const children=[];
async function check(name,fn) { const start=Date.now(); try {await fn(); results.push({name,status:'PASS',ms:Date.now()-start});console.log('PASS',name);} catch(e){results.push({name,status:'FAIL',message:e.message});console.error('FAIL',name,e.message);throw e;} }
async function request(path,token,method='GET',body) {
  const res=await fetch(base+path,{method,headers:{'content-type':'application/json',...(token?{authorization:`Bearer ${token}`}:{})},body:body?JSON.stringify(body):undefined,signal:AbortSignal.timeout(8000)});
  return {status:res.status,body:await res.json()};
}
async function dropTicket(code) { if(typeof code==='string'&&/^DC-[A-Z0-9]{6}$/.test(code)) await db.ticketReservation.deleteMany({where:{code}}); }
async function login(login) { const r=await request('/auth/login',null,'POST',{login,password:'password123'});assert.equal(r.status,201);return r.body.accessToken; }
async function main() {
  if(process.argv.includes('--start')) {
    const { BOOTSTRAP_DATABASE_URL, MIGRATION_DATABASE_URL, RESTORE_DATABASE_URL, DATABASE_URL, ...runtimeEnv } = process.env;
    for(const file of ['apps/api/dist/main.js','apps/reports/src/server.cjs']) children.push(spawn(process.execPath,[resolve(__dirname,'..',file)],{env:runtimeEnv,stdio:'ignore',windowsHide:true}));
    let ready=false;
    for(let i=0;i<100;i++){try {const r=await fetch(base+'/health');const s=await fetch('http://127.0.0.1:3002/health');if(r.ok&&s.ok){ready=true;break;}}catch{} await new Promise(r=>setTimeout(r,200));}
    assert(ready,'Services did not start');
  }
  let driver,organizer,dba,dba2,judge,judge2,chief,guest;
  await check('API и PostgreSQL доступны',async()=>assert.equal((await request('/health')).status,200));
  await check('Гостевая витрина показывает только опубликованное расписание и итоги без входа',async()=>{
    const r=await request('/public');assert.equal(r.status,200);
    const stages=r.body.championships.flatMap(c=>c.stages);assert(stages.length>0);
    for(const item of stages){
      const dbStage=await db.stage.findUniqueOrThrow({where:{id:BigInt(item.id)},select:{status:true,schedulePublishedAt:true}});
      assert(dbStage.status==='PUBLISHED' || dbStage.schedulePublishedAt);
      assert.equal(item.resultsPublished,dbStage.status==='PUBLISHED');
      if(!item.resultsPublished)assert.deepEqual(item.results,[]);
    }
  });
  await check('Без JWT доступ запрещён',async()=>assert.equal((await request('/applications')).status,401));
  await check('Некорректный JSON DTO отклоняется',async()=>assert.equal((await request('/auth/login',null,'POST',{login:[],password:{}})).status,400));
  await check('Неизвестная учётная запись не получает JWT',async()=>assert.equal((await request('/auth/login',null,'POST',{login:'unknown_integration_account',password:'wrong-password'})).status,401));
  await check('Попытка SQL-инъекции в логин не обходит проверку и не повреждает данные',async()=>{
    assert.equal((await request('/auth/login',null,'POST',{login:"' OR '1'='1' --",password:"' OR '1'='1' --"})).status,401);
    const [{count}]=await db.$queryRaw`SELECT count(*)::int AS count FROM users`;
    assert(count>=150);
  });
  await check('Вход бизнес- и инфраструктурных ролей',async()=>{
    [driver,organizer,dba,dba2,judge,judge2,chief,guest]=await Promise.all(
      ['driver1','organizer','dba','dba2','judge','judge2','chief','guest'].map(login)
    );
  });
  await check('Гость бронирует, ищет и возвращает билет; касса выдаёт билет и оформляет возврат',async()=>{
    const pub=await request('/public');const stage=pub.body.upcoming[0];assert(stage,'нет этапа с открытой бронью');
    assert.equal((await request('/tickets/my',null,'POST',{stageId:stage.id,phone:'+79000001122',quantity:1})).status,401);
    assert.equal((await request('/tickets/my',dba,'POST',{stageId:stage.id,phone:'+79000001122',quantity:1})).status,403);
    assert.equal((await request('/tickets/my',guest,'POST',{stageId:stage.id,phone:'12345',quantity:1})).status,400);
    assert.equal((await request('/tickets/my',guest,'POST',{stageId:stage.id,phone:'+79000001122',quantity:0})).status,400);
    const over=await request('/tickets/my',guest,'POST',{stageId:stage.id,phone:'+79000001122',quantity:stage.ticketsLeft+1});
    assert.equal(over.status,stage.ticketsLeft+1>pub.body.tickets.capacity?400:409);
    const closed=pub.body.championships.flatMap(c=>c.stages).find(s=>s.resultsPublished);
    assert.equal((await request('/tickets/my',guest,'POST',{stageId:closed.id,phone:'89000001122',quantity:1})).status,400);
    const booked=await request('/tickets/my',guest,'POST',{stageId:stage.id,phone:'8 (900) 000-11-22',quantity:2,ticketType:'PADDOCK'});
    assert.equal(booked.status,201,JSON.stringify(booked.body));assert.match(booked.body.code,/^DC-[A-Z0-9]{6}$/);
    assert.equal(booked.body.status,'RESERVED');assert.equal(booked.body.price,7000);assert(!booked.body.phone.includes('0001122'));
    try {
      const mineList=await request('/tickets/my',guest);assert.equal(mineList.status,200);assert(mineList.body.items.some(t=>t.code===booked.body.code));
      assert.equal((await request('/tickets/my',driver)).status,200);
      const spare=await request('/tickets/my',guest,'POST',{stageId:stage.id,phone:'+79000001124',quantity:1});
      try {
        assert.equal((await request(`/tickets/my/${spare.body.code}/cancel`,driver,'POST',{})).status,404);
        const cancelled=await request(`/tickets/my/${spare.body.code}/cancel`,guest,'POST',{});
        assert.equal(cancelled.status,201,JSON.stringify(cancelled.body));assert.equal(cancelled.body.status,'CANCELLED');
        assert.equal((await request(`/tickets/my/${spare.body.code}/cancel`,guest,'POST',{})).status,409);
      } finally { await dropTicket(spare.body.code); }
      assert.equal((await request('/tickets')).status,401);
      assert.equal((await request('/tickets',driver)).status,403);
      assert.equal((await request('/tickets',dba)).status,403);
      const list=await request('/tickets?status=RESERVED',organizer);assert.equal(list.status,200);
      const mine=list.body.items.find(t=>t.code===booked.body.code);assert(mine);
      const issued=await request(`/tickets/${mine.id}`,organizer,'PATCH',{status:'ISSUED'});assert.equal(issued.status,200,JSON.stringify(issued.body));assert.equal(issued.body.status,'ISSUED');
      assert.equal((await request(`/tickets/${mine.id}`,organizer,'PATCH',{status:'CANCELLED'})).status,409);
      assert.equal((await request(`/tickets/my/${booked.body.code}/cancel`,guest,'POST',{})).status,409);
      const searched=await request('/tickets?q=%2B7%20900%20000-11-22',organizer);assert.equal(searched.status,200);assert(searched.body.items.some(t=>t.code===booked.body.code));
      const returned=await request(`/tickets/${mine.id}`,organizer,'PATCH',{status:'RETURNED'});assert.equal(returned.status,200);assert.equal(returned.body.status,'RETURNED');
      assert.equal((await request(`/tickets/${mine.id}`,organizer,'PATCH',{status:'RETURNED'})).status,409);
      assert(await db.auditLog.findFirst({where:{action:'ticket.issue',objectId:BigInt(mine.id)}}));
      assert(await db.auditLog.findFirst({where:{action:'ticket.return',objectId:BigInt(mine.id)}}));
    } finally {
      await dropTicket(booked.body.code);
    }
  });
  await check('Пилот не может создавать копии',async()=>assert.equal((await request('/dba/backups',driver,'POST')).status,403));
  await check('DBA не читает бизнес-реестр',async()=>assert.equal((await request('/applications',dba)).status,403));
  await check('Некорректная пагинация возвращает 400',async()=>assert.equal((await request('/applications?page=-1',driver)).status,400));
  await check('Пилот видит только собственные заявки',async()=>{const mine=await request('/me/applications',driver);const all=await request('/applications',driver);assert(mine.body.items.every(a=>a.isOwn));assert.equal(all.body.total,mine.body.total);});
  await check('Глобальный поиск ограничивает заявки областью доступа пилота',async()=>{const r=await request('/search?q=Пилотов',driver);assert.equal(r.status,200);assert(r.body.items.filter(x=>x.kind==='Заявка').every(x=>x.title.includes('Пилотов 1')));});
  await check('CSV-импорт закрыт для пилота',async()=>assert.equal((await request('/imports/preview',driver,'POST',{csv:'stage_id,driver_license,car_vin,car_number\n'})).status,403));
  await check('Отчётный сервис вызывается через ядро для главного организатора',async()=>{
    const r=await request('/reports/summary',chief);assert.equal(r.status,200);
    assert(Array.isArray(r.body.applicationsByStatus));
    assert.equal((await request('/reports/summary',organizer)).status,403);
  });
  await check('Рейтинг и загрузка судей доступны главному организатору',async()=>{
    const summary=await request('/dashboard/stats',chief);assert.equal(summary.status,200);
    assert(summary.body.business.judgeWorkload.length>0);
    assert('topStandings' in summary.body.business);
    const schedule=await request('/dashboard/stats',organizer);assert.equal(schedule.status,200);
    assert('applicationsPerStage' in schedule.body.business);
    assert.deepEqual(schedule.body.business.judgeWorkload,[]);
    assert.deepEqual(schedule.body.business.topStandings,[]);
  });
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
    await check('Организатор публикует расписание без результатов',async()=>{
      const route=`/stages/${stage.id}/schedule`;
      assert.equal((await request(route,chief,'PATCH',{published:true})).status,403);
      assert.equal((await request(route,organizer,'PATCH',{published:true})).status,200);
      const guest=(await request('/public')).body.championships.flatMap(championship=>championship.stages);
      const visible=guest.find(item=>item.id===String(stage.id));
      assert(visible);
      assert.equal(visible.resultsPublished,false);
      assert.deepEqual(visible.results,[]);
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
      const statusRoute=`/stages/${stage.id}/status`;
      assert.equal((await request(statusRoute,organizer,'PATCH',{status:'COMPLETED'})).status,403);
      assert.equal((await request(statusRoute,chief,'PATCH',{status:'COMPLETED'})).status,400);
      const assigned=await request('/judging/assignments',judge);assert.equal(assigned.status,200);
      const entry=assigned.body.find(s=>s.stage.id===String(stage.id));assert(entry);assert.equal(entry.applications.length,1);
      const app=entry.applications[0];
      assert.equal((await request(`/stages/${entry.stage.id}`,judge2)).status,404);
      assert.equal((await request(`/judging/stages/${entry.stage.id}/scores`,judge2,'POST',{applicationId:app.id,score:83.5})).status,403);
      const saved=await request(`/judging/stages/${entry.stage.id}/scores`,judge,'POST',{applicationId:app.id,score:83.5,reason:'Интеграционная проверка'});
      assert.equal(saved.status,201,JSON.stringify(saved.body));assert.equal(saved.body.score,83.5);
      const result=await db.stageResult.findUniqueOrThrow({where:{stageId_applicationId:{stageId:stage.id,applicationId:BigInt(app.id)}}});assert.equal(Number(result.qualificationTotal),83.5);
      assert.equal((await request(`/judging/stages/${entry.stage.id}/scores`,driver,'POST',{applicationId:app.id,score:101})).status,403);
      assert.equal((await request(`/judging/stages/${entry.stage.id}/scores`,judge,'POST',{applicationId:app.id,score:101})).status,400);
    });
    await check('Завершение этапа проверяет оценки и публикует итоговый рейтинг',async()=>{
      const completed=await request(`/stages/${stage.id}/status`,chief,'PATCH',{status:'COMPLETED'});assert.equal(completed.status,200,JSON.stringify(completed.body));
      const result=await db.stageResult.findFirstOrThrow({where:{stageId:stage.id}});assert.equal(result.isFinal,true);assert.equal(result.finalPlace,1);assert.notEqual(result.pointsAwarded,null);
      assert.equal((await request(`/stages/${stage.id}/status`,organizer,'PATCH',{status:'PUBLISHED'})).status,403);
      const published=await request(`/stages/${stage.id}/status`,chief,'PATCH',{status:'PUBLISHED'});assert.equal(published.status,200,JSON.stringify(published.body));
      const guest=await request('/public');assert(guest.body.championships.flatMap(c=>c.stages).some(s=>s.id===String(stage.id)&&s.resultsPublished&&s.results.length));
      const corrected=await request(`/judging/stages/${stage.id}/scores`,chief,'POST',{applicationId:String(result.applicationId),score:75,reason:'Корректировка после протеста'});assert.equal(corrected.status,201,JSON.stringify(corrected.body));
      assert.equal((await db.stage.findUniqueOrThrow({where:{id:stage.id},select:{status:true}})).status,'COMPLETED');
      const correction=await db.auditLog.findFirstOrThrow({where:{objectType:'qualification_score',action:'qualification.score.revision',reason:'Корректировка после протеста'}});assert(correction);
      const schedule=(await request('/public')).body.championships.flatMap(c=>c.stages).find(s=>s.id===String(stage.id));
      assert(schedule);assert.equal(schedule.resultsPublished,false);assert.deepEqual(schedule.results,[]);
      assert.equal((await request(`/stages/${stage.id}/status`,chief,'PATCH',{status:'PUBLISHED'})).status,200);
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
  await check('Отдельная учётная запись отчётов читает только агрегированное представление',async()=>{
    const [rights]=await analystDb.$queryRaw`
      SELECT current_user::text AS username,
             has_table_privilege(current_user,'public.applications','SELECT, INSERT, UPDATE, DELETE') AS applications,
             has_table_privilege(current_user,'public.users','SELECT') AS users,
             has_table_privilege(current_user,'public.v_applications_registry','SELECT') AS registry`;
    assert.equal(rights.username,'dc_analyst_login');
    assert.equal(rights.applications,false);
    assert.equal(rights.users,false);
    assert.equal(rights.registry,false);
    const [{count}]=await analystDb.$queryRaw`
      SELECT coalesce(sum(count),0)::int AS count FROM public.v_application_status_summary`;
    assert(count>0);
  });
  await check('Инфраструктурный SQL-логин работает с метаданными без прав на бизнес-строки и изменения аудита',async()=>{
    const [rights]=await dbaDb.$queryRaw`
      SELECT current_user::text AS username,
             has_table_privilege(current_user,'public.applications','SELECT, INSERT, UPDATE, DELETE') AS applications,
             has_table_privilege(current_user,'public.qualification_scores','SELECT, INSERT, UPDATE, DELETE') AS scores,
             has_table_privilege(current_user,'public.stage_results','SELECT, INSERT, UPDATE, DELETE') AS results,
             has_table_privilege(current_user,'public.audit_log','UPDATE, DELETE, TRUNCATE') AS audit_change,
             has_table_privilege(current_user,'dba.v_schema_migrations','SELECT') AS migration_metadata`;
    assert.deepEqual(rights,{
      username:'dc_dba_login',applications:false,scores:false,results:false,audit_change:false,migration_metadata:true,
    });
    const privileges=await request('/dba/privileges',dba);assert.equal(privileges.status,200);
    assert.equal(privileges.body.databaseRole,'dc_dba_login');
    assert.equal((await request('/dba/audit',dba)).status,200);
    assert.equal((await request('/dba/audit',chief)).status,403);
  });
  await check('Сервисный логин API отделён от мигратора, RLS в контекстном режиме ограничивает заявки пилота',async()=>{
    const [app]=await appDb.$queryRaw`
      SELECT current_user::text AS username, has_schema_privilege(current_user,'public','CREATE') AS schema_ddl,
             has_table_privilege(current_user,'public.audit_log','UPDATE,DELETE,TRUNCATE') AS audit_change`;
    assert.deepEqual(app,{username:'dc_app_login',schema_ddl:false,audit_change:false});
    const [fixture]=await db.$queryRaw`SELECT current_user::text AS username`;
    assert.equal(fixture.username,'dc_migrator');
    const ownDriver=await db.driver.findFirstOrThrow({where:{user:{login:'driver1'}},select:{id:true}});
    await appDb.$transaction(async tx=>{
      await tx.$executeRawUnsafe('SET LOCAL ROLE dc_app_rw');
      await tx.$queryRaw`SELECT set_config('app.roles','DRIVER',true)`;
      await tx.$queryRaw`SELECT set_config('app.driver_id',${ownDriver.id.toString()},true)`;
      const visible=await tx.$queryRaw`SELECT DISTINCT driver_id::text AS driver_id FROM applications WHERE archived_at IS NULL`;
      assert(visible.length>0);assert(visible.every(row=>row.driver_id===ownDriver.id.toString()));
    });
  });
  await check('Аварийная заявка требует подтверждения второго АБД и истекает через час',async()=>{
    const created=await request('/dba/emergency',dba,'POST',{reason:'Проверка двухстороннего согласования'});assert.equal(created.status,201);
    const route=`/dba/emergency/${created.body.id}/decision`;
    try {
      const selfApproval=await request(route,dba,'POST',{decision:'APPROVE'});assert.equal(selfApproval.status,403);
      assert.equal((await request(route,chief,'POST',{decision:'APPROVE'})).status,403);
      const approved=await request(route,dba2,'POST',{decision:'APPROVE'});assert.equal(approved.status,201,JSON.stringify(approved.body));
      assert.equal(approved.body.status,'ACTIVE');assert(approved.body.expiresAt);
      await db.emergencyAccessRequest.update({where:{id:BigInt(created.body.id)},data:{expiresAt:new Date(Date.now()-1000)}});
      const expired=await request('/dba/emergency',dba);assert.equal(expired.status,200);assert.equal(expired.body.find(x=>x.id===created.body.id).status,'EXPIRED');
    } finally {
      await db.emergencyAccessRequest.delete({where:{id:BigInt(created.body.id)}});
    }
  });
  await check('Реальная резервная копия через API',async()=>{
    const r=await request('/dba/backups',dba,'POST');assert.equal(r.status,201,JSON.stringify(r.body));
    const {basename}=require('node:path');
    const file=resolve(env.BACKUP_DIR||'backups',r.body.filePath);
    assert.equal(r.body.filePath,basename(r.body.filePath));
    assert(require('node:fs').statSync(file).size>0);assert.match(r.body.checksum,/^[a-f0-9]{64}$/);
  });
}
main().catch(()=>{process.exitCode=1;}).finally(async()=>{
  await Promise.all([db,appDb,analystDb,dbaDb].map(client=>client.$disconnect()));
  for(const child of children)child.kill();
  mkdirSync(resolve(__dirname,'../delivery'),{recursive:true});writeFileSync(resolve(__dirname,'../delivery/integration-results.json'),JSON.stringify({date:new Date().toISOString(),results},null,2));
  console.log(`${results.filter(r=>r.status==='PASS').length}/${results.length} passed`);
});
