-- Apply after 00_roles_privileges.sql and before prisma migrate deploy.
-- Run as bootstrap administrator in the dedicated DriftControl database.
BEGIN;

CREATE SCHEMA IF NOT EXISTS dba AUTHORIZATION dc_migrator;
ALTER SCHEMA public OWNER TO dc_migrator;
ALTER SCHEMA dba OWNER TO dc_migrator;

DO $ownership$
DECLARE
  object record;
  tables text[] := ARRAY[
    '_prisma_migrations', 'users', 'roles', 'permissions', 'role_permissions',
    'user_roles', 'user_settings', 'refresh_tokens', 'audit_log',
    'emergency_access_requests', 'seasons', 'championships', 'stages', 'tracks',
    'teams', 'coaches', 'drivers', 'team_members', 'cars', 'car_classes',
    'application_statuses', 'applications', 'stage_results', 'judge_assignments',
    'qualification_scores', 'championship_standings', 'import_jobs', 'import_rows',
    'dba_metrics_history', 'dba_maintenance_jobs', 'dba_backups', 'ticket_reservations'
  ];
  public_views text[] := ARRAY[
    'v_stages_active', 'v_applications_registry', 'v_championship_leaderboard',
    'v_users_directory_masked', 'v_application_status_summary'
  ];
  dba_views text[] := ARRAY[
    'v_active_dbas', 'v_schema_migrations', 'v_partitions', 'v_infrastructure_audit'
  ];
BEGIN
  -- CREATE SCHEMA IF NOT EXISTS in migrations checks the database CREATE privilege even when the schema exists.
  EXECUTE format('GRANT CONNECT, CREATE ON DATABASE %I TO dc_migrator', current_database());

  FOR object IN
    SELECT n.nspname, c.relname, c.relkind
      FROM pg_class AS c
      JOIN pg_namespace AS n ON n.oid = c.relnamespace
     WHERE (c.relkind IN ('r', 'p') AND n.nspname = 'public' AND c.relname = ANY (tables))
        OR (c.relkind = 'v' AND n.nspname = 'public' AND c.relname = ANY (public_views))
        OR (c.relkind = 'v' AND n.nspname = 'dba' AND c.relname = ANY (dba_views))
  LOOP
    EXECUTE format('ALTER %s %I.%I OWNER TO dc_migrator',
      CASE WHEN object.relkind = 'v' THEN 'VIEW' ELSE 'TABLE' END,
      object.nspname, object.relname);
  END LOOP;

  -- Serial sequences owned by the transferred tables move with their tables.
  FOR object IN
    SELECT n.nspname, p.proname, p.prokind, pg_get_function_identity_arguments(p.oid) AS args
      FROM pg_proc AS p
      JOIN pg_namespace AS n ON n.oid = p.pronamespace
     WHERE (n.nspname = 'public' AND p.proname IN (
              'fn_stage_registration_is_open', 'fn_count_active_applications',
              'sp_submit_application', 'sp_change_application_status',
              'sp_refresh_championship_standings', 'pr_submit_application',
              'pr_change_application_status', 'pr_refresh_standings',
              'trg_audit_log_immutable', 'trg_application_before_insert',
              'trg_stage_results_validate', 'trg_result_stage_consistency',
              'check_qualification_score'
            ))
        OR (n.nspname = 'dba' AND p.proname IN ('mask_phone', 'mask_email'))
  LOOP
    EXECUTE format('ALTER %s %I.%I(%s) OWNER TO dc_migrator',
      CASE WHEN object.prokind = 'p' THEN 'PROCEDURE' ELSE 'FUNCTION' END,
      object.nspname, object.proname, object.args);
  END LOOP;
END
$ownership$;

-- Defaults for upcoming deploys; new objects get allowlists in 01.
ALTER DEFAULT PRIVILEGES FOR ROLE dc_migrator REVOKE EXECUTE ON ROUTINES FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE dc_migrator IN SCHEMA public, dba
  REVOKE ALL PRIVILEGES ON TABLES FROM PUBLIC, dc_app_rw, dc_dba, dc_analyst_ro, dc_reports, dc_backup;
ALTER DEFAULT PRIVILEGES FOR ROLE dc_migrator IN SCHEMA public, dba
  REVOKE ALL PRIVILEGES ON SEQUENCES FROM PUBLIC, dc_app_rw, dc_dba, dc_analyst_ro, dc_reports, dc_backup;

COMMIT;
