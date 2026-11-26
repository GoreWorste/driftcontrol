import { PrismaService } from '../prisma/prisma.service';

export async function liveHealth(db: PrismaService) {
  const rows = await db.$queryRaw<{ connections: number; max_connections:number; cache_hit:number; size_mb:number }[]>`
    SELECT (SELECT count(*)::int FROM pg_stat_activity WHERE datname=current_database()) AS connections,
      current_setting('max_connections')::int AS max_connections,
      coalesce(round(100.0*blks_hit/nullif(blks_hit+blks_read,0),2),100)::float8 AS cache_hit,
      (pg_database_size(current_database())/1024.0/1024)::float8 AS size_mb
    FROM pg_stat_database WHERE datname=current_database()`;
  const m=rows[0];
  return { status: m.connections < m.max_connections*.8 ? 'healthy':'warning',
    metrics:{ cache_hit_ratio:{value:m.cache_hit,unit:'%'},active_connections:{value:m.connections,unit:'count'},db_size_mb:{value:m.size_mb,unit:'MB'} },
    tableCounts:{users:await db.user.count(),applications:await db.application.count(),stages:await db.stage.count(),auditLogs:await db.auditLog.count()},
    thresholds:{ cacheHitRatio:{value:m.cache_hit,threshold:95,ok:m.cache_hit>=95},activeConnections:{value:m.connections,threshold:m.max_connections*.8,ok:m.connections<m.max_connections*.8} },
    replication:'Standalone: replication lag is not measured',
  };
}
export async function livePerformance(db: PrismaService) {
  const unusedIndexes=await db.$queryRaw`SELECT relname AS "table", indexrelname AS index, idx_scan::int AS scans, pg_size_pretty(pg_relation_size(indexrelid)) AS size FROM pg_stat_user_indexes WHERE idx_scan=0 LIMIT 20`;
  const tableBloat=await db.$queryRaw`SELECT relname AS "table", coalesce(round(100.0*n_dead_tup/nullif(n_live_tup+n_dead_tup,0),2),0)::float8 AS "deadPct", coalesce(last_autovacuum,last_vacuum)::text AS "lastVacuum" FROM pg_stat_user_tables ORDER BY n_dead_tup DESC LIMIT 20`;
  return {slowQueries:[],unusedIndexes,tableBloat,recentMetrics:[],note:'Медленные запросы требуют отдельно включённого pg_stat_statements. deadPct — оценка мёртвых строк, не физического раздувания.'};
}
export async function livePrivileges(db: PrismaService) {
  const roles=await db.$queryRaw`SELECT rolname AS name, CASE WHEN rolcanlogin THEN 'LOGIN' ELSE 'NOLOGIN' END AS type, coalesce(shobj_description(oid,'pg_authid'),'') AS description FROM pg_roles WHERE rolname LIKE 'dc_%' ORDER BY rolname`;
  const checks=await db.$queryRaw<{name:string;passed:boolean}[]>`
    SELECT 'Прикладные роли существуют и не SUPERUSER' AS name,
      (SELECT count(*)>=3 AND bool_and(NOT rolsuper) FROM pg_roles WHERE rolname IN ('dc_app_rw','dc_reports','dc_dba')) AS passed
    UNION ALL SELECT 'dc_dba без SELECT на applications',
      CASE WHEN EXISTS(SELECT FROM pg_roles WHERE rolname='dc_dba') THEN NOT has_table_privilege('dc_dba','applications','SELECT') ELSE false END
    UNION ALL SELECT 'dc_dba без SELECT на qualification_scores',
      CASE WHEN EXISTS(SELECT FROM pg_roles WHERE rolname='dc_dba') THEN NOT has_table_privilege('dc_dba','qualification_scores','SELECT') ELSE false END
    UNION ALL SELECT 'dc_reports без INSERT на applications',
      CASE WHEN EXISTS(SELECT FROM pg_roles WHERE rolname='dc_reports') THEN NOT has_table_privilege('dc_reports','applications','INSERT') ELSE false END
    UNION ALL SELECT 'dc_app_rw не изменяет audit_log',
      CASE WHEN EXISTS(SELECT FROM pg_roles WHERE rolname='dc_app_rw') THEN NOT has_table_privilege('dc_app_rw','audit_log','UPDATE,DELETE,TRUNCATE') ELSE false END`;
  return {roles,securityChecks:checks};
}
