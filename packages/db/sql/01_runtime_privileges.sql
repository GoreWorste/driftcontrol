-- Apply with psql -X -v ON_ERROR_STOP=1 as the bootstrap administrator
-- after the roles, ownership transfer, and Prisma migrations are in place.
BEGIN;

DO $database$
BEGIN
  EXECUTE format('REVOKE ALL PRIVILEGES ON DATABASE %I FROM PUBLIC', current_database());
  EXECUTE format(
    'GRANT CONNECT ON DATABASE %I TO dc_app_rw, dc_analyst_ro, dc_dba, dc_migrator, dc_backup',
    current_database()
  );
END
$database$;

-- Clear broad grants made by earlier Go-Live scripts. The runtime grants
-- below cover named objects only. New tables remain closed by default.
REVOKE ALL PRIVILEGES ON SCHEMA public, dba
  FROM PUBLIC, dc_app_rw, dc_app_ro, dc_analyst_ro, dc_reports, dc_dba,
       dc_backup, dc_auditor, dc_monitor, dc_breakglass;
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public, dba
  FROM PUBLIC, dc_app_rw, dc_app_ro, dc_analyst_ro, dc_reports, dc_dba,
       dc_backup, dc_auditor, dc_monitor, dc_breakglass;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public, dba
  FROM PUBLIC, dc_app_rw, dc_app_ro, dc_analyst_ro, dc_reports, dc_dba,
       dc_backup, dc_auditor, dc_monitor, dc_breakglass;
REVOKE ALL PRIVILEGES ON ALL ROUTINES IN SCHEMA public, dba
  FROM PUBLIC, dc_app_rw, dc_app_ro, dc_analyst_ro, dc_reports, dc_dba,
       dc_backup, dc_auditor, dc_monitor, dc_breakglass;

-- Dedicated LOGIN roles get object access only through capability membership.
DO $direct_grants$
DECLARE
  login_name text;
BEGIN
  FOREACH login_name IN ARRAY ARRAY['dc_app_login', 'dc_analyst_login', 'dc_dba_login', 'dc_backup_login', 'dc_restore_login']
  LOOP
    IF EXISTS (SELECT FROM pg_roles WHERE rolname = login_name) THEN
      EXECUTE format('REVOKE ALL PRIVILEGES ON DATABASE %I FROM %I', current_database(), login_name);
      EXECUTE format('REVOKE ALL PRIVILEGES ON SCHEMA public, dba FROM %I', login_name);
      EXECUTE format('REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public, dba FROM %I', login_name);
      EXECUTE format('REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public, dba FROM %I', login_name);
      EXECUTE format('REVOKE ALL PRIVILEGES ON ALL ROUTINES IN SCHEMA public, dba FROM %I', login_name);
    END IF;
  END LOOP;
END
$direct_grants$;

ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON ROUTINES FROM PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA public, dba
  REVOKE ALL PRIVILEGES ON TABLES FROM PUBLIC, dc_app_rw, dc_analyst_ro, dc_reports, dc_dba, dc_backup;
ALTER DEFAULT PRIVILEGES IN SCHEMA public, dba
  REVOKE ALL PRIVILEGES ON SEQUENCES FROM PUBLIC, dc_app_rw, dc_analyst_ro, dc_reports, dc_dba, dc_backup;

GRANT USAGE ON SCHEMA public TO dc_app_rw, dc_analyst_ro, dc_dba, dc_backup;
GRANT USAGE ON SCHEMA dba TO dc_dba, dc_backup;

-- Business API: read tables used by its services, insert/update operational
-- records, only delete recalculated standings. The JWT layer scopes requests.
GRANT SELECT ON
  public.users, public.roles, public.user_roles, public.user_settings, public.refresh_tokens,
  public.audit_log, public.seasons, public.championships, public.stages, public.tracks,
  public.teams, public.coaches, public.team_members, public.drivers, public.cars, public.car_classes,
  public.application_statuses, public.applications, public.stage_results, public.judge_assignments,
  public.qualification_scores, public.championship_standings, public.import_jobs, public.import_rows,
  public.ticket_reservations
  TO dc_app_rw;
GRANT INSERT ON
  public.users, public.user_roles, public.user_settings, public.refresh_tokens, public.audit_log,
  public.stages, public.tracks, public.drivers, public.cars, public.car_classes, public.applications, public.stage_results,
  public.judge_assignments, public.qualification_scores, public.championship_standings,
  public.import_jobs, public.import_rows
  TO dc_app_rw;
GRANT UPDATE (full_name, email, phone, last_login_at, failed_attempts, locked_until, updated_at)
  ON public.users TO dc_app_rw;
GRANT UPDATE (revoked_at) ON public.refresh_tokens TO dc_app_rw;
GRANT UPDATE (name, city, address, length_m, surface, updated_at) ON public.tracks TO dc_app_rw;
GRANT UPDATE ON
  public.user_settings, public.stages, public.drivers, public.cars, public.car_classes,
  public.applications, public.stage_results, public.qualification_scores, public.import_jobs, public.import_rows
  TO dc_app_rw;
GRANT INSERT ON public.ticket_reservations TO dc_app_rw;
GRANT UPDATE (status, issued_at, issued_by) ON public.ticket_reservations TO dc_app_rw;
GRANT USAGE ON SEQUENCE public.ticket_reservations_id_seq TO dc_app_rw;
GRANT DELETE ON public.championship_standings TO dc_app_rw;
GRANT USAGE ON SEQUENCE
  public.users_id_seq, public.refresh_tokens_id_seq, public.audit_log_id_seq,
  public.stages_id_seq, public.tracks_id_seq, public.drivers_id_seq, public.cars_id_seq, public.car_classes_id_seq,
  public.applications_id_seq, public.stage_results_id_seq, public.judge_assignments_id_seq,
  public.qualification_scores_id_seq, public.championship_standings_id_seq,
  public.import_jobs_id_seq, public.import_rows_id_seq
  TO dc_app_rw;
GRANT EXECUTE ON FUNCTION
  public.fn_stage_registration_is_open(bigint),
  public.fn_count_active_applications(bigint),
  public.sp_submit_application(bigint, bigint, bigint, integer, bigint),
  public.sp_change_application_status(bigint, bigint, bigint, text)
  TO dc_app_rw;

-- No role grants or role edits are performed by the business service.
-- Public self-registration inserts the DRIVER or GUEST (spectator) assignment only.
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS user_roles_api_read ON public.user_roles;
CREATE POLICY user_roles_api_read ON public.user_roles FOR SELECT TO dc_app_rw USING (true);
DROP POLICY IF EXISTS user_roles_driver_registration ON public.user_roles;
CREATE POLICY user_roles_driver_registration ON public.user_roles FOR INSERT TO dc_app_rw
  WITH CHECK (role_id IN (SELECT id FROM public.roles WHERE code IN ('DRIVER', 'GUEST')));
DROP POLICY IF EXISTS user_roles_backup_read ON public.user_roles;
CREATE POLICY user_roles_backup_read ON public.user_roles FOR SELECT TO dc_backup USING (true);

-- The non-owner API uses one dedicated trusted login. Application business
-- scope is enforced by JWT guards. Context policies for non-login capability
-- sessions remain restrictive, including a judge's assignments.
DROP POLICY IF EXISTS applications_role_scope ON public.applications;
CREATE POLICY applications_role_scope ON public.applications FOR SELECT TO dc_app_rw
  USING (
    current_setting('app.roles', true) ~ '(^|,)(ORGANIZER|CHIEF_ORGANIZER)(,|$)'
    OR (
      current_setting('app.roles', true) ~ '(^|,)DRIVER(,|$)'
      AND driver_id = NULLIF(current_setting('app.driver_id', true), '')::bigint
    )
    OR (
      current_setting('app.roles', true) ~ '(^|,)JUDGE(,|$)'
      AND EXISTS (
        SELECT FROM public.judge_assignments AS assignment
         WHERE assignment.stage_id = applications.stage_id
           AND assignment.judge_user_id = NULLIF(current_setting('app.user_id', true), '')::bigint
      )
      AND status_id IN (SELECT id FROM public.application_statuses WHERE code = 'APPROVED')
    )
  );
DROP POLICY IF EXISTS qualification_scores_role_scope ON public.qualification_scores;
CREATE POLICY qualification_scores_role_scope ON public.qualification_scores FOR SELECT TO dc_app_rw
  USING (
    current_setting('app.roles', true) ~ '(^|,)CHIEF_ORGANIZER(,|$)'
    OR (
      current_setting('app.roles', true) ~ '(^|,)JUDGE(,|$)'
      AND judge_user_id = NULLIF(current_setting('app.user_id', true), '')::bigint
      AND EXISTS (
        SELECT FROM public.judge_assignments AS assignment
         WHERE assignment.stage_id = qualification_scores.stage_id
           AND assignment.judge_user_id = qualification_scores.judge_user_id
      )
    )
  );
DROP POLICY IF EXISTS applications_backend ON public.applications;
DROP POLICY IF EXISTS qualification_scores_backend ON public.qualification_scores;
DO $api$
BEGIN
  IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_app_login') THEN
    EXECUTE 'CREATE POLICY applications_backend ON public.applications
               FOR ALL TO dc_app_login USING (true) WITH CHECK (true)';
    EXECUTE 'CREATE POLICY qualification_scores_backend ON public.qualification_scores
               FOR ALL TO dc_app_login USING (true) WITH CHECK (true)';
  END IF;
END
$api$;
DROP POLICY IF EXISTS applications_backup_read ON public.applications;
CREATE POLICY applications_backup_read ON public.applications FOR SELECT TO dc_backup USING (true);
DROP POLICY IF EXISTS qualification_scores_backup_read ON public.qualification_scores;
CREATE POLICY qualification_scores_backup_read ON public.qualification_scores FOR SELECT TO dc_backup USING (true);

-- Read-only aggregate. The owner view can read source rows, analyst logins
-- have access only to the result, with no identifiers or personal data.
CREATE OR REPLACE VIEW public.v_application_status_summary WITH (security_barrier = true) AS
SELECT status.code AS status_code, count(*)::integer AS count
  FROM public.applications AS application
  JOIN public.application_statuses AS status ON status.id = application.status_id
 WHERE application.archived_at IS NULL
 GROUP BY status.code;
ALTER VIEW public.v_application_status_summary OWNER TO dc_migrator;
GRANT SELECT ON public.v_application_status_summary TO dc_analyst_ro;

-- DBA sees service state and narrow technical projections. Catalog statistics
-- are used without pg_read_all_stats, which would expose live SQL query text.
GRANT SELECT ON public.dba_backups, public.dba_maintenance_jobs, public.dba_metrics_history,
  public.emergency_access_requests TO dc_dba;
GRANT INSERT ON public.dba_backups, public.dba_maintenance_jobs, public.dba_metrics_history,
  public.emergency_access_requests, public.audit_log TO dc_dba;
GRANT UPDATE ON public.dba_maintenance_jobs, public.emergency_access_requests TO dc_dba;
GRANT USAGE ON SEQUENCE public.dba_backups_id_seq, public.dba_maintenance_jobs_id_seq,
  public.dba_metrics_history_id_seq, public.emergency_access_requests_id_seq,
  public.audit_log_id_seq TO dc_dba;

ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS audit_api_read ON public.audit_log;
CREATE POLICY audit_api_read ON public.audit_log FOR SELECT TO dc_app_rw USING (action NOT LIKE 'dba.%');
DROP POLICY IF EXISTS audit_api_append ON public.audit_log;
CREATE POLICY audit_api_append ON public.audit_log FOR INSERT TO dc_app_rw
  WITH CHECK (action NOT LIKE 'dba.%');
DROP POLICY IF EXISTS audit_infrastructure_append ON public.audit_log;
CREATE POLICY audit_infrastructure_append ON public.audit_log FOR INSERT TO dc_dba
  WITH CHECK (action LIKE 'dba.%');
DROP POLICY IF EXISTS audit_backup_read ON public.audit_log;
CREATE POLICY audit_backup_read ON public.audit_log FOR SELECT TO dc_backup USING (true);

CREATE OR REPLACE VIEW dba.v_active_dbas WITH (security_barrier = true) AS
SELECT DISTINCT account.id AS user_id
  FROM public.users AS account
  JOIN public.user_roles AS link ON link.user_id = account.id
  JOIN public.roles AS role ON role.id = link.role_id
 WHERE account.is_active AND account.archived_at IS NULL AND role.code = 'DBA'
   AND NOT EXISTS (
     SELECT FROM public.user_roles AS other
      WHERE other.user_id = account.id AND other.role_id <> role.id
   );
ALTER VIEW dba.v_active_dbas OWNER TO dc_migrator;

CREATE OR REPLACE VIEW dba.v_schema_migrations WITH (security_barrier = true) AS
SELECT migration_name, started_at, finished_at, rolled_back_at
  FROM public._prisma_migrations;
ALTER VIEW dba.v_schema_migrations OWNER TO dc_migrator;

CREATE OR REPLACE VIEW dba.v_partitions WITH (security_barrier = true) AS
SELECT parent.relname AS parent_table, child.relname AS partition_table,
       pg_catalog.pg_get_expr(child.relpartbound, child.oid) AS partition_bound
  FROM pg_catalog.pg_inherits AS link
  JOIN pg_catalog.pg_class AS parent ON parent.oid = link.inhparent
  JOIN pg_catalog.pg_class AS child ON child.oid = link.inhrelid
  JOIN pg_catalog.pg_namespace AS namespace ON namespace.oid = parent.relnamespace
 WHERE namespace.nspname IN ('public', 'dba') AND parent.relkind = 'p';
ALTER VIEW dba.v_partitions OWNER TO dc_migrator;

CREATE OR REPLACE VIEW dba.v_infrastructure_audit WITH (security_barrier = true) AS
SELECT id, actor_id, action, object_type, object_id, reason, created_at
  FROM public.audit_log
 WHERE action LIKE 'dba.%';
ALTER VIEW dba.v_infrastructure_audit OWNER TO dc_migrator;

GRANT SELECT ON dba.v_active_dbas, dba.v_schema_migrations, dba.v_partitions,
  dba.v_infrastructure_audit TO dc_dba;

-- MAINTAIN is a PostgreSQL 17+ privilege. Earlier versions keep the
-- monitoring paths but do not allow the restricted login to vacuum tables.
DO $maintenance$
BEGIN
  IF current_setting('server_version_num')::integer >= 170000 THEN
    EXECUTE 'GRANT MAINTAIN ON TABLE public.applications, public.stages, public.audit_log,
      public.users, public.stage_results, public.championship_standings TO dc_dba';
  END IF;
END
$maintenance$;

-- Full logical backup needs row and sequence reads. Dedicated credentials
-- are reserved for pg_dump --enable-row-security, never bound to DBA/staff.
GRANT SELECT ON
  public._prisma_migrations, public.users, public.roles, public.permissions, public.role_permissions,
  public.user_roles, public.user_settings, public.refresh_tokens, public.audit_log, public.emergency_access_requests,
  public.seasons, public.championships, public.stages, public.tracks, public.teams, public.coaches,
  public.team_members, public.drivers, public.cars, public.car_classes, public.application_statuses,
  public.applications, public.stage_results, public.judge_assignments, public.qualification_scores,
  public.championship_standings, public.import_jobs, public.import_rows, public.dba_metrics_history,
  public.dba_maintenance_jobs, public.dba_backups, public.ticket_reservations TO dc_backup;
GRANT SELECT ON SEQUENCE
  public.users_id_seq, public.roles_id_seq, public.permissions_id_seq,
  public.refresh_tokens_id_seq, public.audit_log_id_seq, public.emergency_access_requests_id_seq,
  public.seasons_id_seq, public.championships_id_seq, public.stages_id_seq, public.tracks_id_seq,
  public.teams_id_seq, public.coaches_id_seq, public.drivers_id_seq, public.cars_id_seq,
  public.car_classes_id_seq, public.application_statuses_id_seq, public.applications_id_seq,
  public.stage_results_id_seq, public.judge_assignments_id_seq, public.qualification_scores_id_seq,
  public.championship_standings_id_seq, public.import_jobs_id_seq, public.import_rows_id_seq,
  public.dba_metrics_history_id_seq, public.dba_maintenance_jobs_id_seq, public.dba_backups_id_seq,
  public.ticket_reservations_id_seq
  TO dc_backup;

COMMIT;
