-- Выполнить владельцем БД ПОСЛЕ миграций. Без создания LOGIN и паролей.
DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='dc_app_rw') THEN CREATE ROLE dc_app_rw NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='dc_reports') THEN CREATE ROLE dc_reports NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='dc_dba') THEN CREATE ROLE dc_dba NOLOGIN; END IF;
END $$;
GRANT CONNECT ON DATABASE driftcontrol TO dc_app_rw, dc_reports, dc_dba;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public, dba TO dc_app_rw;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO dc_app_rw;
REVOKE UPDATE, DELETE, TRUNCATE ON audit_log FROM dc_app_rw;
GRANT SELECT, INSERT, UPDATE ON qualification_scores, judge_assignments TO dc_app_rw;
GRANT SELECT, INSERT, UPDATE, DELETE ON import_jobs, import_rows TO dc_app_rw;
REVOKE ALL ON qualification_scores FROM dc_dba, dc_reports;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO dc_app_rw;
GRANT USAGE ON SCHEMA public TO dc_reports, dc_dba;
GRANT SELECT ON v_applications_registry TO dc_reports;
GRANT SELECT ON dba_backups, dba_maintenance_jobs, dba_metrics_history TO dc_dba;
GRANT pg_monitor TO dc_dba;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL PROCEDURES IN SCHEMA public FROM PUBLIC;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO dc_app_rw;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO dc_app_rw;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO dc_app_rw;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO dc_app_rw;
-- Отдельным LOGIN назначить соответствующие групповые роли.
-- Учётная запись мигратора/демо-владельца в production не используется для API.
