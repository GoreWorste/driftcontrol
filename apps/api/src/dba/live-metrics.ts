import { PrismaClient } from '@prisma/client';

export async function liveHealth(db: PrismaClient) {
  const [rows, estimatedTables] = await Promise.all([
    db.$queryRaw<{
      connections: number; maxConnections: number; cacheHit: number; sizeMb: number;
      recovery: boolean; replicas: number; databaseRole: string;
    }[]>`
      SELECT (SELECT count(*)::int FROM pg_stat_activity WHERE datname = current_database()) AS connections,
        current_setting('max_connections')::int AS "maxConnections",
        coalesce(round(100.0 * blks_hit / nullif(blks_hit + blks_read, 0), 2), 100)::float8 AS "cacheHit",
        (pg_database_size(current_database()) / 1024.0 / 1024)::float8 AS "sizeMb",
        pg_is_in_recovery() AS recovery,
        (SELECT count(*)::int FROM pg_stat_replication) AS replicas,
        current_user::text AS "databaseRole"
      FROM pg_stat_database WHERE datname = current_database()`,
    db.$queryRaw<{ tableName: string; estimatedRows: number }[]>`
      SELECT relname AS "tableName", n_live_tup::float8 AS "estimatedRows"
      FROM pg_stat_user_tables
      WHERE schemaname = 'public' AND relname IN ('users', 'applications', 'stages', 'audit_log')
      ORDER BY relname`,
  ]);
  const m = rows[0];
  return {
    status: m.connections < m.maxConnections * 0.8 ? 'healthy' : 'warning',
    databaseRole: m.databaseRole,
    metrics: { cache_hit_ratio: { value: m.cacheHit, unit: '%' }, active_connections: { value: m.connections, unit: 'count' }, db_size_mb: { value: m.sizeMb, unit: 'MB' } },
    tableCounts: Object.fromEntries(estimatedTables.map(({ tableName, estimatedRows }) => [tableName, estimatedRows])),
    thresholds: {
      cacheHitRatio: { value: m.cacheHit, threshold: 95, ok: m.cacheHit >= 95 },
      activeConnections: { value: m.connections, threshold: m.maxConnections * 0.8, ok: m.connections < m.maxConnections * 0.8 },
    },
    replication: { mode: m.recovery ? 'standby' : m.replicas > 0 ? 'primary' : 'standalone', connectedReplicas: m.replicas },
  };
}

export async function livePerformance(db: PrismaClient) {
  const [unusedIndexes, tableBloat] = await Promise.all([
    db.$queryRaw`
      SELECT relname AS "table", indexrelname AS index,
        idx_scan::float8 AS scans, pg_size_pretty(pg_relation_size(indexrelid)) AS size
      FROM pg_stat_user_indexes WHERE schemaname = 'public' AND idx_scan = 0
      ORDER BY pg_relation_size(indexrelid) DESC LIMIT 20`,
    db.$queryRaw`
      SELECT relname AS "table",
        coalesce(round(100.0 * n_dead_tup / nullif(n_live_tup + n_dead_tup, 0), 2), 0)::float8 AS "deadPct",
        greatest(last_autovacuum, last_vacuum) AS "lastVacuum"
      FROM pg_stat_user_tables WHERE schemaname = 'public'
      ORDER BY n_dead_tup DESC LIMIT 20`,
  ]);
  return { unusedIndexes, tableBloat };
}

export async function livePrivileges(db: PrismaClient) {
  const [roles, checks, [connection]] = await Promise.all([
    db.$queryRaw`
      SELECT rolname AS name, CASE WHEN rolcanlogin THEN 'LOGIN' ELSE 'NOLOGIN' END AS type,
        coalesce(shobj_description(oid, 'pg_authid'), '') AS description
      FROM pg_roles WHERE left(rolname, 3) = 'dc_' ORDER BY rolname`,
    db.$queryRaw<{ name: string; passed: boolean }[]>`
      SELECT 'Роли приложения, аналитики, АБД и мигратора существуют без SUPERUSER' AS name,
        (SELECT count(*) = 4 AND bool_and(NOT rolsuper) FROM pg_roles
          WHERE rolname IN ('dc_app_rw', 'dc_analyst_ro', 'dc_dba', 'dc_migrator')) AS passed
      UNION ALL SELECT 'dc_dba не читает и не изменяет заявки, оценки и результаты',
        NOT EXISTS (SELECT FROM unnest(ARRAY['public.applications', 'public.qualification_scores', 'public.stage_results']) AS t(relation)
          WHERE has_table_privilege('dc_dba', relation, 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE')
             OR has_any_column_privilege('dc_dba', relation, 'SELECT,INSERT,UPDATE'))
      UNION ALL SELECT 'dc_analyst_ro не читает и не изменяет таблицу заявок',
        NOT has_table_privilege('dc_analyst_ro', 'public.applications', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE')
        AND NOT has_any_column_privilege('dc_analyst_ro', 'public.applications', 'SELECT,INSERT,UPDATE')
      UNION ALL SELECT 'dc_dba и dc_app_rw не изменяют и не удаляют аудит',
        NOT has_table_privilege('dc_dba', 'public.audit_log', 'UPDATE,DELETE,TRUNCATE')
        AND NOT has_any_column_privilege('dc_dba', 'public.audit_log', 'UPDATE')
        AND NOT has_table_privilege('dc_app_rw', 'public.audit_log', 'UPDATE,DELETE,TRUNCATE')
        AND NOT has_any_column_privilege('dc_app_rw', 'public.audit_log', 'UPDATE')`,
    db.$queryRaw<{ name: string }[]>`SELECT current_user::text AS name`,
  ]);
  return { databaseRole: connection.name, roles, securityChecks: checks };
}
