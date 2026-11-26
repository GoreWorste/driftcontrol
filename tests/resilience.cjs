const {spawn}=require('node:child_process');
const {resolve}=require('node:path');
const {writeFileSync,mkdirSync}=require('node:fs');
const assert=require('node:assert/strict');
require('../apps/api/node_modules/dotenv').config({path:process.env.DRIFT_ENV_FILE||'.env'});
const children=[];const results=[];
async function wait(url){for(let i=0;i<150;i++){try{return await fetch(url,{signal:AbortSignal.timeout(500)});}catch{}await new Promise(r=>setTimeout(r,200));}throw Error('Service did not start');}
async function main(){
  children.push(spawn(process.execPath,[resolve('apps/api/dist/main.js')],{env:{...process.env,API_PORT:'3005',REPORTS_URL:'http://127.0.0.1:1'},stdio:'ignore',windowsHide:true}));
  assert.equal((await wait('http://127.0.0.1:3005/health')).status,200);
  const login=await fetch('http://127.0.0.1:3005/auth/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({login:'organizer',password:'password123'})});
  const {accessToken}=await login.json();const headers={authorization:`Bearer ${accessToken}`};
  assert.equal((await fetch('http://127.0.0.1:3005/reports/summary',{headers})).status,503);
  assert.equal((await fetch('http://127.0.0.1:3005/stages',{headers})).status,200);
  results.push({name:'Недоступный reports: 503 для сводки, 200 для ядра',status:'PASS'});
  const bad=new URL(process.env.DATABASE_URL);bad.port='1';bad.searchParams.set('connect_timeout','1');
  children.push(spawn(process.execPath,[resolve('apps/reports/src/server.cjs')],{env:{...process.env,REPORTS_PORT:'3004',DATABASE_URL:bad.toString(),REPORTS_DATABASE_URL:bad.toString()},stdio:'ignore',windowsHide:true}));
  assert.equal((await wait('http://127.0.0.1:3004/health')).status,503);
  results.push({name:'Потеря соединения с PostgreSQL возвращает 503',status:'PASS'});
}
main().catch(e=>{results.push({name:e.message,status:'FAIL'});process.exitCode=1;}).finally(()=>{
  for(const child of children)child.kill();mkdirSync('delivery',{recursive:true});writeFileSync('delivery/resilience-results.json',JSON.stringify({date:new Date().toISOString(),results},null,2));console.log(results);
});
