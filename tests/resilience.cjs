const {spawn}=require('node:child_process');
const {resolve}=require('node:path');
const {writeFileSync,mkdirSync}=require('node:fs');
const assert=require('node:assert/strict');
const {readConfig,requireDatabaseUrl}=require('../scripts/db-config.cjs');
const {env}=readConfig();
const children=[];const results=[];
async function wait(url){for(let i=0;i<150;i++){try{return await fetch(url,{signal:AbortSignal.timeout(500)});}catch{}await new Promise(r=>setTimeout(r,200));}throw Error('Service did not start');}
async function main(){
  const {BOOTSTRAP_DATABASE_URL,MIGRATION_DATABASE_URL,RESTORE_DATABASE_URL,DATABASE_URL,...runtimeEnv}=process.env;
  children.push(spawn(process.execPath,[resolve('apps/api/dist/main.js')],{env:{...runtimeEnv,API_PORT:'3005',REPORTS_URL:'http://127.0.0.1:1'},stdio:'ignore',windowsHide:true}));
  assert.equal((await wait('http://127.0.0.1:3005/health')).status,200);
  const login=await fetch('http://127.0.0.1:3005/auth/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({login:'chief',password:'password123'})});
  assert.equal(login.status,201);
  const {accessToken}=await login.json();const headers={authorization:`Bearer ${accessToken}`};
  assert.equal((await fetch('http://127.0.0.1:3005/reports/summary',{headers})).status,503);
  assert.equal((await fetch('http://127.0.0.1:3005/stages',{headers})).status,200);
  results.push({name:'Недоступный reports: 503 для сводки, 200 для ядра',status:'PASS'});
  const bad=requireDatabaseUrl(env,'REPORTS_DATABASE_URL');bad.port='1';bad.searchParams.set('connect_timeout','1');
  children.push(spawn(process.execPath,[resolve('apps/reports/src/server.cjs')],{env:{...runtimeEnv,REPORTS_PORT:'3004',REPORTS_DATABASE_URL:bad.toString()},stdio:'ignore',windowsHide:true}));
  assert.equal((await wait('http://127.0.0.1:3004/health')).status,503);
  results.push({name:'Потеря соединения с PostgreSQL возвращает 503',status:'PASS'});
}
main().catch(e=>{results.push({name:e.message,status:'FAIL'});process.exitCode=1;}).finally(()=>{
  for(const child of children)child.kill();mkdirSync('delivery',{recursive:true});writeFileSync('delivery/resilience-results.json',JSON.stringify({date:new Date().toISOString(),results},null,2));console.log(results);
});
