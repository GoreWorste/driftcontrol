const { test } = require('node:test');
const assert = require('node:assert/strict');
const { ROLE_PERMISSIONS, loginSchema, registerSchema } = require('../packages/shared/dist');
const { idValue, pageValue } = require('../apps/api/dist/common/input');
const { PermissionsGuard } = require('../apps/api/dist/auth/permissions.guard');
const { JwtAuthGuard } = require('../apps/api/dist/auth/jwt-auth.guard');
const context = req => ({ getHandler:()=>()=>{},switchToHttp:()=>({getRequest:()=>req}) });
test('DBA и организатор имеют раздельные полномочия',()=>{
  assert(!ROLE_PERMISSIONS.DBA.includes('application.approve'));
  assert(!ROLE_PERMISSIONS.ORGANIZER.includes('dba.backup.manage'));
  assert(!ROLE_PERMISSIONS.DRIVER.includes('application.approve'));
});
test('Валидация отклоняет неверные типы и email',()=>{
  assert(!loginSchema.safeParse({login:[],password:{}}).success);
  assert(!registerSchema.safeParse({login:'abc',password:'password123',email:'broken',fullName:'Иван'}).success);
});
test('Идентификаторы и пагинация не принимают дроби и SQL',()=>{
  for(const value of ['-1','1.2','NaN','0','1;DROP TABLE users']) assert.throws(()=>idValue(value));
  for(const value of ['0','-1','2.2','abc','101']) assert.throws(()=>pageValue(value,25,100));
  assert.equal(idValue('12'),12n); assert.equal(pageValue(undefined,25),25);
});
test('Отказ RBAC фиксируется в аудите',async()=>{
  const entries=[];
  const guard = new PermissionsGuard({get:()=>['application.approve']},{log:async data=>entries.push(data)});
  await assert.rejects(guard.canActivate(context({user:{sub:'1',permissions:[]},headers:{}})),/Недостаточно прав/);
  assert.equal(entries[0].action,'access.denied');
});
test('RBAC пропускает разрешённую операцию',async()=>{
  const guard = new PermissionsGuard({get:()=>['stage.read']},{log:async()=>{throw Error('unexpected audit');}});
  assert.equal(await guard.canActivate(context({user:{permissions:['stage.read']},headers:{}})),true);
});
test('JWT guard отклоняет поддельный и отсутствующий токен',async()=>{
  const guard = new JwtAuthGuard({verify:()=>{throw Error('bad signature');}},{});
  await assert.rejects(guard.canActivate(context({headers:{}})));
  await assert.rejects(guard.canActivate(context({headers:{authorization:'Bearer fake'}})));
});
test('Отключённый пользователь теряет доступ с действующим JWT',async()=>{
  const guard = new JwtAuthGuard({verify:()=>({sub:'1'})},{user:{findUnique:async()=>({isActive:false,roles:[]})}});
  await assert.rejects(guard.canActivate(context({headers:{authorization:'Bearer valid'}})));
});
test('Права перечитываются из БД после выдачи токена',async()=>{
  const guard = new JwtAuthGuard({verify:()=>({sub:'1',permissions:['dba.backup.manage']})},{user:{findUnique:async()=>({isActive:true,archivedAt:null,roles:[{role:{code:'DRIVER'}}]})}});
  const req={headers:{authorization:'Bearer valid'}};
  await guard.canActivate(context(req)); assert(!req.user.permissions.includes('dba.backup.manage'));
});
