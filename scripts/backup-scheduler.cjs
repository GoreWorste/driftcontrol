const {resolve}=require('node:path');
require('../apps/api/node_modules/dotenv').config({path:resolve(__dirname,'..',process.env.DRIFT_ENV_FILE||'.env')});
const {PrismaClient}=require('../apps/api/node_modules/@prisma/client');
const {backup}=require('./pg-tools.cjs');
const db=new PrismaClient();
async function tick(){
  try{
    const artifact=await backup();
    await db.$transaction(async tx=>{
      const row=await tx.dbaBackup.create({data:{backupType:'FULL',filePath:artifact.filePath,sizeBytes:BigInt(artifact.sizeBytes),checksum:artifact.checksum,status:'COMPLETED'}});
      await tx.auditLog.create({data:{action:'dba.backup.scheduled',objectType:'backup',objectId:row.id}});
    });
    console.log(new Date().toISOString(),'Backup completed');
  }catch{console.error(new Date().toISOString(),'Backup failed');}
  setTimeout(tick,24*60*60*1000);
}
tick();
