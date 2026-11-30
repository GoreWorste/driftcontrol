const {performance}=require('node:perf_hooks');
const {writeFileSync,mkdirSync}=require('node:fs');
const {resolve}=require('node:path');
async function main(){
  const base=process.env.TEST_API_URL||'http://127.0.0.1:3001';
  const login=await fetch(base+'/auth/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({login:'organizer',password:'password123'})});
  if(!login.ok)throw Error('Login failed');const {accessToken}=await login.json();
  const n=Number(process.env.LOAD_REQUESTS||120),concurrency=8,times=[];let next=0,failed=0;
  const start=performance.now();
  await Promise.all(Array.from({length:concurrency},async()=>{while(next<n){next++;const t=performance.now();try{const r=await fetch(base+'/stages',{headers:{authorization:`Bearer ${accessToken}`},signal:AbortSignal.timeout(5000)});await r.arrayBuffer();if(!r.ok)failed++;}catch{failed++;}times.push(performance.now()-t);}}));
  times.sort((a,b)=>a-b);const seconds=(performance.now()-start)/1000;
  const result={date:new Date().toISOString(),endpoint:'GET /stages',requests:n,concurrency,failed,seconds,rps:n/seconds,p50ms:times[Math.ceil(n*.5)-1],p95ms:times[Math.ceil(n*.95)-1],maxMs:times.at(-1),dataset:'150 пользователей, 9 этапов, 722 заявки; PostgreSQL 17, локальный учебный стенд'};
  mkdirSync(resolve(__dirname,'../delivery'),{recursive:true});writeFileSync(resolve(__dirname,'../delivery/load-results.json'),JSON.stringify(result,null,2));console.log(result);if(failed)process.exitCode=1;
}
main().catch(e=>{console.error(e.message);process.exitCode=1;});
