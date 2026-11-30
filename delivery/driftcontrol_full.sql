-- DriftControl: полный дамп учебной БД PostgreSQL 17
-- Содержит схему (таблицы, функции, RLS, роли приложения) и все данные стенда.
-- Восстановление:
--   docker exec -i driftcontrol-db psql -U driftcontrol -d driftcontrol < delivery/driftcontrol_full.sql
-- или: psql -h 127.0.0.1 -p 5434 -U driftcontrol -d driftcontrol -f delivery/driftcontrol_full.sql
--

--
-- PostgreSQL database dump
--

\restrict VFccvRUUaZTULCYAm2OOq4fFUulfPcMbCmR86HUZ9aEoqlKq1zjMJNbtuWyusK7

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP POLICY IF EXISTS user_roles_driver_registration ON public.user_roles;
DROP POLICY IF EXISTS user_roles_backup_read ON public.user_roles;
DROP POLICY IF EXISTS user_roles_api_read ON public.user_roles;
DROP POLICY IF EXISTS qualification_scores_role_scope ON public.qualification_scores;
DROP POLICY IF EXISTS qualification_scores_backup_read ON public.qualification_scores;
DROP POLICY IF EXISTS qualification_scores_backend ON public.qualification_scores;
DROP POLICY IF EXISTS audit_infrastructure_append ON public.audit_log;
DROP POLICY IF EXISTS audit_backup_read ON public.audit_log;
DROP POLICY IF EXISTS audit_api_read ON public.audit_log;
DROP POLICY IF EXISTS audit_api_append ON public.audit_log;
DROP POLICY IF EXISTS applications_role_scope ON public.applications;
DROP POLICY IF EXISTS applications_backup_read ON public.applications;
DROP POLICY IF EXISTS applications_backend ON public.applications;
ALTER TABLE IF EXISTS ONLY public.user_settings DROP CONSTRAINT IF EXISTS user_settings_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_role_id_fkey;
ALTER TABLE IF EXISTS ONLY public.ticket_reservations DROP CONSTRAINT IF EXISTS ticket_reservations_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.ticket_reservations DROP CONSTRAINT IF EXISTS ticket_reservations_stage_id_fkey;
ALTER TABLE IF EXISTS ONLY public.ticket_reservations DROP CONSTRAINT IF EXISTS ticket_reservations_issued_by_fkey;
ALTER TABLE IF EXISTS ONLY public.teams DROP CONSTRAINT IF EXISTS teams_coach_id_fkey;
ALTER TABLE IF EXISTS ONLY public.team_members DROP CONSTRAINT IF EXISTS team_members_team_id_fkey;
ALTER TABLE IF EXISTS ONLY public.team_members DROP CONSTRAINT IF EXISTS team_members_driver_id_fkey;
ALTER TABLE IF EXISTS ONLY public.stages DROP CONSTRAINT IF EXISTS stages_track_id_fkey;
ALTER TABLE IF EXISTS ONLY public.stages DROP CONSTRAINT IF EXISTS stages_championship_id_fkey;
ALTER TABLE IF EXISTS ONLY public.stage_results DROP CONSTRAINT IF EXISTS stage_results_stage_id_fkey;
ALTER TABLE IF EXISTS ONLY public.stage_results DROP CONSTRAINT IF EXISTS stage_results_application_id_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_role_id_fkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_permission_id_fkey;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.qualification_scores DROP CONSTRAINT IF EXISTS qualification_scores_stage_id_fkey;
ALTER TABLE IF EXISTS ONLY public.qualification_scores DROP CONSTRAINT IF EXISTS qualification_scores_judge_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.qualification_scores DROP CONSTRAINT IF EXISTS qualification_scores_application_id_fkey;
ALTER TABLE IF EXISTS ONLY public.judge_assignments DROP CONSTRAINT IF EXISTS judge_assignments_stage_id_fkey;
ALTER TABLE IF EXISTS ONLY public.judge_assignments DROP CONSTRAINT IF EXISTS judge_assignments_judge_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.import_rows DROP CONSTRAINT IF EXISTS import_rows_import_job_id_fkey;
ALTER TABLE IF EXISTS ONLY public.import_jobs DROP CONSTRAINT IF EXISTS import_jobs_owner_id_fkey;
ALTER TABLE IF EXISTS ONLY public.drivers DROP CONSTRAINT IF EXISTS drivers_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.championships DROP CONSTRAINT IF EXISTS championships_season_id_fkey;
ALTER TABLE IF EXISTS ONLY public.championship_standings DROP CONSTRAINT IF EXISTS championship_standings_driver_id_fkey;
ALTER TABLE IF EXISTS ONLY public.championship_standings DROP CONSTRAINT IF EXISTS championship_standings_championship_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cars DROP CONSTRAINT IF EXISTS cars_owner_driver_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cars DROP CONSTRAINT IF EXISTS cars_car_class_id_fkey;
ALTER TABLE IF EXISTS ONLY public.audit_log DROP CONSTRAINT IF EXISTS audit_log_actor_id_fkey;
ALTER TABLE IF EXISTS ONLY public.applications DROP CONSTRAINT IF EXISTS applications_status_id_fkey;
ALTER TABLE IF EXISTS ONLY public.applications DROP CONSTRAINT IF EXISTS applications_stage_id_fkey;
ALTER TABLE IF EXISTS ONLY public.applications DROP CONSTRAINT IF EXISTS applications_driver_id_fkey;
ALTER TABLE IF EXISTS ONLY public.applications DROP CONSTRAINT IF EXISTS applications_car_id_fkey;
DROP TRIGGER IF EXISTS stage_results_validate ON public.stage_results;
DROP TRIGGER IF EXISTS result_stage_consistency ON public.stage_results;
DROP TRIGGER IF EXISTS qualification_score_integrity ON public.qualification_scores;
DROP TRIGGER IF EXISTS audit_log_immutable ON public.audit_log;
DROP TRIGGER IF EXISTS application_before_insert ON public.applications;
DROP INDEX IF EXISTS public.users_login_key;
DROP INDEX IF EXISTS public.users_email_key;
DROP INDEX IF EXISTS public.ticket_reservations_user_id_idx;
DROP INDEX IF EXISTS public.ticket_reservations_stage_id_status_idx;
DROP INDEX IF EXISTS public.ticket_reservations_phone_idx;
DROP INDEX IF EXISTS public.teams_coach_id_key;
DROP INDEX IF EXISTS public.stages_championship_id_stage_no_key;
DROP INDEX IF EXISTS public.stage_results_stage_id_application_id_key;
DROP INDEX IF EXISTS public.roles_code_key;
DROP INDEX IF EXISTS public.refresh_tokens_user_id_idx;
DROP INDEX IF EXISTS public.qualification_scores_stage_application_idx;
DROP INDEX IF EXISTS public.permissions_code_key;
DROP INDEX IF EXISTS public.import_rows_job_error_idx;
DROP INDEX IF EXISTS public.drivers_user_id_key;
DROP INDEX IF EXISTS public.drivers_license_no_key;
DROP INDEX IF EXISTS public.dba_metrics_history_metric_recorded_at_idx;
DROP INDEX IF EXISTS public.coaches_email_key;
DROP INDEX IF EXISTS public.championship_standings_championship_id_driver_id_key;
DROP INDEX IF EXISTS public.cars_vin_key;
DROP INDEX IF EXISTS public.car_classes_code_key;
DROP INDEX IF EXISTS public.audit_log_object_type_object_id_created_at_idx;
DROP INDEX IF EXISTS public.applications_stage_id_status_id_idx;
DROP INDEX IF EXISTS public.applications_stage_id_driver_id_key;
DROP INDEX IF EXISTS public.applications_active_number;
DROP INDEX IF EXISTS public.application_statuses_code_key;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.user_settings DROP CONSTRAINT IF EXISTS user_settings_pkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_pkey;
ALTER TABLE IF EXISTS ONLY public.tracks DROP CONSTRAINT IF EXISTS tracks_pkey;
ALTER TABLE IF EXISTS ONLY public.ticket_reservations DROP CONSTRAINT IF EXISTS ticket_reservations_pkey;
ALTER TABLE IF EXISTS ONLY public.ticket_reservations DROP CONSTRAINT IF EXISTS ticket_reservations_code_key;
ALTER TABLE IF EXISTS ONLY public.teams DROP CONSTRAINT IF EXISTS teams_pkey;
ALTER TABLE IF EXISTS ONLY public.team_members DROP CONSTRAINT IF EXISTS team_members_pkey;
ALTER TABLE IF EXISTS ONLY public.stages DROP CONSTRAINT IF EXISTS stages_pkey;
ALTER TABLE IF EXISTS ONLY public.stage_results DROP CONSTRAINT IF EXISTS stage_results_pkey;
ALTER TABLE IF EXISTS ONLY public.seasons DROP CONSTRAINT IF EXISTS seasons_pkey;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_pkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.qualification_scores DROP CONSTRAINT IF EXISTS qualification_scores_pkey;
ALTER TABLE IF EXISTS ONLY public.qualification_scores DROP CONSTRAINT IF EXISTS qualification_scores_judge_uq;
ALTER TABLE IF EXISTS ONLY public.permissions DROP CONSTRAINT IF EXISTS permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.judge_assignments DROP CONSTRAINT IF EXISTS judge_assignments_stage_judge_uq;
ALTER TABLE IF EXISTS ONLY public.judge_assignments DROP CONSTRAINT IF EXISTS judge_assignments_pkey;
ALTER TABLE IF EXISTS ONLY public.import_rows DROP CONSTRAINT IF EXISTS import_rows_pkey;
ALTER TABLE IF EXISTS ONLY public.import_rows DROP CONSTRAINT IF EXISTS import_rows_job_row_uq;
ALTER TABLE IF EXISTS ONLY public.import_jobs DROP CONSTRAINT IF EXISTS import_jobs_pkey;
ALTER TABLE IF EXISTS ONLY public.emergency_access_requests DROP CONSTRAINT IF EXISTS emergency_access_requests_pkey;
ALTER TABLE IF EXISTS ONLY public.drivers DROP CONSTRAINT IF EXISTS drivers_pkey;
ALTER TABLE IF EXISTS ONLY public.dba_metrics_history DROP CONSTRAINT IF EXISTS dba_metrics_history_pkey;
ALTER TABLE IF EXISTS ONLY public.dba_maintenance_jobs DROP CONSTRAINT IF EXISTS dba_maintenance_jobs_pkey;
ALTER TABLE IF EXISTS ONLY public.dba_backups DROP CONSTRAINT IF EXISTS dba_backups_pkey;
ALTER TABLE IF EXISTS ONLY public.coaches DROP CONSTRAINT IF EXISTS coaches_pkey;
ALTER TABLE IF EXISTS ONLY public.championships DROP CONSTRAINT IF EXISTS championships_pkey;
ALTER TABLE IF EXISTS ONLY public.championship_standings DROP CONSTRAINT IF EXISTS championship_standings_pkey;
ALTER TABLE IF EXISTS ONLY public.cars DROP CONSTRAINT IF EXISTS cars_pkey;
ALTER TABLE IF EXISTS ONLY public.car_classes DROP CONSTRAINT IF EXISTS car_classes_pkey;
ALTER TABLE IF EXISTS ONLY public.audit_log DROP CONSTRAINT IF EXISTS audit_log_pkey;
ALTER TABLE IF EXISTS ONLY public.applications DROP CONSTRAINT IF EXISTS applications_pkey;
ALTER TABLE IF EXISTS ONLY public.application_statuses DROP CONSTRAINT IF EXISTS application_statuses_pkey;
ALTER TABLE IF EXISTS ONLY public._prisma_migrations DROP CONSTRAINT IF EXISTS _prisma_migrations_pkey;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.tracks ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.ticket_reservations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.teams ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.stages ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.stage_results ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.seasons ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.roles ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.refresh_tokens ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.qualification_scores ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.permissions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.judge_assignments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.import_rows ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.import_jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.emergency_access_requests ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.drivers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.dba_metrics_history ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.dba_maintenance_jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.dba_backups ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.coaches ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.championships ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.championship_standings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.cars ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.car_classes ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.audit_log ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.applications ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.application_statuses ALTER COLUMN id DROP DEFAULT;
DROP VIEW IF EXISTS public.v_users_directory_masked;
DROP VIEW IF EXISTS public.v_stages_active;
DROP VIEW IF EXISTS public.v_championship_leaderboard;
DROP VIEW IF EXISTS public.v_applications_registry;
DROP VIEW IF EXISTS public.v_application_status_summary;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.user_settings;
DROP SEQUENCE IF EXISTS public.tracks_id_seq;
DROP TABLE IF EXISTS public.tracks;
DROP SEQUENCE IF EXISTS public.ticket_reservations_id_seq;
DROP TABLE IF EXISTS public.ticket_reservations;
DROP SEQUENCE IF EXISTS public.teams_id_seq;
DROP TABLE IF EXISTS public.teams;
DROP TABLE IF EXISTS public.team_members;
DROP SEQUENCE IF EXISTS public.stages_id_seq;
DROP TABLE IF EXISTS public.stages;
DROP SEQUENCE IF EXISTS public.stage_results_id_seq;
DROP TABLE IF EXISTS public.stage_results;
DROP SEQUENCE IF EXISTS public.seasons_id_seq;
DROP TABLE IF EXISTS public.seasons;
DROP SEQUENCE IF EXISTS public.roles_id_seq;
DROP TABLE IF EXISTS public.role_permissions;
DROP SEQUENCE IF EXISTS public.refresh_tokens_id_seq;
DROP TABLE IF EXISTS public.refresh_tokens;
DROP SEQUENCE IF EXISTS public.qualification_scores_id_seq;
DROP TABLE IF EXISTS public.qualification_scores;
DROP SEQUENCE IF EXISTS public.permissions_id_seq;
DROP TABLE IF EXISTS public.permissions;
DROP SEQUENCE IF EXISTS public.judge_assignments_id_seq;
DROP TABLE IF EXISTS public.judge_assignments;
DROP SEQUENCE IF EXISTS public.import_rows_id_seq;
DROP TABLE IF EXISTS public.import_rows;
DROP SEQUENCE IF EXISTS public.import_jobs_id_seq;
DROP TABLE IF EXISTS public.import_jobs;
DROP SEQUENCE IF EXISTS public.emergency_access_requests_id_seq;
DROP TABLE IF EXISTS public.emergency_access_requests;
DROP SEQUENCE IF EXISTS public.drivers_id_seq;
DROP TABLE IF EXISTS public.drivers;
DROP SEQUENCE IF EXISTS public.dba_metrics_history_id_seq;
DROP TABLE IF EXISTS public.dba_metrics_history;
DROP SEQUENCE IF EXISTS public.dba_maintenance_jobs_id_seq;
DROP TABLE IF EXISTS public.dba_maintenance_jobs;
DROP SEQUENCE IF EXISTS public.dba_backups_id_seq;
DROP TABLE IF EXISTS public.dba_backups;
DROP SEQUENCE IF EXISTS public.coaches_id_seq;
DROP TABLE IF EXISTS public.coaches;
DROP SEQUENCE IF EXISTS public.championships_id_seq;
DROP TABLE IF EXISTS public.championships;
DROP SEQUENCE IF EXISTS public.championship_standings_id_seq;
DROP TABLE IF EXISTS public.championship_standings;
DROP SEQUENCE IF EXISTS public.cars_id_seq;
DROP TABLE IF EXISTS public.cars;
DROP SEQUENCE IF EXISTS public.car_classes_id_seq;
DROP TABLE IF EXISTS public.car_classes;
DROP SEQUENCE IF EXISTS public.audit_log_id_seq;
DROP SEQUENCE IF EXISTS public.applications_id_seq;
DROP TABLE IF EXISTS public.applications;
DROP SEQUENCE IF EXISTS public.application_statuses_id_seq;
DROP TABLE IF EXISTS public.application_statuses;
DROP VIEW IF EXISTS dba.v_schema_migrations;
DROP TABLE IF EXISTS public._prisma_migrations;
DROP VIEW IF EXISTS dba.v_partitions;
DROP VIEW IF EXISTS dba.v_infrastructure_audit;
DROP TABLE IF EXISTS public.audit_log;
DROP VIEW IF EXISTS dba.v_active_dbas;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_roles;
DROP TABLE IF EXISTS public.roles;
DROP FUNCTION IF EXISTS public.trg_stage_results_validate();
DROP FUNCTION IF EXISTS public.trg_result_stage_consistency();
DROP FUNCTION IF EXISTS public.trg_audit_log_immutable();
DROP FUNCTION IF EXISTS public.trg_application_before_insert();
DROP FUNCTION IF EXISTS public.sp_submit_application(p_stage_id bigint, p_driver_id bigint, p_car_id bigint, p_car_number integer, p_status_id bigint);
DROP FUNCTION IF EXISTS public.sp_refresh_championship_standings(p_championship_id bigint);
DROP FUNCTION IF EXISTS public.sp_change_application_status(p_application_id bigint, p_new_status_id bigint, p_actor_id bigint, p_reason text);
DROP PROCEDURE IF EXISTS public.pr_submit_application(IN p_stage bigint, IN p_driver bigint, IN p_car bigint, IN p_number integer, IN p_status bigint, INOUT p_id bigint);
DROP PROCEDURE IF EXISTS public.pr_refresh_standings(IN p_championship bigint);
DROP PROCEDURE IF EXISTS public.pr_change_application_status(IN p_id bigint, IN p_status bigint, IN p_actor bigint, IN p_reason text);
DROP FUNCTION IF EXISTS public.fn_stage_registration_is_open(p_stage_id bigint);
DROP FUNCTION IF EXISTS public.fn_count_active_applications(p_stage_id bigint);
DROP FUNCTION IF EXISTS public.check_qualification_score();
DROP FUNCTION IF EXISTS dba.mask_phone(phone text);
DROP FUNCTION IF EXISTS dba.mask_email(email text);
-- *not* dropping schema, since initdb creates it
DROP SCHEMA IF EXISTS dba;
--
-- Name: dba; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA dba;


--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: mask_email(text); Type: FUNCTION; Schema: dba; Owner: -
--

CREATE FUNCTION dba.mask_email(email text) RETURNS text
    LANGUAGE sql IMMUTABLE
    AS $$
  SELECT CASE WHEN email IS NULL THEN NULL
    ELSE left(split_part(email, '@', 1), 1) || '***@' || split_part(email, '@', 2)
  END;
$$;


--
-- Name: mask_phone(text); Type: FUNCTION; Schema: dba; Owner: -
--

CREATE FUNCTION dba.mask_phone(phone text) RETURNS text
    LANGUAGE sql IMMUTABLE
    AS $$
  SELECT CASE WHEN phone IS NULL THEN NULL
    ELSE regexp_replace(phone, '(\+7)(\d{3})(\d{3})(\d{2})(\d{2})', '\1***\5\4', 'g')
  END;
$$;


--
-- Name: check_qualification_score(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_qualification_score() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM applications a
      JOIN application_statuses s ON s.id = a.status_id
    WHERE a.id = NEW.application_id AND a.stage_id = NEW.stage_id
      AND a.archived_at IS NULL AND s.code = 'APPROVED'
      AND (
        EXISTS (SELECT 1 FROM judge_assignments ja WHERE ja.stage_id = NEW.stage_id AND ja.judge_user_id = NEW.judge_user_id)
        OR (
          NEW.reason IS NOT NULL AND btrim(NEW.reason) <> ''
          AND EXISTS (SELECT 1 FROM stages st WHERE st.id = NEW.stage_id AND st.status IN ('COMPLETED', 'PUBLISHED'))
          AND EXISTS (
            SELECT 1 FROM user_roles ur JOIN roles r ON r.id = ur.role_id
            WHERE ur.user_id = NEW.judge_user_id AND r.code = 'CHIEF_ORGANIZER'
          )
        )
      )
  ) THEN
    RAISE EXCEPTION 'SCORE_REQUIRES_ASSIGNED_JUDGE_OR_CHIEF_REVISION';
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$;


--
-- Name: fn_count_active_applications(bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_count_active_applications(p_stage_id bigint) RETURNS integer
    LANGUAGE sql STABLE
    AS $$
  SELECT COUNT(*)::INT
  FROM applications
  WHERE stage_id = p_stage_id AND archived_at IS NULL;
$$;


--
-- Name: fn_stage_registration_is_open(bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_stage_registration_is_open(p_stage_id bigint) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  SELECT EXISTS (
    SELECT 1
    FROM stages s
    WHERE s.id = p_stage_id
      AND s.archived_at IS NULL
      AND s.status IN ('REGISTRATION_OPEN', 'DRAFT')
      AND (NOW() AT TIME ZONE 'UTC') >= s.registration_opens_at
      AND (NOW() AT TIME ZONE 'UTC') <= s.registration_closes_at
  );
$$;


--
-- Name: pr_change_application_status(bigint, bigint, bigint, text); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.pr_change_application_status(IN p_id bigint, IN p_status bigint, IN p_actor bigint, IN p_reason text DEFAULT NULL::text)
    LANGUAGE plpgsql
    AS $$ BEGIN PERFORM sp_change_application_status(p_id,p_status,p_actor,p_reason); END $$;


--
-- Name: pr_refresh_standings(bigint); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.pr_refresh_standings(IN p_championship bigint)
    LANGUAGE plpgsql
    AS $$ BEGIN
  PERFORM id FROM championships WHERE id = p_championship FOR UPDATE;
  DELETE FROM championship_standings WHERE championship_id = p_championship;
  PERFORM sp_refresh_championship_standings(p_championship);
END $$;


--
-- Name: pr_submit_application(bigint, bigint, bigint, integer, bigint, bigint); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.pr_submit_application(IN p_stage bigint, IN p_driver bigint, IN p_car bigint, IN p_number integer, IN p_status bigint, INOUT p_id bigint DEFAULT NULL::bigint)
    LANGUAGE plpgsql
    AS $$ BEGIN p_id := sp_submit_application(p_stage,p_driver,p_car,p_number,p_status); END $$;


--
-- Name: sp_change_application_status(bigint, bigint, bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sp_change_application_status(p_application_id bigint, p_new_status_id bigint, p_actor_id bigint, p_reason text DEFAULT NULL::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE v_before jsonb; v_after jsonb; v_old text; v_new text;
BEGIN
  SELECT to_jsonb(a), s.code INTO v_before, v_old FROM applications a JOIN application_statuses s ON s.id = a.status_id
    WHERE a.id = p_application_id AND a.archived_at IS NULL FOR UPDATE OF a;
  IF v_before IS NULL THEN RAISE EXCEPTION 'APPLICATION_NOT_FOUND'; END IF;
  SELECT code INTO v_new FROM application_statuses WHERE id = p_new_status_id AND is_active;
  IF v_old NOT IN ('SUBMITTED','IN_REVIEW','NEEDS_CORRECTION') OR v_new NOT IN ('IN_REVIEW','APPROVED','REJECTED','NEEDS_CORRECTION') THEN
    RAISE EXCEPTION 'APPLICATION_NOT_EDITABLE';
  END IF;
  IF v_new IN ('REJECTED','NEEDS_CORRECTION') AND coalesce(trim(p_reason),'') = '' THEN RAISE EXCEPTION 'INVALID_REASON'; END IF;
  UPDATE applications SET status_id = p_new_status_id, decided_at = now(), decided_by = p_actor_id, updated_at = now() WHERE id = p_application_id;
  SELECT to_jsonb(a) INTO v_after FROM applications a WHERE id = p_application_id;
  INSERT INTO audit_log(actor_id, action, object_type, object_id, before, after, reason, created_at)
  VALUES(p_actor_id,'application.status_change','application',p_application_id,v_before,v_after,p_reason,now());
END $$;


--
-- Name: sp_refresh_championship_standings(bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sp_refresh_championship_standings(p_championship_id bigint) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO championship_standings (championship_id, driver_id, total_points, stages_counted, position, updated_at)
  SELECT
    p_championship_id,
    d.id,
    COALESCE(SUM(sr.points_awarded), 0),
    COUNT(sr.id)::INT,
    NULL::INT,
    NOW()
  FROM drivers d
  JOIN applications a ON a.driver_id = d.id AND a.archived_at IS NULL
  JOIN stages s ON s.id = a.stage_id AND s.championship_id = p_championship_id AND s.archived_at IS NULL
  LEFT JOIN stage_results sr ON sr.application_id = a.id AND sr.is_final = true
  GROUP BY d.id
  ON CONFLICT (championship_id, driver_id) DO UPDATE
  SET total_points = EXCLUDED.total_points,
      stages_counted = EXCLUDED.stages_counted,
      updated_at = NOW();

  WITH ranked AS (
    SELECT id,
           ROW_NUMBER() OVER (ORDER BY total_points DESC, driver_id) AS pos
    FROM championship_standings
    WHERE championship_id = p_championship_id
  )
  UPDATE championship_standings cs
  SET position = r.pos
  FROM ranked r
  WHERE cs.id = r.id;
END;
$$;


--
-- Name: sp_submit_application(bigint, bigint, bigint, integer, bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sp_submit_application(p_stage_id bigint, p_driver_id bigint, p_car_id bigint, p_car_number integer, p_status_id bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_id BIGINT;
  v_limit INT;
  v_count INT;
BEGIN
  IF NOT fn_stage_registration_is_open(p_stage_id) THEN
    RAISE EXCEPTION 'REGISTRATION_CLOSED' USING ERRCODE = 'P0001';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM cars
    WHERE id = p_car_id AND owner_driver_id = p_driver_id AND archived_at IS NULL
  ) THEN
    RAISE EXCEPTION 'CAR_NOT_OWNED_BY_DRIVER' USING ERRCODE = 'P0002';
  END IF;

  SELECT participants_limit INTO v_limit
  FROM stages WHERE id = p_stage_id AND archived_at IS NULL;

  IF v_limit IS NULL THEN
    RAISE EXCEPTION 'STAGE_NOT_FOUND' USING ERRCODE = 'P0003';
  END IF;

  v_count := fn_count_active_applications(p_stage_id);
  IF v_count >= v_limit THEN
    RAISE EXCEPTION 'STAGE_FULL' USING ERRCODE = 'P0004';
  END IF;

  INSERT INTO applications (
    stage_id, driver_id, car_id, car_number, status_id,
    submitted_at, created_at, updated_at
  ) VALUES (
    p_stage_id, p_driver_id, p_car_id, p_car_number, p_status_id,
    NOW(), NOW(), NOW()
  )
  RETURNING id INTO v_id;

  RETURN v_id;
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'DUPLICATE_APPLICATION' USING ERRCODE = '23505';
END;
$$;


--
-- Name: trg_application_before_insert(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_application_before_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE v_limit int;
BEGIN
  -- Единая блокировка этапа сериализует конкурирующие заявки.
  SELECT participants_limit INTO v_limit FROM stages WHERE id = NEW.stage_id FOR UPDATE;
  IF NEW.archived_at IS NOT NULL THEN RETURN NEW; END IF;
  IF NOT fn_stage_registration_is_open(NEW.stage_id) THEN
    RAISE EXCEPTION 'REGISTRATION_CLOSED';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM cars WHERE id = NEW.car_id AND owner_driver_id = NEW.driver_id AND archived_at IS NULL) THEN
    RAISE EXCEPTION 'CAR_NOT_OWNED_BY_DRIVER';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM drivers WHERE id = NEW.driver_id AND archived_at IS NULL AND is_profile_complete) THEN
    RAISE EXCEPTION 'INVALID_DRIVER_PROFILE';
  END IF;
  IF (SELECT count(*) FROM applications WHERE stage_id = NEW.stage_id AND archived_at IS NULL AND id <> NEW.id) >= v_limit THEN
    RAISE EXCEPTION 'STAGE_FULL';
  END IF;
  RETURN NEW;
END $$;


--
-- Name: trg_audit_log_immutable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_audit_log_immutable() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  RAISE EXCEPTION 'AUDIT_LOG_IS_APPEND_ONLY' USING ERRCODE = 'P9001';
END;
$$;


--
-- Name: trg_result_stage_consistency(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_result_stage_consistency() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM applications WHERE id = NEW.application_id AND stage_id = NEW.stage_id) THEN
    RAISE EXCEPTION 'INVALID_RESULT_STAGE';
  END IF;
  IF NEW.final_place IS NOT NULL AND NEW.final_place < 1 THEN RAISE EXCEPTION 'INVALID_PLACE'; END IF;
  RETURN NEW;
END $$;


--
-- Name: trg_stage_results_validate(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_stage_results_validate() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.qualification_total IS NOT NULL AND (NEW.qualification_total < 0 OR NEW.qualification_total > 100) THEN
    RAISE EXCEPTION 'INVALID_QUALIFICATION_SCORE' USING ERRCODE = 'P0006';
  END IF;
  IF NEW.points_awarded IS NOT NULL AND NEW.points_awarded < 0 THEN
    RAISE EXCEPTION 'INVALID_POINTS' USING ERRCODE = 'P0007';
  END IF;
  RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    is_system boolean DEFAULT false NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL
);


--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_roles (
    user_id bigint NOT NULL,
    role_id bigint NOT NULL,
    granted_by bigint,
    granted_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    login text NOT NULL,
    email text NOT NULL,
    password_hash text NOT NULL,
    full_name text NOT NULL,
    phone text,
    is_active boolean DEFAULT true NOT NULL,
    last_login_at timestamp(3) without time zone,
    failed_attempts integer DEFAULT 0 NOT NULL,
    locked_until timestamp(3) without time zone,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    created_by bigint,
    updated_by bigint,
    archived_at timestamp(3) without time zone,
    archived_by bigint,
    archive_reason text
);


--
-- Name: v_active_dbas; Type: VIEW; Schema: dba; Owner: -
--

CREATE VIEW dba.v_active_dbas WITH (security_barrier='true') AS
 SELECT DISTINCT account.id AS user_id
   FROM ((public.users account
     JOIN public.user_roles link ON ((link.user_id = account.id)))
     JOIN public.roles role ON ((role.id = link.role_id)))
  WHERE (account.is_active AND (account.archived_at IS NULL) AND (role.code = 'DBA'::text) AND (NOT (EXISTS ( SELECT
           FROM public.user_roles other
          WHERE ((other.user_id = account.id) AND (other.role_id <> role.id))))));


--
-- Name: audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_log (
    id bigint NOT NULL,
    actor_id bigint,
    action text NOT NULL,
    object_type text NOT NULL,
    object_id bigint,
    before jsonb,
    after jsonb,
    reason text,
    ip text,
    user_agent text,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: v_infrastructure_audit; Type: VIEW; Schema: dba; Owner: -
--

CREATE VIEW dba.v_infrastructure_audit WITH (security_barrier='true') AS
 SELECT id,
    actor_id,
    action,
    object_type,
    object_id,
    reason,
    created_at
   FROM public.audit_log
  WHERE (action ~~ 'dba.%'::text);


--
-- Name: v_partitions; Type: VIEW; Schema: dba; Owner: -
--

CREATE VIEW dba.v_partitions WITH (security_barrier='true') AS
 SELECT parent.relname AS parent_table,
    child.relname AS partition_table,
    pg_get_expr(child.relpartbound, child.oid) AS partition_bound
   FROM (((pg_inherits link
     JOIN pg_class parent ON ((parent.oid = link.inhparent)))
     JOIN pg_class child ON ((child.oid = link.inhrelid)))
     JOIN pg_namespace namespace ON ((namespace.oid = parent.relnamespace)))
  WHERE ((namespace.nspname = ANY (ARRAY['public'::name, 'dba'::name])) AND (parent.relkind = 'p'::"char"));


--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: v_schema_migrations; Type: VIEW; Schema: dba; Owner: -
--

CREATE VIEW dba.v_schema_migrations WITH (security_barrier='true') AS
 SELECT migration_name,
    started_at,
    finished_at,
    rolled_back_at
   FROM public._prisma_migrations;


--
-- Name: application_statuses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.application_statuses (
    id bigint NOT NULL,
    code text NOT NULL,
    name_ru text NOT NULL,
    name_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: application_statuses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.application_statuses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: application_statuses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.application_statuses_id_seq OWNED BY public.application_statuses.id;


--
-- Name: applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications (
    id bigint NOT NULL,
    stage_id bigint NOT NULL,
    driver_id bigint NOT NULL,
    car_id bigint NOT NULL,
    car_number integer NOT NULL,
    status_id bigint NOT NULL,
    submitted_at timestamp(3) without time zone,
    decided_at timestamp(3) without time zone,
    decided_by bigint,
    rejection_reason_id bigint,
    comment text,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone,
    CONSTRAINT applications_number_positive CHECK (((car_number >= 1) AND (car_number <= 9999)))
);


--
-- Name: applications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.applications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: applications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.applications_id_seq OWNED BY public.applications.id;


--
-- Name: audit_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_log_id_seq OWNED BY public.audit_log.id;


--
-- Name: car_classes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.car_classes (
    id bigint NOT NULL,
    code text NOT NULL,
    name_ru text NOT NULL,
    name_en text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: car_classes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.car_classes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: car_classes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.car_classes_id_seq OWNED BY public.car_classes.id;


--
-- Name: cars; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cars (
    id bigint NOT NULL,
    owner_driver_id bigint NOT NULL,
    make text NOT NULL,
    model text NOT NULL,
    year integer NOT NULL,
    vin text,
    car_class_id bigint NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone
);


--
-- Name: cars_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cars_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cars_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cars_id_seq OWNED BY public.cars.id;


--
-- Name: championship_standings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.championship_standings (
    id bigint NOT NULL,
    championship_id bigint NOT NULL,
    driver_id bigint NOT NULL,
    total_points numeric(8,2) DEFAULT 0 NOT NULL,
    stages_counted integer DEFAULT 0 NOT NULL,
    "position" integer,
    updated_at timestamp(3) without time zone NOT NULL
);


--
-- Name: championship_standings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.championship_standings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: championship_standings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.championship_standings_id_seq OWNED BY public.championship_standings.id;


--
-- Name: championships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.championships (
    id bigint NOT NULL,
    season_id bigint NOT NULL,
    name text NOT NULL,
    description text,
    points_table jsonb DEFAULT '{"1": 100, "2": 88, "3": 77}'::jsonb NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone
);


--
-- Name: championships_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.championships_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: championships_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.championships_id_seq OWNED BY public.championships.id;


--
-- Name: coaches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coaches (
    id bigint NOT NULL,
    full_name text NOT NULL,
    phone text,
    email text,
    experience_years integer,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL
);


--
-- Name: coaches_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.coaches_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: coaches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.coaches_id_seq OWNED BY public.coaches.id;


--
-- Name: dba_backups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dba_backups (
    id bigint NOT NULL,
    backup_type text NOT NULL,
    file_path text NOT NULL,
    size_bytes bigint NOT NULL,
    checksum text,
    status text DEFAULT 'COMPLETED'::text NOT NULL,
    verified_at timestamp(3) without time zone,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: dba_backups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dba_backups_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dba_backups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dba_backups_id_seq OWNED BY public.dba_backups.id;


--
-- Name: dba_maintenance_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dba_maintenance_jobs (
    id bigint NOT NULL,
    job_name text NOT NULL,
    status text NOT NULL,
    message text,
    started_at timestamp(3) without time zone NOT NULL,
    finished_at timestamp(3) without time zone
);


--
-- Name: dba_maintenance_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dba_maintenance_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dba_maintenance_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dba_maintenance_jobs_id_seq OWNED BY public.dba_maintenance_jobs.id;


--
-- Name: dba_metrics_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dba_metrics_history (
    id bigint NOT NULL,
    metric text NOT NULL,
    value numeric(12,4) NOT NULL,
    unit text,
    recorded_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: dba_metrics_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dba_metrics_history_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dba_metrics_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dba_metrics_history_id_seq OWNED BY public.dba_metrics_history.id;


--
-- Name: drivers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.drivers (
    id bigint NOT NULL,
    user_id bigint,
    first_name text NOT NULL,
    last_name text NOT NULL,
    birth_date date,
    license_no text,
    city text,
    experience_years integer,
    is_profile_complete boolean DEFAULT false NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone
);


--
-- Name: drivers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.drivers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: drivers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.drivers_id_seq OWNED BY public.drivers.id;


--
-- Name: emergency_access_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.emergency_access_requests (
    id bigint NOT NULL,
    initiator_id bigint NOT NULL,
    approver_id bigint,
    reason text NOT NULL,
    status text DEFAULT 'PENDING'::text NOT NULL,
    expires_at timestamp(3) without time zone,
    activated_at timestamp(3) without time zone,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: emergency_access_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.emergency_access_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: emergency_access_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.emergency_access_requests_id_seq OWNED BY public.emergency_access_requests.id;


--
-- Name: import_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.import_jobs (
    id bigint NOT NULL,
    owner_id bigint NOT NULL,
    status text DEFAULT 'PREVIEW'::text NOT NULL,
    total_rows integer NOT NULL,
    processed_rows integer DEFAULT 0 NOT NULL,
    error_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    started_at timestamp with time zone,
    finished_at timestamp with time zone,
    CONSTRAINT import_jobs_error_count_check CHECK ((error_count >= 0)),
    CONSTRAINT import_jobs_processed_rows_check CHECK ((processed_rows >= 0)),
    CONSTRAINT import_jobs_total_rows_check CHECK (((total_rows >= 0) AND (total_rows <= 20000)))
);


--
-- Name: import_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.import_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: import_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.import_jobs_id_seq OWNED BY public.import_jobs.id;


--
-- Name: import_rows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.import_rows (
    id bigint NOT NULL,
    import_job_id bigint NOT NULL,
    row_number integer NOT NULL,
    stage_id bigint,
    driver_id bigint,
    car_id bigint,
    car_number integer,
    error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT import_rows_row_number_check CHECK ((row_number >= 2))
);


--
-- Name: import_rows_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.import_rows_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: import_rows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.import_rows_id_seq OWNED BY public.import_rows.id;


--
-- Name: judge_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.judge_assignments (
    id bigint NOT NULL,
    stage_id bigint NOT NULL,
    judge_user_id bigint NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: judge_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.judge_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: judge_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.judge_assignments_id_seq OWNED BY public.judge_assignments.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permissions (
    id bigint NOT NULL,
    code text NOT NULL,
    object text NOT NULL,
    action text NOT NULL
);


--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: qualification_scores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.qualification_scores (
    id bigint NOT NULL,
    stage_id bigint NOT NULL,
    application_id bigint NOT NULL,
    judge_user_id bigint NOT NULL,
    score numeric(5,2) NOT NULL,
    reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT qualification_scores_score_check CHECK (((score >= (0)::numeric) AND (score <= (100)::numeric)))
);


--
-- Name: qualification_scores_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.qualification_scores_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: qualification_scores_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.qualification_scores_id_seq OWNED BY public.qualification_scores.id;


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp(3) without time zone NOT NULL,
    revoked_at timestamp(3) without time zone,
    ip text,
    user_agent text,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.refresh_tokens_id_seq OWNED BY public.refresh_tokens.id;


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id bigint NOT NULL,
    permission_id bigint NOT NULL
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: seasons; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.seasons (
    id bigint NOT NULL,
    year integer NOT NULL,
    name text NOT NULL,
    starts_on date NOT NULL,
    ends_on date NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL
);


--
-- Name: seasons_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seasons_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seasons_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.seasons_id_seq OWNED BY public.seasons.id;


--
-- Name: stage_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stage_results (
    id bigint NOT NULL,
    stage_id bigint NOT NULL,
    application_id bigint NOT NULL,
    qualification_total numeric(6,2),
    qualification_rank integer,
    final_place integer,
    points_awarded numeric(6,2),
    calculated_at timestamp(3) without time zone,
    is_final boolean DEFAULT false NOT NULL
);


--
-- Name: stage_results_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stage_results_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stage_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stage_results_id_seq OWNED BY public.stage_results.id;


--
-- Name: stages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stages (
    id bigint NOT NULL,
    championship_id bigint NOT NULL,
    track_id bigint NOT NULL,
    stage_no integer NOT NULL,
    name text NOT NULL,
    event_date date NOT NULL,
    registration_opens_at timestamp(3) without time zone NOT NULL,
    registration_closes_at timestamp(3) without time zone NOT NULL,
    participants_limit integer NOT NULL,
    status text DEFAULT 'DRAFT'::text NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone,
    schedule_published_at timestamp(3) without time zone,
    CONSTRAINT stages_capacity_positive CHECK ((participants_limit > 0)),
    CONSTRAINT stages_registration_dates CHECK ((registration_opens_at < registration_closes_at))
);


--
-- Name: stages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stages_id_seq OWNED BY public.stages.id;


--
-- Name: team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team_members (
    team_id bigint NOT NULL,
    driver_id bigint NOT NULL,
    role text DEFAULT 'MEMBER'::text NOT NULL,
    joined_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    left_at timestamp(3) without time zone
);


--
-- Name: teams; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.teams (
    id bigint NOT NULL,
    name text NOT NULL,
    city text,
    founded_year integer,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone,
    coach_id bigint NOT NULL
);


--
-- Name: teams_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.teams_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: teams_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.teams_id_seq OWNED BY public.teams.id;


--
-- Name: ticket_reservations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ticket_reservations (
    id bigint NOT NULL,
    code character varying(12) NOT NULL,
    stage_id bigint NOT NULL,
    full_name character varying(120) NOT NULL,
    phone character varying(16) NOT NULL,
    quantity smallint NOT NULL,
    ticket_type character varying(16) DEFAULT 'STANDARD'::character varying NOT NULL,
    status character varying(16) DEFAULT 'RESERVED'::character varying NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    issued_at timestamp(3) without time zone,
    issued_by bigint,
    user_id bigint NOT NULL,
    CONSTRAINT ticket_reservations_full_name_check CHECK ((char_length(TRIM(BOTH FROM full_name)) >= 2)),
    CONSTRAINT ticket_reservations_phone_check CHECK (((phone)::text ~ '^\+7[0-9]{10}$'::text)),
    CONSTRAINT ticket_reservations_quantity_check CHECK (((quantity >= 1) AND (quantity <= 300))),
    CONSTRAINT ticket_reservations_status_check CHECK (((status)::text = ANY ((ARRAY['RESERVED'::character varying, 'ISSUED'::character varying, 'CANCELLED'::character varying, 'RETURNED'::character varying])::text[]))),
    CONSTRAINT ticket_reservations_ticket_type_check CHECK (((ticket_type)::text = ANY ((ARRAY['STANDARD'::character varying, 'PADDOCK'::character varying])::text[])))
);


--
-- Name: ticket_reservations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ticket_reservations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ticket_reservations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ticket_reservations_id_seq OWNED BY public.ticket_reservations.id;


--
-- Name: tracks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tracks (
    id bigint NOT NULL,
    name text NOT NULL,
    city text NOT NULL,
    address text,
    length_m integer,
    surface text,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    archived_at timestamp(3) without time zone
);


--
-- Name: tracks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tracks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tracks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tracks_id_seq OWNED BY public.tracks.id;


--
-- Name: user_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_settings (
    user_id bigint NOT NULL,
    theme text DEFAULT 'dark'::text NOT NULL,
    locale text DEFAULT 'ru'::text NOT NULL,
    date_format text DEFAULT 'DD.MM.YYYY'::text NOT NULL,
    page_size integer DEFAULT 25 NOT NULL,
    default_filters jsonb DEFAULT '{}'::jsonb NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: v_application_status_summary; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_application_status_summary WITH (security_barrier='true') AS
 SELECT status.code AS status_code,
    (count(*))::integer AS count
   FROM (public.applications application
     JOIN public.application_statuses status ON ((status.id = application.status_id)))
  WHERE (application.archived_at IS NULL)
  GROUP BY status.code;


--
-- Name: v_applications_registry; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_applications_registry AS
 SELECT a.id,
    a.stage_id,
    st.name AS stage_name,
    st.event_date,
    a.driver_id,
    ((d.first_name || ' '::text) || d.last_name) AS driver_name,
    a.car_id,
    ((car.make || ' '::text) || car.model) AS car_name,
    a.car_number,
    ast.code AS status_code,
    ast.name_ru AS status_name,
    a.submitted_at,
    a.created_at
   FROM ((((public.applications a
     JOIN public.stages st ON ((st.id = a.stage_id)))
     JOIN public.drivers d ON ((d.id = a.driver_id)))
     JOIN public.cars car ON ((car.id = a.car_id)))
     JOIN public.application_statuses ast ON ((ast.id = a.status_id)))
  WHERE (a.archived_at IS NULL);


--
-- Name: v_championship_leaderboard; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_championship_leaderboard AS
 SELECT cs.championship_id,
    ch.name AS championship_name,
    cs.driver_id,
    ((d.first_name || ' '::text) || d.last_name) AS driver_name,
    cs.total_points,
    cs.stages_counted,
    cs."position",
    cs.updated_at
   FROM ((public.championship_standings cs
     JOIN public.championships ch ON ((ch.id = cs.championship_id)))
     JOIN public.drivers d ON ((d.id = cs.driver_id)))
  WHERE (ch.archived_at IS NULL)
  ORDER BY cs.championship_id, cs."position", cs.total_points DESC;


--
-- Name: v_stages_active; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_stages_active AS
 SELECT s.id,
    s.championship_id,
    c.name AS championship_name,
    s.track_id,
    t.name AS track_name,
    t.city AS track_city,
    s.stage_no,
    s.name,
    s.event_date,
    s.registration_opens_at,
    s.registration_closes_at,
    s.participants_limit,
    s.status,
    ( SELECT (count(*))::integer AS count
           FROM public.applications a
          WHERE ((a.stage_id = s.id) AND (a.archived_at IS NULL))) AS applications_count
   FROM ((public.stages s
     JOIN public.championships c ON ((c.id = s.championship_id)))
     JOIN public.tracks t ON ((t.id = s.track_id)))
  WHERE ((s.archived_at IS NULL) AND (c.archived_at IS NULL));


--
-- Name: v_users_directory_masked; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_users_directory_masked AS
 SELECT id,
    login,
    dba.mask_email(email) AS email_masked,
    full_name,
    dba.mask_phone(phone) AS phone_masked,
    is_active,
    last_login_at,
    ( SELECT string_agg(r.code, ', '::text ORDER BY r.code) AS string_agg
           FROM (public.user_roles ur
             JOIN public.roles r ON ((r.id = ur.role_id)))
          WHERE (ur.user_id = u.id)) AS roles
   FROM public.users u
  WHERE (archived_at IS NULL);


--
-- Name: application_statuses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_statuses ALTER COLUMN id SET DEFAULT nextval('public.application_statuses_id_seq'::regclass);


--
-- Name: applications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications ALTER COLUMN id SET DEFAULT nextval('public.applications_id_seq'::regclass);


--
-- Name: audit_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log ALTER COLUMN id SET DEFAULT nextval('public.audit_log_id_seq'::regclass);


--
-- Name: car_classes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car_classes ALTER COLUMN id SET DEFAULT nextval('public.car_classes_id_seq'::regclass);


--
-- Name: cars id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cars ALTER COLUMN id SET DEFAULT nextval('public.cars_id_seq'::regclass);


--
-- Name: championship_standings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championship_standings ALTER COLUMN id SET DEFAULT nextval('public.championship_standings_id_seq'::regclass);


--
-- Name: championships id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championships ALTER COLUMN id SET DEFAULT nextval('public.championships_id_seq'::regclass);


--
-- Name: coaches id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coaches ALTER COLUMN id SET DEFAULT nextval('public.coaches_id_seq'::regclass);


--
-- Name: dba_backups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dba_backups ALTER COLUMN id SET DEFAULT nextval('public.dba_backups_id_seq'::regclass);


--
-- Name: dba_maintenance_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dba_maintenance_jobs ALTER COLUMN id SET DEFAULT nextval('public.dba_maintenance_jobs_id_seq'::regclass);


--
-- Name: dba_metrics_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dba_metrics_history ALTER COLUMN id SET DEFAULT nextval('public.dba_metrics_history_id_seq'::regclass);


--
-- Name: drivers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers ALTER COLUMN id SET DEFAULT nextval('public.drivers_id_seq'::regclass);


--
-- Name: emergency_access_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.emergency_access_requests ALTER COLUMN id SET DEFAULT nextval('public.emergency_access_requests_id_seq'::regclass);


--
-- Name: import_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_jobs ALTER COLUMN id SET DEFAULT nextval('public.import_jobs_id_seq'::regclass);


--
-- Name: import_rows id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_rows ALTER COLUMN id SET DEFAULT nextval('public.import_rows_id_seq'::regclass);


--
-- Name: judge_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judge_assignments ALTER COLUMN id SET DEFAULT nextval('public.judge_assignments_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: qualification_scores id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qualification_scores ALTER COLUMN id SET DEFAULT nextval('public.qualification_scores_id_seq'::regclass);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('public.refresh_tokens_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: seasons id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seasons ALTER COLUMN id SET DEFAULT nextval('public.seasons_id_seq'::regclass);


--
-- Name: stage_results id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stage_results ALTER COLUMN id SET DEFAULT nextval('public.stage_results_id_seq'::regclass);


--
-- Name: stages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stages ALTER COLUMN id SET DEFAULT nextval('public.stages_id_seq'::regclass);


--
-- Name: teams id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams ALTER COLUMN id SET DEFAULT nextval('public.teams_id_seq'::regclass);


--
-- Name: ticket_reservations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_reservations ALTER COLUMN id SET DEFAULT nextval('public.ticket_reservations_id_seq'::regclass);


--
-- Name: tracks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tracks ALTER COLUMN id SET DEFAULT nextval('public.tracks_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
7e528343-7782-4d09-b025-9ed92fe25980	ed223df679ab804a2e0373366943d672922b00b58a47b02f25da85dbc38d9d6f	2026-11-30 13:13:05.183271+00	20261201000000_ticket_reservations	\N	\N	2026-11-30 13:13:05.161771+00	1
f87127b5-953f-46cf-b3ab-2f8a78c5dc43	02ff2cd4276a68b0b817aeddd6d946d9217812c04a0ff61f3a953fcdede1f1c0	2026-11-30 12:55:07.735239+00	20250915000000_init	\N	\N	2026-11-30 12:55:07.654594+00	1
5cdbbbf8-308c-4bd0-8c8b-1fadea1ad16e	6489e004cf567d1097a248b8196e2c2fcb0698a5d414a9c7c1038eb72583747c	2026-11-30 12:55:40.209503+00	20251019000000_server_logic	\N	\N	2026-11-30 12:55:40.188122+00	1
a2ec67ed-f2f8-4af6-b223-a5b1714047e7	a2b4d6d9aa4da33d4206587d190fd9ee79d67aac43ee446503758e07155d7d96	2026-11-30 13:31:21.211129+00	20261201010000_ticket_quantity_by_capacity	\N	\N	2026-11-30 13:31:21.200627+00	1
17528fc3-59b5-493f-a394-fac9082bdd6b	d6c60597acaf50305bdc1cd0349015131630cff189fb18383255aaa0f2b5f378	2026-11-30 12:55:40.224508+00	20261027000000_integrity	\N	\N	2026-11-30 12:55:40.212464+00	1
ba1ecd42-2370-4968-b680-2ab1f4ac322f	98fed48c1dc86913813d4833631bfa80ac0c77ebd0943e1d8a87c68026de9287	2026-11-30 12:55:40.248723+00	20261102000000_judging_scores	\N	\N	2026-11-30 12:55:40.227964+00	1
ed574f5d-c751-4f1b-8786-764ffe68cdc8	a4265876af562c23c2c2d9f89a31fcb08b5b1f65122c27de8eded716436fe907	2026-11-30 12:55:40.266995+00	20261102010000_csv_import	\N	\N	2026-11-30 12:55:40.251742+00	1
1ee57606-aea3-4e5d-92de-504f80b282bb	15479a7ea8cb2b82c21050763807ff98d7ce97cb836096be54992ccce48d5563	2026-11-30 13:39:15.571203+00	20261201020000_ticket_returns	\N	\N	2026-11-30 13:39:15.552367+00	1
cc2e64e2-6d10-4305-9fc5-a60050717748	d9a2fd1198dda11c4f457e40c315a35890446f0f1522210306c06f6f4419bcb6	2026-11-30 12:55:40.278192+00	20261102020000_row_level_security	\N	\N	2026-11-30 12:55:40.269533+00	1
bf07aeb8-ba22-4499-a45f-fea374cd5d21	d7f5fd3e6a43f4d36e9e8fd6a254a64b4df58b80ae2bd64231f5b2290ce6399e	2026-11-30 12:55:40.289561+00	20261102030000_stage_lifecycle	\N	\N	2026-11-30 12:55:40.280972+00	1
2b08f478-c38f-4db8-bc05-60b470e7c0b5	c73cc2f2cfcc0e952128845862023a7a65af84879560e69bc60145e436c40aed	2026-11-30 12:55:40.301202+00	20261102040000_chief_score_revision	\N	\N	2026-11-30 12:55:40.293057+00	1
4f13e353-1b13-4aec-a101-a779deb3ad4e	50e94b140f71e5937ccd481b8fbb69a3a291d418227116880ae163198429edc5	2026-11-30 14:03:08.657302+00	20261201030000_ticket_owner	\N	\N	2026-11-30 14:03:08.638564+00	1
37868135-0cc2-4f69-a641-d283ee9e81a9	54e7a8b56d9cb1a226a542d29c11bd6725473c5535aa0499062ee80073fd42b0	2026-11-30 12:55:40.321253+00	20261117000000_teams_coaches	\N	\N	2026-11-30 12:55:40.3049+00	1
e9a4bab4-6058-40fd-9c44-bb699e9adf45	478ca487a6a619b3132b58bae4c20cdc4b4ecf9231ec8dce90aa4af50674788a	2026-11-30 12:55:40.332084+00	20261130000000_stage_schedule_publication	\N	\N	2026-11-30 12:55:40.324118+00	1
\.


--
-- Data for Name: application_statuses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.application_statuses (id, code, name_ru, name_en, sort_order, is_active) FROM stdin;
1	DRAFT	Черновик	\N	0	t
2	SUBMITTED	Подана	\N	0	t
3	IN_REVIEW	На проверке	\N	0	t
4	APPROVED	Одобрена	\N	0	t
5	REJECTED	Отклонена	\N	0	t
6	NEEDS_CORRECTION	Требует исправления	\N	0	t
\.


--
-- Data for Name: applications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.applications (id, stage_id, driver_id, car_id, car_number, status_id, submitted_at, decided_at, decided_by, rejection_reason_id, comment, created_at, updated_at, archived_at) FROM stdin;
1	1	1	1	10	2	2026-11-30 12:56:09.115	\N	\N	\N	\N	2026-11-30 12:56:09.117	2026-11-30 12:56:09.117	\N
2	2	1	1	10	4	2026-11-30 12:56:09.134	\N	\N	\N	\N	2026-11-30 12:56:09.135	2026-11-30 12:56:09.135	\N
3	3	1	1	10	4	2026-11-30 12:56:09.157	\N	\N	\N	\N	2026-11-30 12:56:09.158	2026-11-30 12:56:09.158	\N
4	1	2	2	11	3	2026-11-30 12:56:09.199	\N	\N	\N	\N	2026-11-30 12:56:09.2	2026-11-30 12:56:09.2	\N
5	2	2	2	11	4	2026-11-30 12:56:09.205	\N	\N	\N	\N	2026-11-30 12:56:09.207	2026-11-30 12:56:09.207	\N
6	3	2	2	11	4	2026-11-30 12:56:09.222	\N	\N	\N	\N	2026-11-30 12:56:09.223	2026-11-30 12:56:09.223	\N
7	1	3	3	12	4	2026-11-30 12:56:09.252	\N	\N	\N	\N	2026-11-30 12:56:09.253	2026-11-30 12:56:09.253	\N
8	2	3	3	12	4	2026-11-30 12:56:09.266	\N	\N	\N	\N	2026-11-30 12:56:09.267	2026-11-30 12:56:09.267	\N
9	3	3	3	12	4	2026-11-30 12:56:09.279	\N	\N	\N	\N	2026-11-30 12:56:09.28	2026-11-30 12:56:09.28	\N
10	1	4	4	13	5	2026-11-30 12:56:09.319	\N	\N	\N	\N	2026-11-30 12:56:09.32	2026-11-30 12:56:09.32	\N
11	2	4	4	13	4	2026-11-30 12:56:09.325	\N	\N	\N	\N	2026-11-30 12:56:09.327	2026-11-30 12:56:09.327	\N
12	3	4	4	13	4	2026-11-30 12:56:09.338	\N	\N	\N	\N	2026-11-30 12:56:09.339	2026-11-30 12:56:09.339	\N
13	1	5	5	14	2	2026-11-30 12:56:09.367	\N	\N	\N	\N	2026-11-30 12:56:09.368	2026-11-30 12:56:09.368	\N
14	2	5	5	14	4	2026-11-30 12:56:09.376	\N	\N	\N	\N	2026-11-30 12:56:09.378	2026-11-30 12:56:09.378	\N
15	3	5	5	14	4	2026-11-30 12:56:09.394	\N	\N	\N	\N	2026-11-30 12:56:09.396	2026-11-30 12:56:09.396	\N
16	1	6	6	15	3	2026-11-30 12:56:09.441	\N	\N	\N	\N	2026-11-30 12:56:09.443	2026-11-30 12:56:09.443	\N
17	2	6	6	15	4	2026-11-30 12:56:09.45	\N	\N	\N	\N	2026-11-30 12:56:09.451	2026-11-30 12:56:09.451	\N
18	3	6	6	15	4	2026-11-30 12:56:09.463	\N	\N	\N	\N	2026-11-30 12:56:09.465	2026-11-30 12:56:09.465	\N
19	1	7	7	16	4	2026-11-30 12:56:09.489	\N	\N	\N	\N	2026-11-30 12:56:09.49	2026-11-30 12:56:09.49	\N
20	2	7	7	16	4	2026-11-30 12:56:09.497	\N	\N	\N	\N	2026-11-30 12:56:09.498	2026-11-30 12:56:09.498	\N
21	3	7	7	16	4	2026-11-30 12:56:09.514	\N	\N	\N	\N	2026-11-30 12:56:09.515	2026-11-30 12:56:09.515	\N
22	1	8	8	17	5	2026-11-30 12:56:09.538	\N	\N	\N	\N	2026-11-30 12:56:09.539	2026-11-30 12:56:09.539	\N
23	2	8	8	17	4	2026-11-30 12:56:09.545	\N	\N	\N	\N	2026-11-30 12:56:09.547	2026-11-30 12:56:09.547	\N
24	3	8	8	17	4	2026-11-30 12:56:09.561	\N	\N	\N	\N	2026-11-30 12:56:09.562	2026-11-30 12:56:09.562	\N
25	1	9	9	18	2	2026-11-30 12:56:09.591	\N	\N	\N	\N	2026-11-30 12:56:09.592	2026-11-30 12:56:09.592	\N
26	2	9	9	18	4	2026-11-30 12:56:09.6	\N	\N	\N	\N	2026-11-30 12:56:09.601	2026-11-30 12:56:09.601	\N
27	3	9	9	18	4	2026-11-30 12:56:09.612	\N	\N	\N	\N	2026-11-30 12:56:09.614	2026-11-30 12:56:09.614	\N
28	1	10	10	19	3	2026-11-30 12:56:09.645	\N	\N	\N	\N	2026-11-30 12:56:09.646	2026-11-30 12:56:09.646	\N
29	2	10	10	19	4	2026-11-30 12:56:09.653	\N	\N	\N	\N	2026-11-30 12:56:09.655	2026-11-30 12:56:09.655	\N
30	3	10	10	19	4	2026-11-30 12:56:09.668	\N	\N	\N	\N	2026-11-30 12:56:09.67	2026-11-30 12:56:09.67	\N
31	1	11	11	20	4	2026-11-30 12:56:09.695	\N	\N	\N	\N	2026-11-30 12:56:09.696	2026-11-30 12:56:09.696	\N
32	2	11	11	20	4	2026-11-30 12:56:09.704	\N	\N	\N	\N	2026-11-30 12:56:09.705	2026-11-30 12:56:09.705	\N
33	3	11	11	20	4	2026-11-30 12:56:09.72	\N	\N	\N	\N	2026-11-30 12:56:09.722	2026-11-30 12:56:09.722	\N
34	1	12	12	21	5	2026-11-30 12:56:09.752	\N	\N	\N	\N	2026-11-30 12:56:09.754	2026-11-30 12:56:09.754	\N
35	2	12	12	21	4	2026-11-30 12:56:09.761	\N	\N	\N	\N	2026-11-30 12:56:09.763	2026-11-30 12:56:09.763	\N
36	3	12	12	21	4	2026-11-30 12:56:09.783	\N	\N	\N	\N	2026-11-30 12:56:09.784	2026-11-30 12:56:09.784	\N
37	1	13	13	22	2	2026-11-30 12:56:09.818	\N	\N	\N	\N	2026-11-30 12:56:09.82	2026-11-30 12:56:09.82	\N
38	2	13	13	22	4	2026-11-30 12:56:09.827	\N	\N	\N	\N	2026-11-30 12:56:09.828	2026-11-30 12:56:09.828	\N
39	3	13	13	22	4	2026-11-30 12:56:09.842	\N	\N	\N	\N	2026-11-30 12:56:09.844	2026-11-30 12:56:09.844	\N
40	1	14	14	23	3	2026-11-30 12:56:09.876	\N	\N	\N	\N	2026-11-30 12:56:09.877	2026-11-30 12:56:09.877	\N
41	2	14	14	23	4	2026-11-30 12:56:09.882	\N	\N	\N	\N	2026-11-30 12:56:09.884	2026-11-30 12:56:09.884	\N
42	3	14	14	23	4	2026-11-30 12:56:09.897	\N	\N	\N	\N	2026-11-30 12:56:09.899	2026-11-30 12:56:09.899	\N
43	1	15	15	24	4	2026-11-30 12:56:09.925	\N	\N	\N	\N	2026-11-30 12:56:09.926	2026-11-30 12:56:09.926	\N
44	2	15	15	24	4	2026-11-30 12:56:09.933	\N	\N	\N	\N	2026-11-30 12:56:09.934	2026-11-30 12:56:09.934	\N
45	3	15	15	24	4	2026-11-30 12:56:09.944	\N	\N	\N	\N	2026-11-30 12:56:09.945	2026-11-30 12:56:09.945	\N
46	1	16	16	25	5	2026-11-30 12:56:09.976	\N	\N	\N	\N	2026-11-30 12:56:09.977	2026-11-30 12:56:09.977	\N
47	2	16	16	25	4	2026-11-30 12:56:09.986	\N	\N	\N	\N	2026-11-30 12:56:09.987	2026-11-30 12:56:09.987	\N
48	3	16	16	25	4	2026-11-30 12:56:10.007	\N	\N	\N	\N	2026-11-30 12:56:10.008	2026-11-30 12:56:10.008	\N
49	1	17	17	26	2	2026-11-30 12:56:10.051	\N	\N	\N	\N	2026-11-30 12:56:10.052	2026-11-30 12:56:10.052	\N
50	2	17	17	26	4	2026-11-30 12:56:10.059	\N	\N	\N	\N	2026-11-30 12:56:10.061	2026-11-30 12:56:10.061	\N
51	3	17	17	26	4	2026-11-30 12:56:10.072	\N	\N	\N	\N	2026-11-30 12:56:10.073	2026-11-30 12:56:10.073	\N
52	1	18	18	27	3	2026-11-30 12:56:10.101	\N	\N	\N	\N	2026-11-30 12:56:10.102	2026-11-30 12:56:10.102	\N
53	2	18	18	27	4	2026-11-30 12:56:10.118	\N	\N	\N	\N	2026-11-30 12:56:10.119	2026-11-30 12:56:10.119	\N
54	3	18	18	27	4	2026-11-30 12:56:10.153	\N	\N	\N	\N	2026-11-30 12:56:10.155	2026-11-30 12:56:10.155	\N
55	1	19	19	28	4	2026-11-30 12:56:10.232	\N	\N	\N	\N	2026-11-30 12:56:10.233	2026-11-30 12:56:10.233	\N
56	2	19	19	28	4	2026-11-30 12:56:10.251	\N	\N	\N	\N	2026-11-30 12:56:10.252	2026-11-30 12:56:10.252	\N
57	3	19	19	28	4	2026-11-30 12:56:10.288	\N	\N	\N	\N	2026-11-30 12:56:10.289	2026-11-30 12:56:10.289	\N
58	1	20	20	29	5	2026-11-30 12:56:10.365	\N	\N	\N	\N	2026-11-30 12:56:10.366	2026-11-30 12:56:10.366	\N
59	2	20	20	29	4	2026-11-30 12:56:10.372	\N	\N	\N	\N	2026-11-30 12:56:10.373	2026-11-30 12:56:10.373	\N
60	3	20	20	29	4	2026-11-30 12:56:10.399	\N	\N	\N	\N	2026-11-30 12:56:10.4	2026-11-30 12:56:10.4	\N
61	1	21	21	30	2	2026-11-30 12:56:10.45	\N	\N	\N	\N	2026-11-30 12:56:10.451	2026-11-30 12:56:10.451	\N
62	2	21	21	30	4	2026-11-30 12:56:10.461	\N	\N	\N	\N	2026-11-30 12:56:10.462	2026-11-30 12:56:10.462	\N
63	3	21	21	30	4	2026-11-30 12:56:10.492	\N	\N	\N	\N	2026-11-30 12:56:10.494	2026-11-30 12:56:10.494	\N
64	1	22	22	31	3	2026-11-30 12:56:10.536	\N	\N	\N	\N	2026-11-30 12:56:10.538	2026-11-30 12:56:10.538	\N
65	2	22	22	31	4	2026-11-30 12:56:10.543	\N	\N	\N	\N	2026-11-30 12:56:10.544	2026-11-30 12:56:10.544	\N
66	3	22	22	31	4	2026-11-30 12:56:10.556	\N	\N	\N	\N	2026-11-30 12:56:10.558	2026-11-30 12:56:10.558	\N
67	1	23	23	32	4	2026-11-30 12:56:10.588	\N	\N	\N	\N	2026-11-30 12:56:10.589	2026-11-30 12:56:10.589	\N
68	2	23	23	32	4	2026-11-30 12:56:10.599	\N	\N	\N	\N	2026-11-30 12:56:10.6	2026-11-30 12:56:10.6	\N
69	3	23	23	32	4	2026-11-30 12:56:10.618	\N	\N	\N	\N	2026-11-30 12:56:10.62	2026-11-30 12:56:10.62	\N
70	1	24	24	33	5	2026-11-30 12:56:10.649	\N	\N	\N	\N	2026-11-30 12:56:10.651	2026-11-30 12:56:10.651	\N
71	2	24	24	33	4	2026-11-30 12:56:10.658	\N	\N	\N	\N	2026-11-30 12:56:10.659	2026-11-30 12:56:10.659	\N
72	3	24	24	33	4	2026-11-30 12:56:10.673	\N	\N	\N	\N	2026-11-30 12:56:10.674	2026-11-30 12:56:10.674	\N
73	1	25	25	34	2	2026-11-30 12:56:10.755	\N	\N	\N	\N	2026-11-30 12:56:10.756	2026-11-30 12:56:10.756	\N
74	2	25	25	34	4	2026-11-30 12:56:10.778	\N	\N	\N	\N	2026-11-30 12:56:10.779	2026-11-30 12:56:10.779	\N
75	3	25	25	34	4	2026-11-30 12:56:10.81	\N	\N	\N	\N	2026-11-30 12:56:10.812	2026-11-30 12:56:10.812	\N
76	1	26	26	35	3	2026-11-30 12:56:10.884	\N	\N	\N	\N	2026-11-30 12:56:10.885	2026-11-30 12:56:10.885	\N
77	2	26	26	35	4	2026-11-30 12:56:10.896	\N	\N	\N	\N	2026-11-30 12:56:10.897	2026-11-30 12:56:10.897	\N
78	3	26	26	35	4	2026-11-30 12:56:10.916	\N	\N	\N	\N	2026-11-30 12:56:10.918	2026-11-30 12:56:10.918	\N
79	1	27	27	36	4	2026-11-30 12:56:10.956	\N	\N	\N	\N	2026-11-30 12:56:10.958	2026-11-30 12:56:10.958	\N
80	2	27	27	36	4	2026-11-30 12:56:10.972	\N	\N	\N	\N	2026-11-30 12:56:10.974	2026-11-30 12:56:10.974	\N
81	3	27	27	36	4	2026-11-30 12:56:10.993	\N	\N	\N	\N	2026-11-30 12:56:10.995	2026-11-30 12:56:10.995	\N
82	1	28	28	37	5	2026-11-30 12:56:11.021	\N	\N	\N	\N	2026-11-30 12:56:11.023	2026-11-30 12:56:11.023	\N
83	2	28	28	37	4	2026-11-30 12:56:11.039	\N	\N	\N	\N	2026-11-30 12:56:11.04	2026-11-30 12:56:11.04	\N
84	3	28	28	37	4	2026-11-30 12:56:11.064	\N	\N	\N	\N	2026-11-30 12:56:11.066	2026-11-30 12:56:11.066	\N
85	1	29	29	38	2	2026-11-30 12:56:11.094	\N	\N	\N	\N	2026-11-30 12:56:11.095	2026-11-30 12:56:11.095	\N
86	2	29	29	38	4	2026-11-30 12:56:11.104	\N	\N	\N	\N	2026-11-30 12:56:11.106	2026-11-30 12:56:11.106	\N
87	3	29	29	38	4	2026-11-30 12:56:11.123	\N	\N	\N	\N	2026-11-30 12:56:11.124	2026-11-30 12:56:11.124	\N
88	1	30	30	39	3	2026-11-30 12:56:11.154	\N	\N	\N	\N	2026-11-30 12:56:11.155	2026-11-30 12:56:11.155	\N
89	2	30	30	39	4	2026-11-30 12:56:11.166	\N	\N	\N	\N	2026-11-30 12:56:11.168	2026-11-30 12:56:11.168	\N
90	3	30	30	39	4	2026-11-30 12:56:11.187	\N	\N	\N	\N	2026-11-30 12:56:11.188	2026-11-30 12:56:11.188	\N
91	1	31	31	40	4	2026-11-30 12:56:11.218	\N	\N	\N	\N	2026-11-30 12:56:11.219	2026-11-30 12:56:11.219	\N
92	2	31	31	40	4	2026-11-30 12:56:11.225	\N	\N	\N	\N	2026-11-30 12:56:11.227	2026-11-30 12:56:11.227	\N
93	3	31	31	40	4	2026-11-30 12:56:11.241	\N	\N	\N	\N	2026-11-30 12:56:11.243	2026-11-30 12:56:11.243	\N
94	1	32	32	41	5	2026-11-30 12:56:11.276	\N	\N	\N	\N	2026-11-30 12:56:11.277	2026-11-30 12:56:11.277	\N
95	2	32	32	41	4	2026-11-30 12:56:11.282	\N	\N	\N	\N	2026-11-30 12:56:11.283	2026-11-30 12:56:11.283	\N
96	3	32	32	41	4	2026-11-30 12:56:11.301	\N	\N	\N	\N	2026-11-30 12:56:11.303	2026-11-30 12:56:11.303	\N
97	1	33	33	42	2	2026-11-30 12:56:11.338	\N	\N	\N	\N	2026-11-30 12:56:11.34	2026-11-30 12:56:11.34	\N
98	2	33	33	42	4	2026-11-30 12:56:11.345	\N	\N	\N	\N	2026-11-30 12:56:11.346	2026-11-30 12:56:11.346	\N
99	3	33	33	42	4	2026-11-30 12:56:11.356	\N	\N	\N	\N	2026-11-30 12:56:11.357	2026-11-30 12:56:11.357	\N
100	1	34	34	43	3	2026-11-30 12:56:11.395	\N	\N	\N	\N	2026-11-30 12:56:11.396	2026-11-30 12:56:11.396	\N
101	2	34	34	43	4	2026-11-30 12:56:11.404	\N	\N	\N	\N	2026-11-30 12:56:11.405	2026-11-30 12:56:11.405	\N
102	3	34	34	43	4	2026-11-30 12:56:11.419	\N	\N	\N	\N	2026-11-30 12:56:11.42	2026-11-30 12:56:11.42	\N
103	1	35	35	44	4	2026-11-30 12:56:11.466	\N	\N	\N	\N	2026-11-30 12:56:11.468	2026-11-30 12:56:11.468	\N
104	2	35	35	44	4	2026-11-30 12:56:11.479	\N	\N	\N	\N	2026-11-30 12:56:11.481	2026-11-30 12:56:11.481	\N
105	3	35	35	44	4	2026-11-30 12:56:11.498	\N	\N	\N	\N	2026-11-30 12:56:11.499	2026-11-30 12:56:11.499	\N
106	1	36	36	45	5	2026-11-30 12:56:11.525	\N	\N	\N	\N	2026-11-30 12:56:11.526	2026-11-30 12:56:11.526	\N
107	2	36	36	45	4	2026-11-30 12:56:11.535	\N	\N	\N	\N	2026-11-30 12:56:11.536	2026-11-30 12:56:11.536	\N
108	3	36	36	45	4	2026-11-30 12:56:11.551	\N	\N	\N	\N	2026-11-30 12:56:11.552	2026-11-30 12:56:11.552	\N
109	1	37	37	46	2	2026-11-30 12:56:11.581	\N	\N	\N	\N	2026-11-30 12:56:11.582	2026-11-30 12:56:11.582	\N
110	2	37	37	46	4	2026-11-30 12:56:11.59	\N	\N	\N	\N	2026-11-30 12:56:11.591	2026-11-30 12:56:11.591	\N
111	3	37	37	46	4	2026-11-30 12:56:11.604	\N	\N	\N	\N	2026-11-30 12:56:11.605	2026-11-30 12:56:11.605	\N
112	1	38	38	47	3	2026-11-30 12:56:11.637	\N	\N	\N	\N	2026-11-30 12:56:11.638	2026-11-30 12:56:11.638	\N
113	2	38	38	47	4	2026-11-30 12:56:11.644	\N	\N	\N	\N	2026-11-30 12:56:11.645	2026-11-30 12:56:11.645	\N
114	3	38	38	47	4	2026-11-30 12:56:11.661	\N	\N	\N	\N	2026-11-30 12:56:11.663	2026-11-30 12:56:11.663	\N
115	1	39	39	48	4	2026-11-30 12:56:11.689	\N	\N	\N	\N	2026-11-30 12:56:11.69	2026-11-30 12:56:11.69	\N
116	2	39	39	48	4	2026-11-30 12:56:11.7	\N	\N	\N	\N	2026-11-30 12:56:11.701	2026-11-30 12:56:11.701	\N
117	3	39	39	48	4	2026-11-30 12:56:11.718	\N	\N	\N	\N	2026-11-30 12:56:11.72	2026-11-30 12:56:11.72	\N
118	1	40	40	49	5	2026-11-30 12:56:11.75	\N	\N	\N	\N	2026-11-30 12:56:11.751	2026-11-30 12:56:11.751	\N
119	2	40	40	49	4	2026-11-30 12:56:11.757	\N	\N	\N	\N	2026-11-30 12:56:11.758	2026-11-30 12:56:11.758	\N
120	3	40	40	49	4	2026-11-30 12:56:11.776	\N	\N	\N	\N	2026-11-30 12:56:11.778	2026-11-30 12:56:11.778	\N
121	1	41	41	50	2	2026-11-30 12:56:11.814	\N	\N	\N	\N	2026-11-30 12:56:11.815	2026-11-30 12:56:11.815	\N
122	2	41	41	50	4	2026-11-30 12:56:11.822	\N	\N	\N	\N	2026-11-30 12:56:11.824	2026-11-30 12:56:11.824	\N
123	3	41	41	50	4	2026-11-30 12:56:11.849	\N	\N	\N	\N	2026-11-30 12:56:11.851	2026-11-30 12:56:11.851	\N
124	1	42	42	51	3	2026-11-30 12:56:11.894	\N	\N	\N	\N	2026-11-30 12:56:11.896	2026-11-30 12:56:11.896	\N
125	2	42	42	51	4	2026-11-30 12:56:11.905	\N	\N	\N	\N	2026-11-30 12:56:11.906	2026-11-30 12:56:11.906	\N
126	3	42	42	51	4	2026-11-30 12:56:11.932	\N	\N	\N	\N	2026-11-30 12:56:11.934	2026-11-30 12:56:11.934	\N
127	1	43	43	52	4	2026-11-30 12:56:11.967	\N	\N	\N	\N	2026-11-30 12:56:11.968	2026-11-30 12:56:11.968	\N
128	2	43	43	52	4	2026-11-30 12:56:11.976	\N	\N	\N	\N	2026-11-30 12:56:11.977	2026-11-30 12:56:11.977	\N
129	3	43	43	52	4	2026-11-30 12:56:12.001	\N	\N	\N	\N	2026-11-30 12:56:12.002	2026-11-30 12:56:12.002	\N
130	1	44	44	53	5	2026-11-30 12:56:12.04	\N	\N	\N	\N	2026-11-30 12:56:12.041	2026-11-30 12:56:12.041	\N
131	2	44	44	53	4	2026-11-30 12:56:12.051	\N	\N	\N	\N	2026-11-30 12:56:12.052	2026-11-30 12:56:12.052	\N
132	3	44	44	53	4	2026-11-30 12:56:12.069	\N	\N	\N	\N	2026-11-30 12:56:12.071	2026-11-30 12:56:12.071	\N
133	1	45	45	54	2	2026-11-30 12:56:12.108	\N	\N	\N	\N	2026-11-30 12:56:12.11	2026-11-30 12:56:12.11	\N
134	2	45	45	54	4	2026-11-30 12:56:12.123	\N	\N	\N	\N	2026-11-30 12:56:12.124	2026-11-30 12:56:12.124	\N
135	3	45	45	54	4	2026-11-30 12:56:12.142	\N	\N	\N	\N	2026-11-30 12:56:12.143	2026-11-30 12:56:12.143	\N
136	1	46	46	55	3	2026-11-30 12:56:12.174	\N	\N	\N	\N	2026-11-30 12:56:12.175	2026-11-30 12:56:12.175	\N
137	2	46	46	55	4	2026-11-30 12:56:12.182	\N	\N	\N	\N	2026-11-30 12:56:12.184	2026-11-30 12:56:12.184	\N
138	3	46	46	55	4	2026-11-30 12:56:12.198	\N	\N	\N	\N	2026-11-30 12:56:12.199	2026-11-30 12:56:12.199	\N
139	1	47	47	56	4	2026-11-30 12:56:12.223	\N	\N	\N	\N	2026-11-30 12:56:12.224	2026-11-30 12:56:12.224	\N
140	2	47	47	56	4	2026-11-30 12:56:12.234	\N	\N	\N	\N	2026-11-30 12:56:12.236	2026-11-30 12:56:12.236	\N
141	3	47	47	56	4	2026-11-30 12:56:12.249	\N	\N	\N	\N	2026-11-30 12:56:12.25	2026-11-30 12:56:12.25	\N
142	1	48	48	57	5	2026-11-30 12:56:12.277	\N	\N	\N	\N	2026-11-30 12:56:12.278	2026-11-30 12:56:12.278	\N
143	2	48	48	57	4	2026-11-30 12:56:12.283	\N	\N	\N	\N	2026-11-30 12:56:12.284	2026-11-30 12:56:12.284	\N
144	3	48	48	57	4	2026-11-30 12:56:12.297	\N	\N	\N	\N	2026-11-30 12:56:12.298	2026-11-30 12:56:12.298	\N
145	1	49	49	58	2	2026-11-30 12:56:12.326	\N	\N	\N	\N	2026-11-30 12:56:12.327	2026-11-30 12:56:12.327	\N
146	2	49	49	58	4	2026-11-30 12:56:12.334	\N	\N	\N	\N	2026-11-30 12:56:12.335	2026-11-30 12:56:12.335	\N
147	3	49	49	58	4	2026-11-30 12:56:12.346	\N	\N	\N	\N	2026-11-30 12:56:12.347	2026-11-30 12:56:12.347	\N
148	1	50	50	59	3	2026-11-30 12:56:12.374	\N	\N	\N	\N	2026-11-30 12:56:12.375	2026-11-30 12:56:12.375	\N
149	2	50	50	59	4	2026-11-30 12:56:12.385	\N	\N	\N	\N	2026-11-30 12:56:12.387	2026-11-30 12:56:12.387	\N
150	3	50	50	59	4	2026-11-30 12:56:12.404	\N	\N	\N	\N	2026-11-30 12:56:12.406	2026-11-30 12:56:12.406	\N
151	1	51	51	60	4	2026-11-30 12:56:12.456	\N	\N	\N	\N	2026-11-30 12:56:12.457	2026-11-30 12:56:12.457	\N
152	2	51	51	60	4	2026-11-30 12:56:12.466	\N	\N	\N	\N	2026-11-30 12:56:12.467	2026-11-30 12:56:12.467	\N
153	3	51	51	60	4	2026-11-30 12:56:12.483	\N	\N	\N	\N	2026-11-30 12:56:12.484	2026-11-30 12:56:12.484	\N
154	1	52	52	61	5	2026-11-30 12:56:12.516	\N	\N	\N	\N	2026-11-30 12:56:12.517	2026-11-30 12:56:12.517	\N
155	2	52	52	61	4	2026-11-30 12:56:12.525	\N	\N	\N	\N	2026-11-30 12:56:12.526	2026-11-30 12:56:12.526	\N
156	3	52	52	61	4	2026-11-30 12:56:12.541	\N	\N	\N	\N	2026-11-30 12:56:12.542	2026-11-30 12:56:12.542	\N
157	1	53	53	62	2	2026-11-30 12:56:12.572	\N	\N	\N	\N	2026-11-30 12:56:12.573	2026-11-30 12:56:12.573	\N
158	2	53	53	62	4	2026-11-30 12:56:12.581	\N	\N	\N	\N	2026-11-30 12:56:12.582	2026-11-30 12:56:12.582	\N
159	3	53	53	62	4	2026-11-30 12:56:12.601	\N	\N	\N	\N	2026-11-30 12:56:12.602	2026-11-30 12:56:12.602	\N
160	1	54	54	63	3	2026-11-30 12:56:12.628	\N	\N	\N	\N	2026-11-30 12:56:12.631	2026-11-30 12:56:12.631	\N
161	2	54	54	63	4	2026-11-30 12:56:12.64	\N	\N	\N	\N	2026-11-30 12:56:12.641	2026-11-30 12:56:12.641	\N
162	3	54	54	63	4	2026-11-30 12:56:12.665	\N	\N	\N	\N	2026-11-30 12:56:12.667	2026-11-30 12:56:12.667	\N
163	1	55	55	64	4	2026-11-30 12:56:12.703	\N	\N	\N	\N	2026-11-30 12:56:12.704	2026-11-30 12:56:12.704	\N
164	2	55	55	64	4	2026-11-30 12:56:12.711	\N	\N	\N	\N	2026-11-30 12:56:12.712	2026-11-30 12:56:12.712	\N
165	3	55	55	64	4	2026-11-30 12:56:12.733	\N	\N	\N	\N	2026-11-30 12:56:12.734	2026-11-30 12:56:12.734	\N
166	1	56	56	65	5	2026-11-30 12:56:12.756	\N	\N	\N	\N	2026-11-30 12:56:12.757	2026-11-30 12:56:12.757	\N
167	2	56	56	65	4	2026-11-30 12:56:12.769	\N	\N	\N	\N	2026-11-30 12:56:12.771	2026-11-30 12:56:12.771	\N
168	3	56	56	65	4	2026-11-30 12:56:12.79	\N	\N	\N	\N	2026-11-30 12:56:12.792	2026-11-30 12:56:12.792	\N
169	1	57	57	66	2	2026-11-30 12:56:12.82	\N	\N	\N	\N	2026-11-30 12:56:12.821	2026-11-30 12:56:12.821	\N
170	2	57	57	66	4	2026-11-30 12:56:12.828	\N	\N	\N	\N	2026-11-30 12:56:12.83	2026-11-30 12:56:12.83	\N
171	3	57	57	66	4	2026-11-30 12:56:12.842	\N	\N	\N	\N	2026-11-30 12:56:12.843	2026-11-30 12:56:12.843	\N
172	1	58	58	67	3	2026-11-30 12:56:12.869	\N	\N	\N	\N	2026-11-30 12:56:12.871	2026-11-30 12:56:12.871	\N
173	2	58	58	67	4	2026-11-30 12:56:12.877	\N	\N	\N	\N	2026-11-30 12:56:12.879	2026-11-30 12:56:12.879	\N
174	3	58	58	67	4	2026-11-30 12:56:12.888	\N	\N	\N	\N	2026-11-30 12:56:12.889	2026-11-30 12:56:12.889	\N
175	1	59	59	68	4	2026-11-30 12:56:12.921	\N	\N	\N	\N	2026-11-30 12:56:12.923	2026-11-30 12:56:12.923	\N
176	2	59	59	68	4	2026-11-30 12:56:12.929	\N	\N	\N	\N	2026-11-30 12:56:12.931	2026-11-30 12:56:12.931	\N
177	3	59	59	68	4	2026-11-30 12:56:12.941	\N	\N	\N	\N	2026-11-30 12:56:12.942	2026-11-30 12:56:12.942	\N
178	1	60	60	69	5	2026-11-30 12:56:12.964	\N	\N	\N	\N	2026-11-30 12:56:12.965	2026-11-30 12:56:12.965	\N
179	2	60	60	69	4	2026-11-30 12:56:12.97	\N	\N	\N	\N	2026-11-30 12:56:12.971	2026-11-30 12:56:12.971	\N
180	3	60	60	69	4	2026-11-30 12:56:12.989	\N	\N	\N	\N	2026-11-30 12:56:12.991	2026-11-30 12:56:12.991	\N
181	1	61	61	70	2	2026-11-30 12:56:13.033	\N	\N	\N	\N	2026-11-30 12:56:13.034	2026-11-30 12:56:13.034	\N
182	2	61	61	70	4	2026-11-30 12:56:13.042	\N	\N	\N	\N	2026-11-30 12:56:13.043	2026-11-30 12:56:13.043	\N
183	3	61	61	70	4	2026-11-30 12:56:13.059	\N	\N	\N	\N	2026-11-30 12:56:13.06	2026-11-30 12:56:13.06	\N
184	1	62	62	71	3	2026-11-30 12:56:13.087	\N	\N	\N	\N	2026-11-30 12:56:13.088	2026-11-30 12:56:13.088	\N
185	2	62	62	71	4	2026-11-30 12:56:13.093	\N	\N	\N	\N	2026-11-30 12:56:13.095	2026-11-30 12:56:13.095	\N
186	3	62	62	71	4	2026-11-30 12:56:13.109	\N	\N	\N	\N	2026-11-30 12:56:13.111	2026-11-30 12:56:13.111	\N
187	1	63	63	72	4	2026-11-30 12:56:13.137	\N	\N	\N	\N	2026-11-30 12:56:13.139	2026-11-30 12:56:13.139	\N
188	2	63	63	72	4	2026-11-30 12:56:13.15	\N	\N	\N	\N	2026-11-30 12:56:13.151	2026-11-30 12:56:13.151	\N
189	3	63	63	72	4	2026-11-30 12:56:13.164	\N	\N	\N	\N	2026-11-30 12:56:13.166	2026-11-30 12:56:13.166	\N
190	1	64	64	73	5	2026-11-30 12:56:13.199	\N	\N	\N	\N	2026-11-30 12:56:13.201	2026-11-30 12:56:13.201	\N
191	2	64	64	73	4	2026-11-30 12:56:13.213	\N	\N	\N	\N	2026-11-30 12:56:13.215	2026-11-30 12:56:13.215	\N
192	3	64	64	73	4	2026-11-30 12:56:13.226	\N	\N	\N	\N	2026-11-30 12:56:13.227	2026-11-30 12:56:13.227	\N
193	1	65	65	74	2	2026-11-30 12:56:13.256	\N	\N	\N	\N	2026-11-30 12:56:13.258	2026-11-30 12:56:13.258	\N
194	2	65	65	74	4	2026-11-30 12:56:13.263	\N	\N	\N	\N	2026-11-30 12:56:13.264	2026-11-30 12:56:13.264	\N
195	3	65	65	74	4	2026-11-30 12:56:13.28	\N	\N	\N	\N	2026-11-30 12:56:13.282	2026-11-30 12:56:13.282	\N
196	1	66	66	75	3	2026-11-30 12:56:13.311	\N	\N	\N	\N	2026-11-30 12:56:13.312	2026-11-30 12:56:13.312	\N
197	2	66	66	75	4	2026-11-30 12:56:13.321	\N	\N	\N	\N	2026-11-30 12:56:13.322	2026-11-30 12:56:13.322	\N
198	3	66	66	75	4	2026-11-30 12:56:13.334	\N	\N	\N	\N	2026-11-30 12:56:13.335	2026-11-30 12:56:13.335	\N
199	1	67	67	76	4	2026-11-30 12:56:13.365	\N	\N	\N	\N	2026-11-30 12:56:13.366	2026-11-30 12:56:13.366	\N
200	2	67	67	76	4	2026-11-30 12:56:13.375	\N	\N	\N	\N	2026-11-30 12:56:13.377	2026-11-30 12:56:13.377	\N
201	3	67	67	76	4	2026-11-30 12:56:13.396	\N	\N	\N	\N	2026-11-30 12:56:13.397	2026-11-30 12:56:13.397	\N
202	1	68	68	77	5	2026-11-30 12:56:13.423	\N	\N	\N	\N	2026-11-30 12:56:13.425	2026-11-30 12:56:13.425	\N
203	2	68	68	77	4	2026-11-30 12:56:13.434	\N	\N	\N	\N	2026-11-30 12:56:13.436	2026-11-30 12:56:13.436	\N
204	3	68	68	77	4	2026-11-30 12:56:13.463	\N	\N	\N	\N	2026-11-30 12:56:13.465	2026-11-30 12:56:13.465	\N
205	1	69	69	78	2	2026-11-30 12:56:13.496	\N	\N	\N	\N	2026-11-30 12:56:13.498	2026-11-30 12:56:13.498	\N
206	2	69	69	78	4	2026-11-30 12:56:13.505	\N	\N	\N	\N	2026-11-30 12:56:13.506	2026-11-30 12:56:13.506	\N
207	3	69	69	78	4	2026-11-30 12:56:13.534	\N	\N	\N	\N	2026-11-30 12:56:13.536	2026-11-30 12:56:13.536	\N
208	1	70	70	79	3	2026-11-30 12:56:13.565	\N	\N	\N	\N	2026-11-30 12:56:13.566	2026-11-30 12:56:13.566	\N
209	2	70	70	79	4	2026-11-30 12:56:13.572	\N	\N	\N	\N	2026-11-30 12:56:13.573	2026-11-30 12:56:13.573	\N
210	3	70	70	79	4	2026-11-30 12:56:13.59	\N	\N	\N	\N	2026-11-30 12:56:13.591	2026-11-30 12:56:13.591	\N
211	1	71	71	80	4	2026-11-30 12:56:13.619	\N	\N	\N	\N	2026-11-30 12:56:13.62	2026-11-30 12:56:13.62	\N
212	2	71	71	80	4	2026-11-30 12:56:13.624	\N	\N	\N	\N	2026-11-30 12:56:13.626	2026-11-30 12:56:13.626	\N
213	3	71	71	80	4	2026-11-30 12:56:13.635	\N	\N	\N	\N	2026-11-30 12:56:13.636	2026-11-30 12:56:13.636	\N
214	1	72	72	81	5	2026-11-30 12:56:13.664	\N	\N	\N	\N	2026-11-30 12:56:13.666	2026-11-30 12:56:13.666	\N
215	2	72	72	81	4	2026-11-30 12:56:13.675	\N	\N	\N	\N	2026-11-30 12:56:13.676	2026-11-30 12:56:13.676	\N
216	3	72	72	81	4	2026-11-30 12:56:13.69	\N	\N	\N	\N	2026-11-30 12:56:13.691	2026-11-30 12:56:13.691	\N
217	1	73	73	82	2	2026-11-30 12:56:13.719	\N	\N	\N	\N	2026-11-30 12:56:13.72	2026-11-30 12:56:13.72	\N
218	2	73	73	82	4	2026-11-30 12:56:13.725	\N	\N	\N	\N	2026-11-30 12:56:13.727	2026-11-30 12:56:13.727	\N
219	3	73	73	82	4	2026-11-30 12:56:13.748	\N	\N	\N	\N	2026-11-30 12:56:13.75	2026-11-30 12:56:13.75	\N
220	1	74	74	83	3	2026-11-30 12:56:13.778	\N	\N	\N	\N	2026-11-30 12:56:13.779	2026-11-30 12:56:13.779	\N
221	2	74	74	83	4	2026-11-30 12:56:13.791	\N	\N	\N	\N	2026-11-30 12:56:13.793	2026-11-30 12:56:13.793	\N
222	3	74	74	83	4	2026-11-30 12:56:13.809	\N	\N	\N	\N	2026-11-30 12:56:13.811	2026-11-30 12:56:13.811	\N
223	1	75	75	84	4	2026-11-30 12:56:13.838	\N	\N	\N	\N	2026-11-30 12:56:13.839	2026-11-30 12:56:13.839	\N
224	2	75	75	84	4	2026-11-30 12:56:13.853	\N	\N	\N	\N	2026-11-30 12:56:13.854	2026-11-30 12:56:13.854	\N
225	3	75	75	84	4	2026-11-30 12:56:13.871	\N	\N	\N	\N	2026-11-30 12:56:13.872	2026-11-30 12:56:13.872	\N
226	1	76	76	85	5	2026-11-30 12:56:13.901	\N	\N	\N	\N	2026-11-30 12:56:13.902	2026-11-30 12:56:13.902	\N
227	2	76	76	85	4	2026-11-30 12:56:13.912	\N	\N	\N	\N	2026-11-30 12:56:13.914	2026-11-30 12:56:13.914	\N
228	3	76	76	85	4	2026-11-30 12:56:13.928	\N	\N	\N	\N	2026-11-30 12:56:13.93	2026-11-30 12:56:13.93	\N
229	1	77	77	86	2	2026-11-30 12:56:13.959	\N	\N	\N	\N	2026-11-30 12:56:13.96	2026-11-30 12:56:13.96	\N
230	2	77	77	86	4	2026-11-30 12:56:13.97	\N	\N	\N	\N	2026-11-30 12:56:13.972	2026-11-30 12:56:13.972	\N
231	3	77	77	86	4	2026-11-30 12:56:13.992	\N	\N	\N	\N	2026-11-30 12:56:13.993	2026-11-30 12:56:13.993	\N
232	1	78	78	87	3	2026-11-30 12:56:14.055	\N	\N	\N	\N	2026-11-30 12:56:14.056	2026-11-30 12:56:14.056	\N
233	2	78	78	87	4	2026-11-30 12:56:14.068	\N	\N	\N	\N	2026-11-30 12:56:14.069	2026-11-30 12:56:14.069	\N
234	3	78	78	87	4	2026-11-30 12:56:14.089	\N	\N	\N	\N	2026-11-30 12:56:14.09	2026-11-30 12:56:14.09	\N
235	1	79	79	88	4	2026-11-30 12:56:14.124	\N	\N	\N	\N	2026-11-30 12:56:14.125	2026-11-30 12:56:14.125	\N
236	2	79	79	88	4	2026-11-30 12:56:14.134	\N	\N	\N	\N	2026-11-30 12:56:14.135	2026-11-30 12:56:14.135	\N
237	3	79	79	88	4	2026-11-30 12:56:14.151	\N	\N	\N	\N	2026-11-30 12:56:14.152	2026-11-30 12:56:14.152	\N
238	1	80	80	89	5	2026-11-30 12:56:14.174	\N	\N	\N	\N	2026-11-30 12:56:14.176	2026-11-30 12:56:14.176	\N
239	2	80	80	89	4	2026-11-30 12:56:14.185	\N	\N	\N	\N	2026-11-30 12:56:14.187	2026-11-30 12:56:14.187	\N
240	3	80	80	89	4	2026-11-30 12:56:14.202	\N	\N	\N	\N	2026-11-30 12:56:14.203	2026-11-30 12:56:14.203	\N
241	1	81	81	90	2	2026-11-30 12:56:14.232	\N	\N	\N	\N	2026-11-30 12:56:14.233	2026-11-30 12:56:14.233	\N
242	2	81	81	90	4	2026-11-30 12:56:14.238	\N	\N	\N	\N	2026-11-30 12:56:14.239	2026-11-30 12:56:14.239	\N
243	3	81	81	90	4	2026-11-30 12:56:14.261	\N	\N	\N	\N	2026-11-30 12:56:14.262	2026-11-30 12:56:14.262	\N
244	1	82	82	91	3	2026-11-30 12:56:14.295	\N	\N	\N	\N	2026-11-30 12:56:14.296	2026-11-30 12:56:14.296	\N
245	2	82	82	91	4	2026-11-30 12:56:14.302	\N	\N	\N	\N	2026-11-30 12:56:14.303	2026-11-30 12:56:14.303	\N
246	3	82	82	91	4	2026-11-30 12:56:14.323	\N	\N	\N	\N	2026-11-30 12:56:14.324	2026-11-30 12:56:14.324	\N
247	1	83	83	92	4	2026-11-30 12:56:14.355	\N	\N	\N	\N	2026-11-30 12:56:14.357	2026-11-30 12:56:14.357	\N
248	2	83	83	92	4	2026-11-30 12:56:14.363	\N	\N	\N	\N	2026-11-30 12:56:14.364	2026-11-30 12:56:14.364	\N
249	3	83	83	92	4	2026-11-30 12:56:14.381	\N	\N	\N	\N	2026-11-30 12:56:14.382	2026-11-30 12:56:14.382	\N
250	1	84	84	93	5	2026-11-30 12:56:14.414	\N	\N	\N	\N	2026-11-30 12:56:14.415	2026-11-30 12:56:14.415	\N
251	2	84	84	93	4	2026-11-30 12:56:14.42	\N	\N	\N	\N	2026-11-30 12:56:14.421	2026-11-30 12:56:14.421	\N
252	3	84	84	93	4	2026-11-30 12:56:14.434	\N	\N	\N	\N	2026-11-30 12:56:14.435	2026-11-30 12:56:14.435	\N
253	1	85	85	94	2	2026-11-30 12:56:14.494	\N	\N	\N	\N	2026-11-30 12:56:14.495	2026-11-30 12:56:14.495	\N
254	2	85	85	94	4	2026-11-30 12:56:14.501	\N	\N	\N	\N	2026-11-30 12:56:14.502	2026-11-30 12:56:14.502	\N
255	3	85	85	94	4	2026-11-30 12:56:14.539	\N	\N	\N	\N	2026-11-30 12:56:14.541	2026-11-30 12:56:14.541	\N
256	1	86	86	95	3	2026-11-30 12:56:14.621	\N	\N	\N	\N	2026-11-30 12:56:14.623	2026-11-30 12:56:14.623	\N
257	2	86	86	95	4	2026-11-30 12:56:14.634	\N	\N	\N	\N	2026-11-30 12:56:14.636	2026-11-30 12:56:14.636	\N
258	3	86	86	95	4	2026-11-30 12:56:14.671	\N	\N	\N	\N	2026-11-30 12:56:14.673	2026-11-30 12:56:14.673	\N
259	1	87	87	96	4	2026-11-30 12:56:14.708	\N	\N	\N	\N	2026-11-30 12:56:14.71	2026-11-30 12:56:14.71	\N
260	2	87	87	96	4	2026-11-30 12:56:14.72	\N	\N	\N	\N	2026-11-30 12:56:14.721	2026-11-30 12:56:14.721	\N
261	3	87	87	96	4	2026-11-30 12:56:14.739	\N	\N	\N	\N	2026-11-30 12:56:14.74	2026-11-30 12:56:14.74	\N
262	1	88	88	97	5	2026-11-30 12:56:14.771	\N	\N	\N	\N	2026-11-30 12:56:14.772	2026-11-30 12:56:14.772	\N
263	2	88	88	97	4	2026-11-30 12:56:14.784	\N	\N	\N	\N	2026-11-30 12:56:14.785	2026-11-30 12:56:14.785	\N
264	3	88	88	97	4	2026-11-30 12:56:14.805	\N	\N	\N	\N	2026-11-30 12:56:14.806	2026-11-30 12:56:14.806	\N
265	1	89	89	98	2	2026-11-30 12:56:14.836	\N	\N	\N	\N	2026-11-30 12:56:14.837	2026-11-30 12:56:14.837	\N
266	2	89	89	98	4	2026-11-30 12:56:14.849	\N	\N	\N	\N	2026-11-30 12:56:14.85	2026-11-30 12:56:14.85	\N
267	3	89	89	98	4	2026-11-30 12:56:14.863	\N	\N	\N	\N	2026-11-30 12:56:14.864	2026-11-30 12:56:14.864	\N
268	1	90	90	99	3	2026-11-30 12:56:14.899	\N	\N	\N	\N	2026-11-30 12:56:14.9	2026-11-30 12:56:14.9	\N
269	2	90	90	99	4	2026-11-30 12:56:14.905	\N	\N	\N	\N	2026-11-30 12:56:14.906	2026-11-30 12:56:14.906	\N
270	3	90	90	99	4	2026-11-30 12:56:14.924	\N	\N	\N	\N	2026-11-30 12:56:14.925	2026-11-30 12:56:14.925	\N
271	1	91	91	100	4	2026-11-30 12:56:14.953	\N	\N	\N	\N	2026-11-30 12:56:14.954	2026-11-30 12:56:14.954	\N
272	2	91	91	100	4	2026-11-30 12:56:14.961	\N	\N	\N	\N	2026-11-30 12:56:14.962	2026-11-30 12:56:14.962	\N
273	3	91	91	100	4	2026-11-30 12:56:14.973	\N	\N	\N	\N	2026-11-30 12:56:14.974	2026-11-30 12:56:14.974	\N
274	1	92	92	101	5	2026-11-30 12:56:15.003	\N	\N	\N	\N	2026-11-30 12:56:15.005	2026-11-30 12:56:15.005	\N
275	2	92	92	101	4	2026-11-30 12:56:15.01	\N	\N	\N	\N	2026-11-30 12:56:15.011	2026-11-30 12:56:15.011	\N
276	3	92	92	101	4	2026-11-30 12:56:15.024	\N	\N	\N	\N	2026-11-30 12:56:15.025	2026-11-30 12:56:15.025	\N
277	1	93	93	102	2	2026-11-30 12:56:15.068	\N	\N	\N	\N	2026-11-30 12:56:15.069	2026-11-30 12:56:15.069	\N
278	2	93	93	102	4	2026-11-30 12:56:15.082	\N	\N	\N	\N	2026-11-30 12:56:15.084	2026-11-30 12:56:15.084	\N
279	3	93	93	102	4	2026-11-30 12:56:15.097	\N	\N	\N	\N	2026-11-30 12:56:15.098	2026-11-30 12:56:15.098	\N
280	1	94	94	103	3	2026-11-30 12:56:15.13	\N	\N	\N	\N	2026-11-30 12:56:15.131	2026-11-30 12:56:15.131	\N
281	2	94	94	103	4	2026-11-30 12:56:15.141	\N	\N	\N	\N	2026-11-30 12:56:15.142	2026-11-30 12:56:15.142	\N
282	3	94	94	103	4	2026-11-30 12:56:15.155	\N	\N	\N	\N	2026-11-30 12:56:15.156	2026-11-30 12:56:15.156	\N
283	1	95	95	104	4	2026-11-30 12:56:15.186	\N	\N	\N	\N	2026-11-30 12:56:15.187	2026-11-30 12:56:15.187	\N
284	2	95	95	104	4	2026-11-30 12:56:15.193	\N	\N	\N	\N	2026-11-30 12:56:15.194	2026-11-30 12:56:15.194	\N
285	3	95	95	104	4	2026-11-30 12:56:15.209	\N	\N	\N	\N	2026-11-30 12:56:15.211	2026-11-30 12:56:15.211	\N
286	1	96	96	105	5	2026-11-30 12:56:15.233	\N	\N	\N	\N	2026-11-30 12:56:15.234	2026-11-30 12:56:15.234	\N
287	2	96	96	105	4	2026-11-30 12:56:15.24	\N	\N	\N	\N	2026-11-30 12:56:15.242	2026-11-30 12:56:15.242	\N
288	3	96	96	105	4	2026-11-30 12:56:15.261	\N	\N	\N	\N	2026-11-30 12:56:15.263	2026-11-30 12:56:15.263	\N
289	1	97	97	106	2	2026-11-30 12:56:15.29	\N	\N	\N	\N	2026-11-30 12:56:15.291	2026-11-30 12:56:15.291	\N
290	2	97	97	106	4	2026-11-30 12:56:15.297	\N	\N	\N	\N	2026-11-30 12:56:15.298	2026-11-30 12:56:15.298	\N
291	3	97	97	106	4	2026-11-30 12:56:15.309	\N	\N	\N	\N	2026-11-30 12:56:15.311	2026-11-30 12:56:15.311	\N
292	1	98	98	107	3	2026-11-30 12:56:15.348	\N	\N	\N	\N	2026-11-30 12:56:15.349	2026-11-30 12:56:15.349	\N
293	2	98	98	107	4	2026-11-30 12:56:15.355	\N	\N	\N	\N	2026-11-30 12:56:15.356	2026-11-30 12:56:15.356	\N
294	3	98	98	107	4	2026-11-30 12:56:15.376	\N	\N	\N	\N	2026-11-30 12:56:15.378	2026-11-30 12:56:15.378	\N
295	1	99	99	108	4	2026-11-30 12:56:15.428	\N	\N	\N	\N	2026-11-30 12:56:15.43	2026-11-30 12:56:15.43	\N
296	2	99	99	108	4	2026-11-30 12:56:15.436	\N	\N	\N	\N	2026-11-30 12:56:15.437	2026-11-30 12:56:15.437	\N
297	3	99	99	108	4	2026-11-30 12:56:15.454	\N	\N	\N	\N	2026-11-30 12:56:15.455	2026-11-30 12:56:15.455	\N
298	1	100	100	109	5	2026-11-30 12:56:15.491	\N	\N	\N	\N	2026-11-30 12:56:15.492	2026-11-30 12:56:15.492	\N
299	2	100	100	109	4	2026-11-30 12:56:15.498	\N	\N	\N	\N	2026-11-30 12:56:15.5	2026-11-30 12:56:15.5	\N
300	3	100	100	109	4	2026-11-30 12:56:15.518	\N	\N	\N	\N	2026-11-30 12:56:15.519	2026-11-30 12:56:15.519	\N
301	1	101	101	110	2	2026-11-30 12:56:15.557	\N	\N	\N	\N	2026-11-30 12:56:15.558	2026-11-30 12:56:15.558	\N
302	2	101	101	110	4	2026-11-30 12:56:15.563	\N	\N	\N	\N	2026-11-30 12:56:15.565	2026-11-30 12:56:15.565	\N
303	3	101	101	110	4	2026-11-30 12:56:15.582	\N	\N	\N	\N	2026-11-30 12:56:15.584	2026-11-30 12:56:15.584	\N
304	1	102	102	111	3	2026-11-30 12:56:15.643	\N	\N	\N	\N	2026-11-30 12:56:15.645	2026-11-30 12:56:15.645	\N
305	2	102	102	111	4	2026-11-30 12:56:15.657	\N	\N	\N	\N	2026-11-30 12:56:15.658	2026-11-30 12:56:15.658	\N
306	3	102	102	111	4	2026-11-30 12:56:15.679	\N	\N	\N	\N	2026-11-30 12:56:15.68	2026-11-30 12:56:15.68	\N
307	1	103	103	112	4	2026-11-30 12:56:15.738	\N	\N	\N	\N	2026-11-30 12:56:15.739	2026-11-30 12:56:15.739	\N
308	2	103	103	112	4	2026-11-30 12:56:15.753	\N	\N	\N	\N	2026-11-30 12:56:15.755	2026-11-30 12:56:15.755	\N
309	3	103	103	112	4	2026-11-30 12:56:15.77	\N	\N	\N	\N	2026-11-30 12:56:15.771	2026-11-30 12:56:15.771	\N
310	1	104	104	113	5	2026-11-30 12:56:15.813	\N	\N	\N	\N	2026-11-30 12:56:15.814	2026-11-30 12:56:15.814	\N
311	2	104	104	113	4	2026-11-30 12:56:15.82	\N	\N	\N	\N	2026-11-30 12:56:15.822	2026-11-30 12:56:15.822	\N
312	3	104	104	113	4	2026-11-30 12:56:15.836	\N	\N	\N	\N	2026-11-30 12:56:15.837	2026-11-30 12:56:15.837	\N
313	1	105	105	114	2	2026-11-30 12:56:15.885	\N	\N	\N	\N	2026-11-30 12:56:15.886	2026-11-30 12:56:15.886	\N
314	2	105	105	114	4	2026-11-30 12:56:15.893	\N	\N	\N	\N	2026-11-30 12:56:15.894	2026-11-30 12:56:15.894	\N
315	3	105	105	114	4	2026-11-30 12:56:15.909	\N	\N	\N	\N	2026-11-30 12:56:15.911	2026-11-30 12:56:15.911	\N
316	1	106	106	115	3	2026-11-30 12:56:15.959	\N	\N	\N	\N	2026-11-30 12:56:15.96	2026-11-30 12:56:15.96	\N
317	2	106	106	115	4	2026-11-30 12:56:15.966	\N	\N	\N	\N	2026-11-30 12:56:15.968	2026-11-30 12:56:15.968	\N
318	3	106	106	115	4	2026-11-30 12:56:15.99	\N	\N	\N	\N	2026-11-30 12:56:15.992	2026-11-30 12:56:15.992	\N
319	1	107	107	116	4	2026-11-30 12:56:16.039	\N	\N	\N	\N	2026-11-30 12:56:16.04	2026-11-30 12:56:16.04	\N
320	2	107	107	116	4	2026-11-30 12:56:16.056	\N	\N	\N	\N	2026-11-30 12:56:16.058	2026-11-30 12:56:16.058	\N
321	3	107	107	116	4	2026-11-30 12:56:16.084	\N	\N	\N	\N	2026-11-30 12:56:16.086	2026-11-30 12:56:16.086	\N
322	1	108	108	117	5	2026-11-30 12:56:16.117	\N	\N	\N	\N	2026-11-30 12:56:16.119	2026-11-30 12:56:16.119	\N
323	2	108	108	117	4	2026-11-30 12:56:16.129	\N	\N	\N	\N	2026-11-30 12:56:16.13	2026-11-30 12:56:16.13	\N
324	3	108	108	117	4	2026-11-30 12:56:16.148	\N	\N	\N	\N	2026-11-30 12:56:16.149	2026-11-30 12:56:16.149	\N
325	1	109	109	118	2	2026-11-30 12:56:16.175	\N	\N	\N	\N	2026-11-30 12:56:16.176	2026-11-30 12:56:16.176	\N
326	2	109	109	118	4	2026-11-30 12:56:16.185	\N	\N	\N	\N	2026-11-30 12:56:16.187	2026-11-30 12:56:16.187	\N
327	3	109	109	118	4	2026-11-30 12:56:16.201	\N	\N	\N	\N	2026-11-30 12:56:16.202	2026-11-30 12:56:16.202	\N
328	1	110	110	119	3	2026-11-30 12:56:16.225	\N	\N	\N	\N	2026-11-30 12:56:16.226	2026-11-30 12:56:16.226	\N
329	2	110	110	119	4	2026-11-30 12:56:16.231	\N	\N	\N	\N	2026-11-30 12:56:16.233	2026-11-30 12:56:16.233	\N
330	3	110	110	119	4	2026-11-30 12:56:16.243	\N	\N	\N	\N	2026-11-30 12:56:16.244	2026-11-30 12:56:16.244	\N
331	1	111	111	120	4	2026-11-30 12:56:16.279	\N	\N	\N	\N	2026-11-30 12:56:16.28	2026-11-30 12:56:16.28	\N
332	2	111	111	120	4	2026-11-30 12:56:16.284	\N	\N	\N	\N	2026-11-30 12:56:16.285	2026-11-30 12:56:16.285	\N
333	3	111	111	120	4	2026-11-30 12:56:16.294	\N	\N	\N	\N	2026-11-30 12:56:16.296	2026-11-30 12:56:16.296	\N
334	1	112	112	121	5	2026-11-30 12:56:16.319	\N	\N	\N	\N	2026-11-30 12:56:16.32	2026-11-30 12:56:16.32	\N
335	2	112	112	121	4	2026-11-30 12:56:16.326	\N	\N	\N	\N	2026-11-30 12:56:16.327	2026-11-30 12:56:16.327	\N
336	3	112	112	121	4	2026-11-30 12:56:16.34	\N	\N	\N	\N	2026-11-30 12:56:16.341	2026-11-30 12:56:16.341	\N
337	1	113	113	122	2	2026-11-30 12:56:16.365	\N	\N	\N	\N	2026-11-30 12:56:16.366	2026-11-30 12:56:16.366	\N
338	2	113	113	122	4	2026-11-30 12:56:16.372	\N	\N	\N	\N	2026-11-30 12:56:16.373	2026-11-30 12:56:16.373	\N
339	3	113	113	122	4	2026-11-30 12:56:16.387	\N	\N	\N	\N	2026-11-30 12:56:16.388	2026-11-30 12:56:16.388	\N
340	1	114	114	123	3	2026-11-30 12:56:16.418	\N	\N	\N	\N	2026-11-30 12:56:16.419	2026-11-30 12:56:16.419	\N
341	2	114	114	123	4	2026-11-30 12:56:16.424	\N	\N	\N	\N	2026-11-30 12:56:16.425	2026-11-30 12:56:16.425	\N
342	3	114	114	123	4	2026-11-30 12:56:16.436	\N	\N	\N	\N	2026-11-30 12:56:16.438	2026-11-30 12:56:16.438	\N
343	1	115	115	124	4	2026-11-30 12:56:16.466	\N	\N	\N	\N	2026-11-30 12:56:16.468	2026-11-30 12:56:16.468	\N
344	2	115	115	124	4	2026-11-30 12:56:16.479	\N	\N	\N	\N	2026-11-30 12:56:16.48	2026-11-30 12:56:16.48	\N
345	3	115	115	124	4	2026-11-30 12:56:16.491	\N	\N	\N	\N	2026-11-30 12:56:16.492	2026-11-30 12:56:16.492	\N
346	1	116	116	125	5	2026-11-30 12:56:16.519	\N	\N	\N	\N	2026-11-30 12:56:16.52	2026-11-30 12:56:16.52	\N
347	2	116	116	125	4	2026-11-30 12:56:16.527	\N	\N	\N	\N	2026-11-30 12:56:16.528	2026-11-30 12:56:16.528	\N
348	3	116	116	125	4	2026-11-30 12:56:16.549	\N	\N	\N	\N	2026-11-30 12:56:16.55	2026-11-30 12:56:16.55	\N
349	1	117	117	126	2	2026-11-30 12:56:16.575	\N	\N	\N	\N	2026-11-30 12:56:16.576	2026-11-30 12:56:16.576	\N
350	2	117	117	126	4	2026-11-30 12:56:16.59	\N	\N	\N	\N	2026-11-30 12:56:16.591	2026-11-30 12:56:16.591	\N
351	3	117	117	126	4	2026-11-30 12:56:16.609	\N	\N	\N	\N	2026-11-30 12:56:16.611	2026-11-30 12:56:16.611	\N
352	1	118	118	127	3	2026-11-30 12:56:16.637	\N	\N	\N	\N	2026-11-30 12:56:16.638	2026-11-30 12:56:16.638	\N
353	2	118	118	127	4	2026-11-30 12:56:16.642	\N	\N	\N	\N	2026-11-30 12:56:16.644	2026-11-30 12:56:16.644	\N
354	3	118	118	127	4	2026-11-30 12:56:16.668	\N	\N	\N	\N	2026-11-30 12:56:16.67	2026-11-30 12:56:16.67	\N
355	1	119	119	128	4	2026-11-30 12:56:16.705	\N	\N	\N	\N	2026-11-30 12:56:16.706	2026-11-30 12:56:16.706	\N
356	2	119	119	128	4	2026-11-30 12:56:16.715	\N	\N	\N	\N	2026-11-30 12:56:16.716	2026-11-30 12:56:16.716	\N
357	3	119	119	128	4	2026-11-30 12:56:16.753	\N	\N	\N	\N	2026-11-30 12:56:16.754	2026-11-30 12:56:16.754	\N
358	1	120	120	129	5	2026-11-30 12:56:16.818	\N	\N	\N	\N	2026-11-30 12:56:16.819	2026-11-30 12:56:16.819	\N
359	2	120	120	129	4	2026-11-30 12:56:16.826	\N	\N	\N	\N	2026-11-30 12:56:16.828	2026-11-30 12:56:16.828	\N
360	3	120	120	129	4	2026-11-30 12:56:16.842	\N	\N	\N	\N	2026-11-30 12:56:16.843	2026-11-30 12:56:16.843	\N
361	1	121	121	130	2	2026-11-30 12:56:16.898	\N	\N	\N	\N	2026-11-30 12:56:16.9	2026-11-30 12:56:16.9	\N
362	2	121	121	130	4	2026-11-30 12:56:16.915	\N	\N	\N	\N	2026-11-30 12:56:16.917	2026-11-30 12:56:16.917	\N
363	3	121	121	130	4	2026-11-30 12:56:16.952	\N	\N	\N	\N	2026-11-30 12:56:16.954	2026-11-30 12:56:16.954	\N
364	1	122	122	131	3	2026-11-30 12:56:16.991	\N	\N	\N	\N	2026-11-30 12:56:16.992	2026-11-30 12:56:16.992	\N
365	2	122	122	131	4	2026-11-30 12:56:17.001	\N	\N	\N	\N	2026-11-30 12:56:17.002	2026-11-30 12:56:17.002	\N
366	3	122	122	131	4	2026-11-30 12:56:17.018	\N	\N	\N	\N	2026-11-30 12:56:17.02	2026-11-30 12:56:17.02	\N
367	1	123	123	132	4	2026-11-30 12:56:17.048	\N	\N	\N	\N	2026-11-30 12:56:17.05	2026-11-30 12:56:17.05	\N
368	2	123	123	132	4	2026-11-30 12:56:17.066	\N	\N	\N	\N	2026-11-30 12:56:17.068	2026-11-30 12:56:17.068	\N
369	3	123	123	132	4	2026-11-30 12:56:17.086	\N	\N	\N	\N	2026-11-30 12:56:17.087	2026-11-30 12:56:17.087	\N
370	1	124	124	133	5	2026-11-30 12:56:17.123	\N	\N	\N	\N	2026-11-30 12:56:17.125	2026-11-30 12:56:17.125	\N
371	2	124	124	133	4	2026-11-30 12:56:17.134	\N	\N	\N	\N	2026-11-30 12:56:17.136	2026-11-30 12:56:17.136	\N
372	3	124	124	133	4	2026-11-30 12:56:17.154	\N	\N	\N	\N	2026-11-30 12:56:17.155	2026-11-30 12:56:17.155	\N
373	1	125	125	134	2	2026-11-30 12:56:17.187	\N	\N	\N	\N	2026-11-30 12:56:17.189	2026-11-30 12:56:17.189	\N
374	2	125	125	134	4	2026-11-30 12:56:17.197	\N	\N	\N	\N	2026-11-30 12:56:17.199	2026-11-30 12:56:17.199	\N
375	3	125	125	134	4	2026-11-30 12:56:17.216	\N	\N	\N	\N	2026-11-30 12:56:17.217	2026-11-30 12:56:17.217	\N
376	1	126	126	135	3	2026-11-30 12:56:17.247	\N	\N	\N	\N	2026-11-30 12:56:17.248	2026-11-30 12:56:17.248	\N
377	2	126	126	135	4	2026-11-30 12:56:17.265	\N	\N	\N	\N	2026-11-30 12:56:17.267	2026-11-30 12:56:17.267	\N
378	3	126	126	135	4	2026-11-30 12:56:17.283	\N	\N	\N	\N	2026-11-30 12:56:17.284	2026-11-30 12:56:17.284	\N
379	1	127	127	136	4	2026-11-30 12:56:17.307	\N	\N	\N	\N	2026-11-30 12:56:17.308	2026-11-30 12:56:17.308	\N
380	2	127	127	136	4	2026-11-30 12:56:17.312	\N	\N	\N	\N	2026-11-30 12:56:17.314	2026-11-30 12:56:17.314	\N
381	3	127	127	136	4	2026-11-30 12:56:17.334	\N	\N	\N	\N	2026-11-30 12:56:17.335	2026-11-30 12:56:17.335	\N
382	1	128	128	137	5	2026-11-30 12:56:17.357	\N	\N	\N	\N	2026-11-30 12:56:17.358	2026-11-30 12:56:17.358	\N
383	2	128	128	137	4	2026-11-30 12:56:17.362	\N	\N	\N	\N	2026-11-30 12:56:17.363	2026-11-30 12:56:17.363	\N
384	3	128	128	137	4	2026-11-30 12:56:17.373	\N	\N	\N	\N	2026-11-30 12:56:17.374	2026-11-30 12:56:17.374	\N
385	1	129	129	138	2	2026-11-30 12:56:17.403	\N	\N	\N	\N	2026-11-30 12:56:17.404	2026-11-30 12:56:17.404	\N
386	2	129	129	138	4	2026-11-30 12:56:17.412	\N	\N	\N	\N	2026-11-30 12:56:17.413	2026-11-30 12:56:17.413	\N
387	3	129	129	138	4	2026-11-30 12:56:17.421	\N	\N	\N	\N	2026-11-30 12:56:17.422	2026-11-30 12:56:17.422	\N
388	1	130	130	139	3	2026-11-30 12:56:17.444	\N	\N	\N	\N	2026-11-30 12:56:17.445	2026-11-30 12:56:17.445	\N
389	2	130	130	139	4	2026-11-30 12:56:17.451	\N	\N	\N	\N	2026-11-30 12:56:17.452	2026-11-30 12:56:17.452	\N
390	3	130	130	139	4	2026-11-30 12:56:17.469	\N	\N	\N	\N	2026-11-30 12:56:17.471	2026-11-30 12:56:17.471	\N
391	1	131	131	140	4	2026-11-30 12:56:17.509	\N	\N	\N	\N	2026-11-30 12:56:17.51	2026-11-30 12:56:17.51	\N
392	2	131	131	140	4	2026-11-30 12:56:17.517	\N	\N	\N	\N	2026-11-30 12:56:17.519	2026-11-30 12:56:17.519	\N
393	3	131	131	140	4	2026-11-30 12:56:17.541	\N	\N	\N	\N	2026-11-30 12:56:17.542	2026-11-30 12:56:17.542	\N
394	1	132	132	141	5	2026-11-30 12:56:17.57	\N	\N	\N	\N	2026-11-30 12:56:17.571	2026-11-30 12:56:17.571	\N
395	2	132	132	141	4	2026-11-30 12:56:17.575	\N	\N	\N	\N	2026-11-30 12:56:17.577	2026-11-30 12:56:17.577	\N
396	3	132	132	141	4	2026-11-30 12:56:17.588	\N	\N	\N	\N	2026-11-30 12:56:17.59	2026-11-30 12:56:17.59	\N
397	1	133	133	142	2	2026-11-30 12:56:17.625	\N	\N	\N	\N	2026-11-30 12:56:17.626	2026-11-30 12:56:17.626	\N
398	2	133	133	142	4	2026-11-30 12:56:17.633	\N	\N	\N	\N	2026-11-30 12:56:17.634	2026-11-30 12:56:17.634	\N
399	3	133	133	142	4	2026-11-30 12:56:17.646	\N	\N	\N	\N	2026-11-30 12:56:17.647	2026-11-30 12:56:17.647	\N
400	1	134	134	143	3	2026-11-30 12:56:17.676	\N	\N	\N	\N	2026-11-30 12:56:17.678	2026-11-30 12:56:17.678	\N
401	2	134	134	143	4	2026-11-30 12:56:17.685	\N	\N	\N	\N	2026-11-30 12:56:17.686	2026-11-30 12:56:17.686	\N
402	3	134	134	143	4	2026-11-30 12:56:17.7	\N	\N	\N	\N	2026-11-30 12:56:17.701	2026-11-30 12:56:17.701	\N
403	4	1	1	10	1	\N	\N	\N	\N	\N	2026-11-30 12:56:19.785	2026-11-30 12:56:19.785	\N
404	4	2	2	11	3	2026-11-30 12:56:19.794	\N	\N	\N	\N	2026-11-30 12:56:19.795	2026-11-30 12:56:19.795	\N
405	4	3	3	12	2	2026-11-30 12:56:19.806	\N	\N	\N	\N	2026-11-30 12:56:19.807	2026-11-30 12:56:19.807	\N
406	4	4	4	13	2	2026-11-30 12:56:19.815	\N	\N	\N	\N	2026-11-30 12:56:19.816	2026-11-30 12:56:19.816	\N
407	4	5	5	14	2	2026-11-30 12:56:19.831	\N	\N	\N	\N	2026-11-30 12:56:19.832	2026-11-30 12:56:19.832	\N
408	4	6	6	15	1	\N	\N	\N	\N	\N	2026-11-30 12:56:19.839	2026-11-30 12:56:19.839	\N
409	4	7	7	16	3	2026-11-30 12:56:19.845	\N	\N	\N	\N	2026-11-30 12:56:19.847	2026-11-30 12:56:19.847	\N
410	4	8	8	17	2	2026-11-30 12:56:19.855	\N	\N	\N	\N	2026-11-30 12:56:19.856	2026-11-30 12:56:19.856	\N
411	4	9	9	18	2	2026-11-30 12:56:19.862	\N	\N	\N	\N	2026-11-30 12:56:19.864	2026-11-30 12:56:19.864	\N
412	4	10	10	19	2	2026-11-30 12:56:19.877	\N	\N	\N	\N	2026-11-30 12:56:19.878	2026-11-30 12:56:19.878	\N
413	4	11	11	20	1	\N	\N	\N	\N	\N	2026-11-30 12:56:19.886	2026-11-30 12:56:19.886	\N
414	4	12	12	21	3	2026-11-30 12:56:19.891	\N	\N	\N	\N	2026-11-30 12:56:19.892	2026-11-30 12:56:19.892	\N
415	4	13	13	22	2	2026-11-30 12:56:19.898	\N	\N	\N	\N	2026-11-30 12:56:19.9	2026-11-30 12:56:19.9	\N
416	4	14	14	23	2	2026-11-30 12:56:19.909	\N	\N	\N	\N	2026-11-30 12:56:19.91	2026-11-30 12:56:19.91	\N
417	4	15	15	24	2	2026-11-30 12:56:19.917	\N	\N	\N	\N	2026-11-30 12:56:19.918	2026-11-30 12:56:19.918	\N
418	4	16	16	25	1	\N	\N	\N	\N	\N	2026-11-30 12:56:19.926	2026-11-30 12:56:19.926	\N
419	4	17	17	26	3	2026-11-30 12:56:19.936	\N	\N	\N	\N	2026-11-30 12:56:19.938	2026-11-30 12:56:19.938	\N
420	4	18	18	27	2	2026-11-30 12:56:19.949	\N	\N	\N	\N	2026-11-30 12:56:19.95	2026-11-30 12:56:19.95	\N
421	4	19	19	28	2	2026-11-30 12:56:19.959	\N	\N	\N	\N	2026-11-30 12:56:19.96	2026-11-30 12:56:19.96	\N
422	4	20	20	29	2	2026-11-30 12:56:19.97	\N	\N	\N	\N	2026-11-30 12:56:19.971	2026-11-30 12:56:19.971	\N
423	4	21	21	30	1	\N	\N	\N	\N	\N	2026-11-30 12:56:19.979	2026-11-30 12:56:19.979	\N
424	4	22	22	31	3	2026-11-30 12:56:19.986	\N	\N	\N	\N	2026-11-30 12:56:19.987	2026-11-30 12:56:19.987	\N
425	4	23	23	32	2	2026-11-30 12:56:19.993	\N	\N	\N	\N	2026-11-30 12:56:19.994	2026-11-30 12:56:19.994	\N
426	4	24	24	33	2	2026-11-30 12:56:20.005	\N	\N	\N	\N	2026-11-30 12:56:20.007	2026-11-30 12:56:20.007	\N
427	4	25	25	34	2	2026-11-30 12:56:20.017	\N	\N	\N	\N	2026-11-30 12:56:20.018	2026-11-30 12:56:20.018	\N
428	4	26	26	35	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.031	2026-11-30 12:56:20.031	\N
429	4	27	27	36	3	2026-11-30 12:56:20.044	\N	\N	\N	\N	2026-11-30 12:56:20.046	2026-11-30 12:56:20.046	\N
430	4	28	28	37	2	2026-11-30 12:56:20.052	\N	\N	\N	\N	2026-11-30 12:56:20.053	2026-11-30 12:56:20.053	\N
431	4	29	29	38	2	2026-11-30 12:56:20.058	\N	\N	\N	\N	2026-11-30 12:56:20.06	2026-11-30 12:56:20.06	\N
432	4	30	30	39	2	2026-11-30 12:56:20.069	\N	\N	\N	\N	2026-11-30 12:56:20.071	2026-11-30 12:56:20.071	\N
433	4	31	31	40	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.083	2026-11-30 12:56:20.083	\N
434	4	32	32	41	3	2026-11-30 12:56:20.092	\N	\N	\N	\N	2026-11-30 12:56:20.093	2026-11-30 12:56:20.093	\N
435	4	33	33	42	2	2026-11-30 12:56:20.103	\N	\N	\N	\N	2026-11-30 12:56:20.104	2026-11-30 12:56:20.104	\N
436	4	34	34	43	2	2026-11-30 12:56:20.112	\N	\N	\N	\N	2026-11-30 12:56:20.114	2026-11-30 12:56:20.114	\N
437	4	35	35	44	2	2026-11-30 12:56:20.123	\N	\N	\N	\N	2026-11-30 12:56:20.124	2026-11-30 12:56:20.124	\N
438	4	36	36	45	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.141	2026-11-30 12:56:20.141	\N
439	4	37	37	46	3	2026-11-30 12:56:20.155	\N	\N	\N	\N	2026-11-30 12:56:20.156	2026-11-30 12:56:20.156	\N
440	4	38	38	47	2	2026-11-30 12:56:20.166	\N	\N	\N	\N	2026-11-30 12:56:20.167	2026-11-30 12:56:20.167	\N
441	4	39	39	48	2	2026-11-30 12:56:20.175	\N	\N	\N	\N	2026-11-30 12:56:20.176	2026-11-30 12:56:20.176	\N
442	4	40	40	49	2	2026-11-30 12:56:20.182	\N	\N	\N	\N	2026-11-30 12:56:20.183	2026-11-30 12:56:20.183	\N
443	4	41	41	50	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.19	2026-11-30 12:56:20.19	\N
444	4	42	42	51	3	2026-11-30 12:56:20.197	\N	\N	\N	\N	2026-11-30 12:56:20.199	2026-11-30 12:56:20.199	\N
445	4	43	43	52	2	2026-11-30 12:56:20.206	\N	\N	\N	\N	2026-11-30 12:56:20.208	2026-11-30 12:56:20.208	\N
446	4	44	44	53	2	2026-11-30 12:56:20.214	\N	\N	\N	\N	2026-11-30 12:56:20.215	2026-11-30 12:56:20.215	\N
447	4	45	45	54	2	2026-11-30 12:56:20.219	\N	\N	\N	\N	2026-11-30 12:56:20.22	2026-11-30 12:56:20.22	\N
448	4	46	46	55	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.226	2026-11-30 12:56:20.226	\N
449	4	47	47	56	3	2026-11-30 12:56:20.233	\N	\N	\N	\N	2026-11-30 12:56:20.234	2026-11-30 12:56:20.234	\N
450	4	48	48	57	2	2026-11-30 12:56:20.239	\N	\N	\N	\N	2026-11-30 12:56:20.241	2026-11-30 12:56:20.241	\N
451	4	49	49	58	2	2026-11-30 12:56:20.245	\N	\N	\N	\N	2026-11-30 12:56:20.246	2026-11-30 12:56:20.246	\N
452	4	50	50	59	2	2026-11-30 12:56:20.251	\N	\N	\N	\N	2026-11-30 12:56:20.253	2026-11-30 12:56:20.253	\N
453	4	51	51	60	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.258	2026-11-30 12:56:20.258	\N
454	4	52	52	61	3	2026-11-30 12:56:20.265	\N	\N	\N	\N	2026-11-30 12:56:20.267	2026-11-30 12:56:20.267	\N
455	4	53	53	62	2	2026-11-30 12:56:20.274	\N	\N	\N	\N	2026-11-30 12:56:20.275	2026-11-30 12:56:20.275	\N
456	4	54	54	63	2	2026-11-30 12:56:20.28	\N	\N	\N	\N	2026-11-30 12:56:20.281	2026-11-30 12:56:20.281	\N
457	4	55	55	64	2	2026-11-30 12:56:20.286	\N	\N	\N	\N	2026-11-30 12:56:20.287	2026-11-30 12:56:20.287	\N
458	4	56	56	65	1	\N	\N	\N	\N	\N	2026-11-30 12:56:20.299	2026-11-30 12:56:20.299	\N
459	4	57	57	66	3	2026-11-30 12:56:20.305	\N	\N	\N	\N	2026-11-30 12:56:20.307	2026-11-30 12:56:20.307	\N
460	4	58	58	67	2	2026-11-30 12:56:20.312	\N	\N	\N	\N	2026-11-30 12:56:20.313	2026-11-30 12:56:20.313	\N
461	4	59	59	68	2	2026-11-30 12:56:20.319	\N	\N	\N	\N	2026-11-30 12:56:20.32	2026-11-30 12:56:20.32	\N
462	4	60	60	69	2	2026-11-30 12:56:20.325	\N	\N	\N	\N	2026-11-30 12:56:20.326	2026-11-30 12:56:20.326	\N
463	6	21	21	30	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.35	2026-11-30 12:56:20.35	\N
464	6	22	22	31	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.357	2026-11-30 12:56:20.357	\N
465	6	23	23	32	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.365	2026-11-30 12:56:20.365	\N
466	6	24	24	33	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.371	2026-11-30 12:56:20.371	\N
467	6	25	25	34	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.376	2026-11-30 12:56:20.376	\N
468	6	26	26	35	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.381	2026-11-30 12:56:20.381	\N
469	6	27	27	36	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.387	2026-11-30 12:56:20.387	\N
470	6	28	28	37	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.392	2026-11-30 12:56:20.392	\N
471	6	29	29	38	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.402	2026-11-30 12:56:20.402	\N
472	6	30	30	39	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.414	2026-11-30 12:56:20.414	\N
473	6	31	31	40	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.421	2026-11-30 12:56:20.421	\N
474	6	32	32	41	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.427	2026-11-30 12:56:20.427	\N
475	6	33	33	42	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.435	2026-11-30 12:56:20.435	\N
476	6	34	34	43	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.442	2026-11-30 12:56:20.442	\N
477	6	35	35	44	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.449	2026-11-30 12:56:20.449	\N
478	6	36	36	45	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.454	2026-11-30 12:56:20.454	\N
479	6	37	37	46	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.46	2026-11-30 12:56:20.46	\N
480	6	38	38	47	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.468	2026-11-30 12:56:20.468	\N
481	6	39	39	48	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.476	2026-11-30 12:56:20.476	\N
482	6	40	40	49	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.482	2026-11-30 12:56:20.482	\N
483	6	41	41	50	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.487	2026-11-30 12:56:20.487	\N
484	6	42	42	51	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.493	2026-11-30 12:56:20.493	\N
485	6	43	43	52	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.5	2026-11-30 12:56:20.5	\N
486	6	44	44	53	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.507	2026-11-30 12:56:20.507	\N
487	6	45	45	54	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.514	2026-11-30 12:56:20.514	\N
488	6	46	46	55	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.518	2026-11-30 12:56:20.518	\N
489	6	47	47	56	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.525	2026-11-30 12:56:20.525	\N
490	6	48	48	57	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.535	2026-11-30 12:56:20.535	\N
491	6	49	49	58	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.544	2026-11-30 12:56:20.544	\N
492	6	50	50	59	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.55	2026-11-30 12:56:20.55	\N
493	6	51	51	60	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.555	2026-11-30 12:56:20.555	\N
494	6	52	52	61	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.561	2026-11-30 12:56:20.561	\N
495	6	53	53	62	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.568	2026-11-30 12:56:20.568	\N
496	6	54	54	63	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.576	2026-11-30 12:56:20.576	\N
497	6	55	55	64	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.583	2026-11-30 12:56:20.583	\N
498	6	56	56	65	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.59	2026-11-30 12:56:20.59	\N
499	6	57	57	66	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.597	2026-11-30 12:56:20.597	\N
500	6	58	58	67	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.607	2026-11-30 12:56:20.607	\N
501	6	59	59	68	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.617	2026-11-30 12:56:20.617	\N
502	6	60	60	69	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.627	2026-11-30 12:56:20.627	\N
503	6	61	61	70	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.633	2026-11-30 12:56:20.633	\N
504	6	62	62	71	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.639	2026-11-30 12:56:20.639	\N
505	6	63	63	72	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.645	2026-11-30 12:56:20.645	\N
506	6	64	64	73	5	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.653	2026-11-30 12:56:20.653	\N
507	6	65	65	74	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.659	2026-11-30 12:56:20.659	\N
508	6	66	66	75	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.668	2026-11-30 12:56:20.668	\N
509	6	67	67	76	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.675	2026-11-30 12:56:20.675	\N
510	6	68	68	77	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.682	2026-11-30 12:56:20.682	\N
511	6	69	69	78	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.688	2026-11-30 12:56:20.688	\N
512	6	70	70	79	4	2026-11-20 12:56:20.336	\N	\N	\N	\N	2026-11-30 12:56:20.699	2026-11-30 12:56:20.699	\N
513	7	1	1	10	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.751	2026-11-30 12:56:20.751	\N
514	7	2	2	11	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.77	2026-11-30 12:56:20.77	\N
515	7	4	4	12	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.782	2026-11-30 12:56:20.782	\N
516	7	5	5	13	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.793	2026-11-30 12:56:20.793	\N
517	7	7	7	14	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.816	2026-11-30 12:56:20.816	\N
518	7	8	8	15	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.836	2026-11-30 12:56:20.836	\N
519	7	10	10	16	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.849	2026-11-30 12:56:20.849	\N
520	7	11	11	17	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.861	2026-11-30 12:56:20.861	\N
521	7	13	13	18	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.881	2026-11-30 12:56:20.881	\N
522	7	14	14	19	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.897	2026-11-30 12:56:20.897	\N
523	7	16	16	20	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.912	2026-11-30 12:56:20.912	\N
524	7	17	17	21	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.925	2026-11-30 12:56:20.925	\N
525	7	19	19	22	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.948	2026-11-30 12:56:20.948	\N
526	7	20	20	23	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.976	2026-11-30 12:56:20.976	\N
527	7	22	22	24	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:20.995	2026-11-30 12:56:20.995	\N
528	7	23	23	25	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.024	2026-11-30 12:56:21.024	\N
529	7	25	25	26	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.05	2026-11-30 12:56:21.05	\N
530	7	26	26	27	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.065	2026-11-30 12:56:21.065	\N
531	7	28	28	28	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.09	2026-11-30 12:56:21.09	\N
532	7	29	29	29	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.111	2026-11-30 12:56:21.111	\N
533	7	31	31	30	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.126	2026-11-30 12:56:21.126	\N
534	7	32	32	31	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.15	2026-11-30 12:56:21.15	\N
535	7	34	34	32	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.174	2026-11-30 12:56:21.174	\N
536	7	35	35	33	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.19	2026-11-30 12:56:21.19	\N
537	7	37	37	34	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.218	2026-11-30 12:56:21.218	\N
538	7	38	38	35	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.239	2026-11-30 12:56:21.239	\N
539	7	40	40	36	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.253	2026-11-30 12:56:21.253	\N
540	7	41	41	37	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.27	2026-11-30 12:56:21.27	\N
541	7	43	43	38	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.283	2026-11-30 12:56:21.283	\N
542	7	44	44	39	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.302	2026-11-30 12:56:21.302	\N
543	7	46	46	40	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.317	2026-11-30 12:56:21.317	\N
544	7	47	47	41	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.33	2026-11-30 12:56:21.33	\N
545	7	49	49	42	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.353	2026-11-30 12:56:21.353	\N
546	7	50	50	43	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.37	2026-11-30 12:56:21.37	\N
547	7	52	52	44	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.382	2026-11-30 12:56:21.382	\N
548	7	53	53	45	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.394	2026-11-30 12:56:21.394	\N
549	7	55	55	46	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.407	2026-11-30 12:56:21.407	\N
550	7	56	56	47	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.421	2026-11-30 12:56:21.421	\N
551	7	58	58	48	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.437	2026-11-30 12:56:21.437	\N
552	7	59	59	49	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.449	2026-11-30 12:56:21.449	\N
553	7	61	61	50	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.466	2026-11-30 12:56:21.466	\N
554	7	62	62	51	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.482	2026-11-30 12:56:21.482	\N
555	7	64	64	52	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.495	2026-11-30 12:56:21.495	\N
556	7	65	65	53	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.508	2026-11-30 12:56:21.508	\N
557	7	67	67	54	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.524	2026-11-30 12:56:21.524	\N
558	7	68	68	55	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.545	2026-11-30 12:56:21.545	\N
559	7	70	70	56	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.562	2026-11-30 12:56:21.562	\N
560	7	71	71	57	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.577	2026-11-30 12:56:21.577	\N
561	7	73	73	58	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.591	2026-11-30 12:56:21.591	\N
562	7	74	74	59	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.613	2026-11-30 12:56:21.613	\N
563	7	76	76	60	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.628	2026-11-30 12:56:21.628	\N
564	7	77	77	61	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.646	2026-11-30 12:56:21.646	\N
565	7	79	79	62	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.659	2026-11-30 12:56:21.659	\N
566	7	80	80	63	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.68	2026-11-30 12:56:21.68	\N
567	7	82	82	64	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.699	2026-11-30 12:56:21.699	\N
568	7	83	83	65	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.714	2026-11-30 12:56:21.714	\N
569	7	85	85	66	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.728	2026-11-30 12:56:21.728	\N
570	7	86	86	67	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.752	2026-11-30 12:56:21.752	\N
571	7	88	88	68	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.772	2026-11-30 12:56:21.772	\N
572	7	89	89	69	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.791	2026-11-30 12:56:21.791	\N
573	7	91	91	70	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.814	2026-11-30 12:56:21.814	\N
574	7	92	92	71	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.837	2026-11-30 12:56:21.837	\N
575	7	94	94	72	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.852	2026-11-30 12:56:21.852	\N
576	7	95	95	73	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.868	2026-11-30 12:56:21.868	\N
577	7	97	97	74	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.889	2026-11-30 12:56:21.889	\N
578	7	98	98	75	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.908	2026-11-30 12:56:21.908	\N
579	7	100	100	76	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.925	2026-11-30 12:56:21.925	\N
580	7	101	101	77	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.952	2026-11-30 12:56:21.952	\N
581	7	103	103	78	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.97	2026-11-30 12:56:21.97	\N
582	7	104	104	79	4	2025-05-18 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:21.982	2026-11-30 12:56:21.982	\N
583	8	1	1	10	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.029	2026-11-30 12:56:22.029	\N
584	8	3	3	11	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.063	2026-11-30 12:56:22.063	\N
585	8	4	4	12	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.084	2026-11-30 12:56:22.084	\N
586	8	6	6	13	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.103	2026-11-30 12:56:22.103	\N
587	8	7	7	14	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.116	2026-11-30 12:56:22.116	\N
588	8	9	9	15	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.136	2026-11-30 12:56:22.136	\N
589	8	10	10	16	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.16	2026-11-30 12:56:22.16	\N
590	8	12	12	17	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.183	2026-11-30 12:56:22.183	\N
591	8	13	13	18	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.202	2026-11-30 12:56:22.202	\N
592	8	15	15	19	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.228	2026-11-30 12:56:22.228	\N
593	8	16	16	20	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.245	2026-11-30 12:56:22.245	\N
594	8	18	18	21	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.259	2026-11-30 12:56:22.259	\N
595	8	19	19	22	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.283	2026-11-30 12:56:22.283	\N
596	8	21	21	23	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.302	2026-11-30 12:56:22.302	\N
597	8	22	22	24	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.315	2026-11-30 12:56:22.315	\N
598	8	24	24	25	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.328	2026-11-30 12:56:22.328	\N
599	8	25	25	26	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.349	2026-11-30 12:56:22.349	\N
600	8	27	27	27	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.368	2026-11-30 12:56:22.368	\N
601	8	28	28	28	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.383	2026-11-30 12:56:22.383	\N
602	8	30	30	29	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.395	2026-11-30 12:56:22.395	\N
603	8	31	31	30	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.417	2026-11-30 12:56:22.417	\N
604	8	33	33	31	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.437	2026-11-30 12:56:22.437	\N
605	8	34	34	32	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.448	2026-11-30 12:56:22.448	\N
606	8	36	36	33	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.462	2026-11-30 12:56:22.462	\N
607	8	37	37	34	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.481	2026-11-30 12:56:22.481	\N
608	8	39	39	35	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.5	2026-11-30 12:56:22.5	\N
609	8	40	40	36	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.514	2026-11-30 12:56:22.514	\N
610	8	42	42	37	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.531	2026-11-30 12:56:22.531	\N
611	8	43	43	38	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.569	2026-11-30 12:56:22.569	\N
612	8	45	45	39	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.582	2026-11-30 12:56:22.582	\N
613	8	46	46	40	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.594	2026-11-30 12:56:22.594	\N
614	8	48	48	41	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.614	2026-11-30 12:56:22.614	\N
615	8	49	49	42	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.631	2026-11-30 12:56:22.631	\N
616	8	51	51	43	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.645	2026-11-30 12:56:22.645	\N
617	8	52	52	44	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.656	2026-11-30 12:56:22.656	\N
618	8	54	54	45	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.675	2026-11-30 12:56:22.675	\N
619	8	55	55	46	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.692	2026-11-30 12:56:22.692	\N
620	8	57	57	47	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.708	2026-11-30 12:56:22.708	\N
621	8	58	58	48	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.721	2026-11-30 12:56:22.721	\N
622	8	60	60	49	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.734	2026-11-30 12:56:22.734	\N
623	8	61	61	50	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.754	2026-11-30 12:56:22.754	\N
624	8	63	63	51	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.77	2026-11-30 12:56:22.77	\N
625	8	64	64	52	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.784	2026-11-30 12:56:22.784	\N
626	8	66	66	53	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.809	2026-11-30 12:56:22.809	\N
627	8	67	67	54	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.836	2026-11-30 12:56:22.836	\N
628	8	69	69	55	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.853	2026-11-30 12:56:22.853	\N
629	8	70	70	56	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.875	2026-11-30 12:56:22.875	\N
630	8	72	72	57	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.899	2026-11-30 12:56:22.899	\N
631	8	73	73	58	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.911	2026-11-30 12:56:22.911	\N
632	8	75	75	59	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.925	2026-11-30 12:56:22.925	\N
633	8	76	76	60	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.948	2026-11-30 12:56:22.948	\N
634	8	78	78	61	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.964	2026-11-30 12:56:22.964	\N
635	8	79	79	62	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.977	2026-11-30 12:56:22.977	\N
636	8	81	81	63	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.987	2026-11-30 12:56:22.987	\N
637	8	82	82	64	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:22.999	2026-11-30 12:56:22.999	\N
638	8	84	84	65	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.02	2026-11-30 12:56:23.02	\N
639	8	85	85	66	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.04	2026-11-30 12:56:23.04	\N
640	8	87	87	67	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.055	2026-11-30 12:56:23.055	\N
641	8	88	88	68	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.068	2026-11-30 12:56:23.068	\N
642	8	90	90	69	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.092	2026-11-30 12:56:23.092	\N
643	8	91	91	70	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.107	2026-11-30 12:56:23.107	\N
644	8	93	93	71	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.12	2026-11-30 12:56:23.12	\N
645	8	94	94	72	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.133	2026-11-30 12:56:23.133	\N
646	8	96	96	73	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.155	2026-11-30 12:56:23.155	\N
647	8	97	97	74	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.174	2026-11-30 12:56:23.174	\N
648	8	99	99	75	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.186	2026-11-30 12:56:23.186	\N
649	8	100	100	76	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.198	2026-11-30 12:56:23.198	\N
650	8	102	102	77	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.218	2026-11-30 12:56:23.218	\N
651	8	103	103	78	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.237	2026-11-30 12:56:23.237	\N
652	8	105	105	79	4	2025-07-13 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.253	2026-11-30 12:56:23.253	\N
653	9	2	2	10	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.281	2026-11-30 12:56:23.281	\N
654	9	3	3	11	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.298	2026-11-30 12:56:23.298	\N
655	9	5	5	12	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.312	2026-11-30 12:56:23.312	\N
656	9	6	6	13	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.325	2026-11-30 12:56:23.325	\N
657	9	8	8	14	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.351	2026-11-30 12:56:23.351	\N
658	9	9	9	15	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.371	2026-11-30 12:56:23.371	\N
659	9	11	11	16	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.386	2026-11-30 12:56:23.386	\N
660	9	12	12	17	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.401	2026-11-30 12:56:23.401	\N
661	9	14	14	18	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.426	2026-11-30 12:56:23.426	\N
662	9	15	15	19	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.448	2026-11-30 12:56:23.448	\N
663	9	17	17	20	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.464	2026-11-30 12:56:23.464	\N
664	9	18	18	21	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.488	2026-11-30 12:56:23.488	\N
665	9	20	20	22	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.505	2026-11-30 12:56:23.505	\N
666	9	21	21	23	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.52	2026-11-30 12:56:23.52	\N
667	9	23	23	24	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.535	2026-11-30 12:56:23.535	\N
668	9	24	24	25	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.548	2026-11-30 12:56:23.548	\N
669	9	26	26	26	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.563	2026-11-30 12:56:23.563	\N
670	9	27	27	27	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.574	2026-11-30 12:56:23.574	\N
671	9	29	29	28	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.587	2026-11-30 12:56:23.587	\N
672	9	30	30	29	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.603	2026-11-30 12:56:23.603	\N
673	9	32	32	30	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.618	2026-11-30 12:56:23.618	\N
674	9	33	33	31	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.63	2026-11-30 12:56:23.63	\N
675	9	35	35	32	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.645	2026-11-30 12:56:23.645	\N
676	9	36	36	33	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.662	2026-11-30 12:56:23.662	\N
677	9	38	38	34	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.682	2026-11-30 12:56:23.682	\N
678	9	39	39	35	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.698	2026-11-30 12:56:23.698	\N
679	9	41	41	36	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.713	2026-11-30 12:56:23.713	\N
680	9	42	42	37	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.734	2026-11-30 12:56:23.734	\N
681	9	44	44	38	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.755	2026-11-30 12:56:23.755	\N
682	9	45	45	39	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.771	2026-11-30 12:56:23.771	\N
683	9	47	47	40	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.785	2026-11-30 12:56:23.785	\N
684	9	48	48	41	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.811	2026-11-30 12:56:23.811	\N
685	9	50	50	42	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.827	2026-11-30 12:56:23.827	\N
686	9	51	51	43	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.843	2026-11-30 12:56:23.843	\N
687	9	53	53	44	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.863	2026-11-30 12:56:23.863	\N
688	9	54	54	45	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.898	2026-11-30 12:56:23.898	\N
689	9	56	56	46	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.916	2026-11-30 12:56:23.916	\N
690	9	57	57	47	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.941	2026-11-30 12:56:23.941	\N
691	9	59	59	48	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.957	2026-11-30 12:56:23.957	\N
692	9	60	60	49	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.969	2026-11-30 12:56:23.969	\N
693	9	62	62	50	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:23.984	2026-11-30 12:56:23.984	\N
694	9	63	63	51	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.01	2026-11-30 12:56:24.01	\N
695	9	65	65	52	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.038	2026-11-30 12:56:24.038	\N
696	9	66	66	53	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.063	2026-11-30 12:56:24.063	\N
697	9	68	68	54	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.084	2026-11-30 12:56:24.084	\N
698	9	69	69	55	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.099	2026-11-30 12:56:24.099	\N
699	9	71	71	56	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.115	2026-11-30 12:56:24.115	\N
700	9	72	72	57	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.16	2026-11-30 12:56:24.16	\N
701	9	74	74	58	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.177	2026-11-30 12:56:24.177	\N
702	9	75	75	59	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.195	2026-11-30 12:56:24.195	\N
703	9	77	77	60	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.216	2026-11-30 12:56:24.216	\N
704	9	78	78	61	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.23	2026-11-30 12:56:24.23	\N
705	9	80	80	62	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.243	2026-11-30 12:56:24.243	\N
706	9	81	81	63	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.254	2026-11-30 12:56:24.254	\N
707	9	83	83	64	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.281	2026-11-30 12:56:24.281	\N
708	9	84	84	65	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.295	2026-11-30 12:56:24.295	\N
709	9	86	86	66	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.31	2026-11-30 12:56:24.31	\N
710	9	87	87	67	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.323	2026-11-30 12:56:24.323	\N
711	9	89	89	68	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.351	2026-11-30 12:56:24.351	\N
712	9	90	90	69	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.363	2026-11-30 12:56:24.363	\N
713	9	92	92	70	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.372	2026-11-30 12:56:24.372	\N
714	9	93	93	71	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.384	2026-11-30 12:56:24.384	\N
715	9	95	95	72	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.418	2026-11-30 12:56:24.418	\N
716	9	96	96	73	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.438	2026-11-30 12:56:24.438	\N
717	9	98	98	74	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.466	2026-11-30 12:56:24.466	\N
718	9	99	99	75	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.511	2026-11-30 12:56:24.511	\N
719	9	101	101	76	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.539	2026-11-30 12:56:24.539	\N
720	9	102	102	77	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.571	2026-11-30 12:56:24.571	\N
721	9	104	104	78	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.61	2026-11-30 12:56:24.61	\N
722	9	105	105	79	4	2025-09-21 00:00:00	\N	\N	\N	\N	2026-11-30 12:56:24.643	2026-11-30 12:56:24.643	\N
\.


--
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_log (id, actor_id, action, object_type, object_id, before, after, reason, ip, user_agent, created_at) FROM stdin;
1	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.01
2	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.013
3	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.04
4	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.04
5	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.106
6	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.116
7	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.131
8	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.148
9	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.162
10	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.331
11	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.403
12	5	stage.create	stage	10	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 12:57:10.644
13	5	stage.status.change	stage	10	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 12:57:10.675
14	5	judge.assignment.create	stage	10	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 12:57:10.705
15	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.726
16	5	stage.schedule.publish	stage	10	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T12:57:10.748Z"}	\N	\N	\N	2026-11-30 12:57:10.751
17	17	application.create	application	723	\N	\N	\N	\N	\N	2026-11-30 12:57:10.818
18	17	application.update	application	723	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 12:57:10.847
19	17	application.archive	application	723	\N	\N	\N	\N	\N	2026-11-30 12:57:10.873
20	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.972
21	5	application.status_change	application	724	{"id": 724, "car_id": 2, "comment": null, "stage_id": 10, "driver_id": 2, "status_id": 2, "car_number": 901, "created_at": "2026-11-30T12:57:10.928", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T12:57:10.954", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 724, "car_id": 2, "comment": null, "stage_id": 10, "driver_id": 2, "status_id": 4, "car_number": 901, "created_at": "2026-11-30T12:57:10.928", "decided_at": "2026-11-30T12:57:10.989", "decided_by": 5, "updated_at": "2026-11-30T12:57:10.989", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 12:57:10.989
22	5	stage.status.change	stage	10	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 12:57:11.01
23	5	stage.status.change	stage	10	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 12:57:11.039
24	9	qualification.score.create	qualification_score	101	\N	{"score": 83.5, "stageId": "10", "applicationId": "724", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 12:57:11.163
25	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:11.187
26	3	stage.status.change	stage	10	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 12:57:11.386
27	3	stage.status.change	stage	10	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 12:57:11.424
28	3	stage.status.change	stage	10	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 12:57:11.485
29	3	qualification.score.revision	qualification_score	102	\N	{"score": 75, "stageId": "10", "applicationId": "724", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 12:57:11.695
30	3	stage.status.change	stage	10	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 12:57:11.768
32	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:12.366
33	1	dba.breakglass.request	emergency_access_request	1	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 12:57:12.416
34	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:12.459
35	2	dba.breakglass.approve_simulation	emergency_access_request	1	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T13:57:12.481Z", "simulation": true}	\N	\N	\N	2026-11-30 12:57:12.474
36	\N	dba.breakglass.expire	emergency_access_request	1	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 12:57:12.506
37	1	dba.backup.create	backup	1	\N	{"file": "driftcontrol_1796043432615_a2ef04cf-bf66-4493-8a3f-929c2f50ca8e.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 12:57:12.956
38	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT; Windows NT 10.0; ru-RU) WindowsPowerShell/5.1.26100.9818	2026-11-30 12:57:20.372
39	1	dba.maintenance.vacuum_analyze	maintenance_job	7	\N	{"table": "applications", "status": "SUCCESS", "operation": "VACUUM_ANALYZE"}	\N	\N	\N	2026-11-30 12:57:20.486
40	1	dba.maintenance.vacuum_analyze	maintenance_job	8	\N	{"table": "stage_results", "status": "SUCCESS", "operation": "VACUUM_ANALYZE"}	\N	\N	\N	2026-11-30 12:57:20.523
41	1	dba.backup.create	backup	2	\N	{"file": "driftcontrol_1796043440689_209c870c-b7eb-47ce-99b6-2070875428f2.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 12:57:21.208
42	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.591
107	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.224
43	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.729
44	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.738
45	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.759
46	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.774
47	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.791
48	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.805
49	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.821
50	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.837
51	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.993
52	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.193
53	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.208
54	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.227
55	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.238
56	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.266
57	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.294
58	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.319
59	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.438
60	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.598
61	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.612
62	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.627
63	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.642
64	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.677
65	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.705
66	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.741
67	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.892
68	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.045
69	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.157
70	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.182
71	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.196
72	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.211
73	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.363
74	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["stage.read", "stage.read_assigned", "stage.read_available"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.411
75	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.426
76	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.441
77	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.464
78	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.489
79	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.503
80	1	dba.backup.create	backup	3	\N	{"file": "driftcontrol_1796043443643_e3e5e2ce-033b-465f-bf6c-bf7fd4efac01.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 12:57:24.201
81	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:24.239
82	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:24.266
83	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:34.075
84	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:39.413
85	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 12:58:04.507
86	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:58:32.207
87	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:58:48.972
88	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:58:59.18
89	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:59:05.83
90	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:59:18.058
91	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:59:41.813
92	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:01.061
93	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:10.834
94	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:17.277
95	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:28.425
96	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:03:28.272
97	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:03:46.334
98	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:03:56.809
99	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:04:05.271
100	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:04:20.995
101	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:04:41.258
102	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.77
103	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.768
104	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.769
105	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.796
106	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.202
108	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.225
112	5	ticket.issue	ticket_reservation	122	{"status": "RESERVED"}	{"status": "ISSUED"}	\N	\N	\N	2026-11-30 13:17:28.659
113	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.761
114	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.789
115	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:29.046
116	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:29.316
117	5	stage.create	stage	29	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 13:17:29.838
118	5	stage.status.change	stage	29	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 13:17:29.91
119	5	judge.assignment.create	stage	29	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 13:17:29.981
120	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:30.011
121	5	stage.schedule.publish	stage	29	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T13:17:30.070Z"}	\N	\N	\N	2026-11-30 13:17:30.077
109	\N	ticket.reserve	ticket_reservation	122	\N	{"code": "DC-LMZCS5", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:17:28.396
110	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.526
111	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.56
122	17	application.create	application	726	\N	\N	\N	\N	\N	2026-11-30 13:17:30.219
123	17	application.update	application	726	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 13:17:30.263
124	17	application.archive	application	726	\N	\N	\N	\N	\N	2026-11-30 13:17:30.331
125	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:30.621
126	5	application.status_change	application	727	{"id": 727, "car_id": 1, "comment": null, "stage_id": 29, "driver_id": 1, "status_id": 2, "car_number": 900, "created_at": "2026-11-30T13:17:30.471", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T13:17:30.568", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 727, "car_id": 1, "comment": null, "stage_id": 29, "driver_id": 1, "status_id": 4, "car_number": 900, "created_at": "2026-11-30T13:17:30.471", "decided_at": "2026-11-30T13:17:30.668", "decided_by": 5, "updated_at": "2026-11-30T13:17:30.668", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 13:17:30.668
127	5	stage.status.change	stage	29	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 13:17:30.72
128	5	stage.status.change	stage	29	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 13:17:30.789
129	9	qualification.score.create	qualification_score	303	\N	{"score": 83.5, "stageId": "29", "applicationId": "727", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 13:17:31.061
130	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:31.097
131	3	stage.status.change	stage	29	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 13:17:31.48
132	3	stage.status.change	stage	29	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:17:31.577
133	3	stage.status.change	stage	29	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 13:17:31.789
134	3	qualification.score.revision	qualification_score	304	\N	{"score": 75, "stageId": "29", "applicationId": "727", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 13:17:32.292
135	3	stage.status.change	stage	29	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:17:32.467
137	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:33.973
138	1	dba.breakglass.request	emergency_access_request	2	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 13:17:34.033
139	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:34.102
140	2	dba.breakglass.approve_simulation	emergency_access_request	2	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T14:17:34.145Z", "simulation": true}	\N	\N	\N	2026-11-30 13:17:34.128
141	\N	dba.breakglass.expire	emergency_access_request	2	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 13:17:34.204
142	1	dba.backup.create	backup	4	\N	{"file": "driftcontrol_1796044654341_2cf44641-9aff-4b46-a0ee-f831407a99d8.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 13:17:35.316
143	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:01.572
144	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:18.897
145	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:35.365
146	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:44.466
147	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:59.571
148	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:19:28.824
149	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:19:33.048
150	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:19:52.38
151	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:20:09.551
152	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:20:19.25
153	1	auth.logout	user	1	\N	\N	\N	\N	\N	2026-11-30 13:20:30.309
154	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:20:34.489
155	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:20:34.928
156	17	auth.logout	user	17	\N	\N	\N	\N	\N	2026-11-30 13:21:18.357
157	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:21:22.941
158	\N	ticket.reserve	ticket_reservation	123	\N	{"code": "DC-GEZNTR", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:21:38.431
159	9	auth.logout	user	9	\N	\N	\N	\N	\N	2026-11-30 13:21:41.398
160	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:21:45.453
161	5	auth.logout	user	5	\N	\N	\N	\N	\N	2026-11-30 13:21:52.561
162	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:21:56.482
163	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:25.763
164	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:25.968
165	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:25.998
166	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.032
167	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.046
168	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.074
169	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.092
170	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.122
171	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.152
172	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.32
173	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.49
174	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.505
175	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.52
264	3	auth.logout	user	3	\N	\N	\N	\N	\N	2026-11-30 13:33:12.477
176	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.535
177	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.55
178	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.567
179	9	access.denied	permission	\N	\N	{"user": "judge", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.583
180	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.721
190	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.321
191	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.336
192	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.353
193	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.369
194	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.539
204	\N	ticket.reserve	ticket_reservation	124	\N	{"code": "DC-NRAZNK", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:23:44.366
181	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.86
182	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.872
183	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.888
184	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dba.health.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.904
185	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dba.privileges.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.918
186	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.937
187	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.965
188	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.09
189	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.261
206	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:15.725
195	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["stage.read", "stage.read_assigned", "stage.read_available"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.582
196	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.599
197	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.613
198	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["score.edit_assigned"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.629
199	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.662
200	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.69
201	1	dba.backup.create	backup	5	\N	{"file": "driftcontrol_1796045007854_cfdb9b80-3ebe-4e77-b866-6c35d8e13978.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 13:23:28.325
202	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["stage.create"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:28.368
203	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["dictionary.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:28.398
205	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:23:57.544
207	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:29
208	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:37.281
209	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:52.957
210	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:25:13.321
211	\N	ticket.reserve	ticket_reservation	246	\N	{"code": "DC-VM7WMD", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:26:06.657
212	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:19.61
213	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:37.598
214	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:50.756
215	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:59.029
216	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:27:14.752
217	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:27:35.216
218	\N	ticket.reserve	ticket_reservation	247	\N	{"code": "DC-BPS8U2", "stageId": "4", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:30:23.14
219	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.273
220	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.284
221	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.304
222	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.349
223	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.982
224	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.001
225	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.005
226	\N	ticket.reserve	ticket_reservation	248	\N	{"code": "DC-AUTX5X", "stageId": "6", "quantity": 10, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:31:45.219
227	\N	ticket.reserve	ticket_reservation	249	\N	{"code": "DC-TTU72L", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:31:45.316
228	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.388
229	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.425
230	5	ticket.issue	ticket_reservation	249	{"status": "RESERVED"}	{"status": "ISSUED"}	\N	\N	\N	2026-11-30 13:31:45.531
231	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.606
232	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.636
233	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.821
234	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:45.976
235	5	stage.create	stage	39	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 13:31:46.332
236	5	stage.status.change	stage	39	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 13:31:46.376
240	17	application.create	application	729	\N	\N	\N	\N	\N	2026-11-30 13:31:46.534
237	5	judge.assignment.create	stage	39	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 13:31:46.42
238	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:46.436
239	5	stage.schedule.publish	stage	39	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T13:31:46.454Z"}	\N	\N	\N	2026-11-30 13:31:46.457
270	\N	ticket.reserve	ticket_reservation	253	\N	{"code": "DC-JUS46R", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:36:25.956
241	17	application.update	application	729	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 13:31:46.579
242	17	application.archive	application	729	\N	\N	\N	\N	\N	2026-11-30 13:31:46.604
243	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:46.712
244	5	application.status_change	application	730	{"id": 730, "car_id": 1, "comment": null, "stage_id": 39, "driver_id": 1, "status_id": 2, "car_number": 900, "created_at": "2026-11-30T13:31:46.653", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T13:31:46.688", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 730, "car_id": 1, "comment": null, "stage_id": 39, "driver_id": 1, "status_id": 4, "car_number": 900, "created_at": "2026-11-30T13:31:46.653", "decided_at": "2026-11-30T13:31:46.727", "decided_by": 5, "updated_at": "2026-11-30T13:31:46.727", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 13:31:46.727
245	5	stage.status.change	stage	39	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 13:31:46.809
246	5	stage.status.change	stage	39	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 13:31:46.864
247	9	qualification.score.create	qualification_score	405	\N	{"score": 83.5, "stageId": "39", "applicationId": "730", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 13:31:47.065
248	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:47.099
249	3	stage.status.change	stage	39	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 13:31:47.598
250	3	stage.status.change	stage	39	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:31:47.697
251	3	stage.status.change	stage	39	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 13:31:48.148
252	3	qualification.score.revision	qualification_score	406	\N	{"score": 75, "stageId": "39", "applicationId": "730", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 13:31:48.633
253	3	stage.status.change	stage	39	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:31:48.748
255	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:49.472
256	1	dba.breakglass.request	emergency_access_request	3	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 13:31:49.507
257	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:49.598
258	2	dba.breakglass.approve_simulation	emergency_access_request	3	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T14:31:49.645Z", "simulation": true}	\N	\N	\N	2026-11-30 13:31:49.629
259	\N	dba.breakglass.expire	emergency_access_request	3	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 13:31:49.682
260	1	dba.backup.create	backup	6	\N	{"file": "driftcontrol_1796045509793_d1c2c001-7e0d-4643-a54b-b82fb0b7fd79.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 13:31:50.386
263	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:04.926
268	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:50.21
261	\N	ticket.reserve	ticket_reservation	250	\N	{"code": "DC-755FCD", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:32:02.902
262	\N	ticket.reserve	ticket_reservation	251	\N	{"code": "DC-HMZ75M", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:32:49.651
265	\N	ticket.reserve	ticket_reservation	252	\N	{"code": "DC-K5LWBQ", "stageId": "4", "quantity": 188, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:33:25.194
266	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:25.91
269	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:34:07.701
267	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:40.837
271	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.07
272	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.076
274	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.079
273	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.079
275	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.185
276	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.186
277	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.187
278	\N	ticket.reserve	ticket_reservation	254	\N	{"code": "DC-JE9DBC", "stageId": "6", "quantity": 10, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:39:38.332
279	\N	ticket.reserve	ticket_reservation	255	\N	{"code": "DC-BTCBJ6", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:39:38.393
280	\N	ticket.reserve	ticket_reservation	256	\N	{"code": "DC-PRW6WS", "stageId": "6", "quantity": 1, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:39:38.545
281	\N	ticket.cancel.guest	ticket_reservation	256	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:39:38.582
282	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.659
283	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.686
284	5	ticket.issue	ticket_reservation	255	{"status": "RESERVED"}	{"status": "ISSUED"}	\N	\N	\N	2026-11-30 13:39:38.759
285	5	ticket.return	ticket_reservation	255	{"status": "ISSUED"}	{"status": "RETURNED"}	\N	\N	\N	2026-11-30 13:39:38.892
286	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.976
287	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.987
288	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:39.176
289	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:39.283
290	5	stage.create	stage	40	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 13:39:39.535
291	5	stage.status.change	stage	40	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 13:39:39.564
292	5	judge.assignment.create	stage	40	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 13:39:39.597
293	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:39.616
294	5	stage.schedule.publish	stage	40	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T13:39:39.630Z"}	\N	\N	\N	2026-11-30 13:39:39.635
295	17	application.create	application	732	\N	\N	\N	\N	\N	2026-11-30 13:39:39.741
296	17	application.update	application	732	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 13:39:39.784
297	17	application.archive	application	732	\N	\N	\N	\N	\N	2026-11-30 13:39:39.815
298	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:39.953
299	5	application.status_change	application	733	{"id": 733, "car_id": 1, "comment": null, "stage_id": 40, "driver_id": 1, "status_id": 2, "car_number": 900, "created_at": "2026-11-30T13:39:39.892", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T13:39:39.925", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 733, "car_id": 1, "comment": null, "stage_id": 40, "driver_id": 1, "status_id": 4, "car_number": 900, "created_at": "2026-11-30T13:39:39.892", "decided_at": "2026-11-30T13:39:39.972", "decided_by": 5, "updated_at": "2026-11-30T13:39:39.972", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 13:39:39.972
300	5	stage.status.change	stage	40	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 13:39:40.017
301	5	stage.status.change	stage	40	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 13:39:40.058
302	9	qualification.score.create	qualification_score	407	\N	{"score": 83.5, "stageId": "40", "applicationId": "733", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 13:39:40.244
303	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:40.287
304	3	stage.status.change	stage	40	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 13:39:40.59
305	3	stage.status.change	stage	40	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:39:40.64
306	3	stage.status.change	stage	40	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 13:39:40.749
307	3	qualification.score.revision	qualification_score	408	\N	{"score": 75, "stageId": "40", "applicationId": "733", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 13:39:40.964
308	3	stage.status.change	stage	40	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:39:41.032
310	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:41.811
311	1	dba.breakglass.request	emergency_access_request	4	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 13:39:41.856
384	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.221
312	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:41.901
313	2	dba.breakglass.approve_simulation	emergency_access_request	4	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T14:39:41.924Z", "simulation": true}	\N	\N	\N	2026-11-30 13:39:41.918
314	\N	dba.breakglass.expire	emergency_access_request	4	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 13:39:41.951
315	1	dba.backup.create	backup	7	\N	{"file": "driftcontrol_1796045982048_64b8ffbc-4f6c-4fb3-83b2-850bac11dcae.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 13:39:42.809
316	\N	ticket.reserve	ticket_reservation	257	\N	{"code": "DC-HPG483", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:40:00.131
317	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.122
318	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.126
319	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.127
320	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.139
321	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.221
322	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.222
323	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.231
324	\N	ticket.reserve	ticket_reservation	258	\N	{"code": "DC-JNKB7P", "stageId": "6", "quantity": 10, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:40:49.318
325	\N	ticket.reserve	ticket_reservation	259	\N	{"code": "DC-G9EYGH", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:40:49.368
326	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.259
327	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.268
328	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.29
329	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.286
330	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.653
331	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.682
332	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.695
333	\N	ticket.reserve	ticket_reservation	260	\N	{"code": "DC-J6VU8U", "stageId": "6", "quantity": 10, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:43:22.845
334	\N	ticket.reserve	ticket_reservation	261	\N	{"code": "DC-K9MKMZ", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:43:22.908
335	\N	ticket.reserve	ticket_reservation	262	\N	{"code": "DC-QSZZJC", "stageId": "6", "quantity": 1, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:43:23.107
336	\N	ticket.cancel.guest	ticket_reservation	262	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:43:23.175
337	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:23.298
338	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:23.329
339	5	ticket.issue	ticket_reservation	261	{"status": "RESERVED"}	{"status": "ISSUED"}	\N	\N	\N	2026-11-30 13:43:23.441
340	5	ticket.return	ticket_reservation	261	{"status": "ISSUED"}	{"status": "RETURNED"}	\N	\N	\N	2026-11-30 13:43:23.595
341	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:23.681
342	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:23.701
343	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:23.994
344	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:24.315
345	5	stage.create	stage	41	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 13:43:24.799
346	5	stage.status.change	stage	41	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 13:43:24.866
347	5	judge.assignment.create	stage	41	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 13:43:24.921
348	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:24.944
349	5	stage.schedule.publish	stage	41	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T13:43:24.990Z"}	\N	\N	\N	2026-11-30 13:43:24.998
350	17	application.create	application	735	\N	\N	\N	\N	\N	2026-11-30 13:43:25.156
351	17	application.update	application	735	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 13:43:25.225
352	17	application.archive	application	735	\N	\N	\N	\N	\N	2026-11-30 13:43:25.299
353	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:25.509
354	5	application.status_change	application	736	{"id": 736, "car_id": 1, "comment": null, "stage_id": 41, "driver_id": 1, "status_id": 2, "car_number": 900, "created_at": "2026-11-30T13:43:25.405", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T13:43:25.488", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 736, "car_id": 1, "comment": null, "stage_id": 41, "driver_id": 1, "status_id": 4, "car_number": 900, "created_at": "2026-11-30T13:43:25.405", "decided_at": "2026-11-30T13:43:25.555", "decided_by": 5, "updated_at": "2026-11-30T13:43:25.555", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 13:43:25.555
355	5	stage.status.change	stage	41	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 13:43:25.64
356	5	stage.status.change	stage	41	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 13:43:25.725
357	9	qualification.score.create	qualification_score	409	\N	{"score": 83.5, "stageId": "41", "applicationId": "736", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 13:43:26.106
358	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:26.158
359	3	stage.status.change	stage	41	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 13:43:27.039
380	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.121
360	3	stage.status.change	stage	41	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:43:27.095
361	3	stage.status.change	stage	41	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 13:43:27.252
362	3	qualification.score.revision	qualification_score	410	\N	{"score": 75, "stageId": "41", "applicationId": "736", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 13:43:27.901
363	3	stage.status.change	stage	41	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:43:28.098
365	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:29.578
366	1	dba.breakglass.request	emergency_access_request	5	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 13:43:29.675
367	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:29.762
368	2	dba.breakglass.approve_simulation	emergency_access_request	5	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T14:43:29.819Z", "simulation": true}	\N	\N	\N	2026-11-30 13:43:29.807
369	\N	dba.breakglass.expire	emergency_access_request	5	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 13:43:29.874
370	1	dba.backup.create	backup	8	\N	{"file": "driftcontrol_1796046210081_f1edb342-9f2c-4006-93ab-02ec3c71549d.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 13:43:31.134
371	\N	ticket.reserve	ticket_reservation	263	\N	{"code": "DC-87WJES", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:43:37.902
372	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:43:58.087
375	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:44:51.112
378	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.109
373	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:44:21.685
374	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:44:39.95
376	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:45:11.794
385	\N	ticket.reserve	ticket_reservation	385	\N	{"code": "DC-ALBM6Y", "stageId": "6", "quantity": 10, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:47:17.346
386	\N	ticket.reserve	ticket_reservation	386	\N	{"code": "DC-H9LVP5", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:47:17.389
387	\N	ticket.reserve	ticket_reservation	387	\N	{"code": "DC-3ZMJJ3", "stageId": "6", "quantity": 1, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:47:17.505
388	\N	ticket.cancel.guest	ticket_reservation	387	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:47:17.538
389	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.599
390	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.613
392	5	ticket.return	ticket_reservation	386	{"status": "ISSUED"}	{"status": "RETURNED"}	\N	\N	\N	2026-11-30 13:47:17.738
393	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.768
394	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.782
402	17	application.create	application	738	\N	\N	\N	\N	\N	2026-11-30 13:47:18.235
403	17	application.update	application	738	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 13:47:18.268
404	17	application.archive	application	738	\N	\N	\N	\N	\N	2026-11-30 13:47:18.297
405	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:18.36
406	5	application.status_change	application	739	{"id": 739, "car_id": 1, "comment": null, "stage_id": 51, "driver_id": 1, "status_id": 2, "car_number": 900, "created_at": "2026-11-30T13:47:18.33", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T13:47:18.353", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 739, "car_id": 1, "comment": null, "stage_id": 51, "driver_id": 1, "status_id": 4, "car_number": 900, "created_at": "2026-11-30T13:47:18.33", "decided_at": "2026-11-30T13:47:18.384", "decided_by": 5, "updated_at": "2026-11-30T13:47:18.384", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 13:47:18.384
407	5	stage.status.change	stage	51	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 13:47:18.402
408	5	stage.status.change	stage	51	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 13:47:18.433
409	9	qualification.score.create	qualification_score	511	\N	{"score": 83.5, "stageId": "51", "applicationId": "739", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 13:47:18.554
410	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:18.582
411	3	stage.status.change	stage	51	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 13:47:18.796
412	3	stage.status.change	stage	51	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:47:18.831
377	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:45:36.033
379	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.119
381	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.121
382	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.219
383	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.221
391	5	ticket.issue	ticket_reservation	386	{"status": "RESERVED"}	{"status": "ISSUED"}	\N	\N	\N	2026-11-30 13:47:17.665
413	3	stage.status.change	stage	51	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 13:47:18.899
414	3	qualification.score.revision	qualification_score	512	\N	{"score": 75, "stageId": "51", "applicationId": "739", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 13:47:19.06
395	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.901
396	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.935
397	5	stage.create	stage	51	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 13:47:18.081
398	5	stage.status.change	stage	51	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 13:47:18.11
399	5	judge.assignment.create	stage	51	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 13:47:18.143
400	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:18.168
401	5	stage.schedule.publish	stage	51	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T13:47:18.185Z"}	\N	\N	\N	2026-11-30 13:47:18.188
415	3	stage.status.change	stage	51	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 13:47:19.124
417	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:19.548
418	1	dba.breakglass.request	emergency_access_request	6	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 13:47:19.595
419	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:19.625
420	2	dba.breakglass.approve_simulation	emergency_access_request	6	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T14:47:19.636Z", "simulation": true}	\N	\N	\N	2026-11-30 13:47:19.633
421	\N	dba.breakglass.expire	emergency_access_request	6	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 13:47:19.658
422	1	dba.backup.create	backup	9	\N	{"file": "driftcontrol_1796046439742_9529195a-835f-4729-8afa-1962997a055f.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 13:47:20.208
423	\N	ticket.reserve	ticket_reservation	388	\N	{"code": "DC-PL29JW", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:47:25.374
424	\N	ticket.reserve	ticket_reservation	389	\N	{"code": "DC-27XKKH", "stageId": "6", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:48:14.61
425	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:48:30.171
426	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:48:48.049
427	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:01.508
428	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:10.237
429	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:25.698
430	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:46.123
431	\N	ticket.reserve	ticket_reservation	390	\N	{"code": "DC-3DZ3DY", "stageId": "4", "quantity": 190, "ticketType": "PADDOCK"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:56:52.723
432	\N	ticket.cancel.guest	ticket_reservation	390	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:56:58.897
433	\N	ticket.reserve	ticket_reservation	391	\N	{"code": "DC-T3PLW4", "stageId": "4", "quantity": 2, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:59:16.623
434	\N	ticket.cancel.guest	ticket_reservation	391	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:59:31.245
435	\N	ticket.reserve	ticket_reservation	392	\N	{"code": "DC-BH5K2M", "stageId": "4", "quantity": 1, "ticketType": "STANDARD"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:59:43.142
436	\N	ticket.cancel.guest	ticket_reservation	392	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	::ffff:127.0.0.1	\N	2026-11-30 13:59:49.708
437	17	auth.login	user	17	\N	{"login": "driver1"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.424
438	1	auth.login	user	1	\N	{"login": "dba"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.444
439	2	auth.login	user	2	\N	{"login": "dba2"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.436
440	5	auth.login	user	5	\N	{"login": "organizer"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.446
441	9	auth.login	user	9	\N	{"login": "judge"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.547
442	10	auth.login	user	10	\N	{"login": "judge2"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.557
443	3	auth.login	user	3	\N	{"login": "chief"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.56
444	8	auth.login	user	8	\N	{"login": "guest"}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.567
445	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.book_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.652
446	8	ticket.reserve	ticket_reservation	514	\N	{"code": "DC-6JQSWC", "stageId": "6", "quantity": 2, "ticketType": "PADDOCK"}	\N	\N	\N	2026-11-30 14:04:07.811
447	8	ticket.reserve	ticket_reservation	515	\N	{"code": "DC-7D2633", "stageId": "6", "quantity": 1, "ticketType": "STANDARD"}	\N	\N	\N	2026-11-30 14:04:07.903
448	8	ticket.cancel.own	ticket_reservation	515	{"status": "RESERVED"}	{"status": "CANCELLED"}	\N	\N	\N	2026-11-30 14:04:07.993
449	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:08.097
450	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["ticket.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:08.123
451	5	ticket.issue	ticket_reservation	514	{"status": "RESERVED"}	{"status": "ISSUED"}	\N	\N	\N	2026-11-30 14:04:08.214
452	5	ticket.return	ticket_reservation	514	{"status": "ISSUED"}	{"status": "RETURNED"}	\N	\N	\N	2026-11-30 14:04:08.312
453	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["dba.backup.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:08.367
454	1	access.denied	permission	\N	\N	{"user": "dba", "required": ["application.read", "application.read_assigned", "application.read_own"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:08.398
455	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["import.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:08.66
456	5	access.denied	permission	\N	\N	{"user": "organizer", "required": ["report.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:08.764
457	5	stage.create	stage	70	\N	{"name": "Integration fixture", "status": "DRAFT", "stageNo": 990}	\N	\N	\N	2026-11-30 14:04:09.004
458	5	stage.status.change	stage	70	{"status": "DRAFT"}	{"status": "REGISTRATION_OPEN"}	\N	\N	\N	2026-11-30 14:04:09.058
459	5	judge.assignment.create	stage	70	\N	{"judgeName": "Новиков Кирилл", "judgeUserId": "9"}	\N	\N	\N	2026-11-30 14:04:09.11
460	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["stage.publish"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:09.123
461	5	stage.schedule.publish	stage	70	{"schedulePublishedAt": null}	{"schedulePublishedAt": "2026-11-30T14:04:09.171Z"}	\N	\N	\N	2026-11-30 14:04:09.183
462	17	application.create	application	741	\N	\N	\N	\N	\N	2026-11-30 14:04:09.288
463	17	application.update	application	741	{"comment": null}	{"comment": "Тестовый комментарий"}	\N	\N	\N	2026-11-30 14:04:09.331
464	17	application.archive	application	741	\N	\N	\N	\N	\N	2026-11-30 14:04:09.355
465	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["application.approve", "application.reject"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:09.487
466	5	application.status_change	application	742	{"id": 742, "car_id": 2, "comment": null, "stage_id": 70, "driver_id": 2, "status_id": 2, "car_number": 901, "created_at": "2026-11-30T14:04:09.422", "decided_at": null, "decided_by": null, "updated_at": "2026-11-30T14:04:09.465", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	{"id": 742, "car_id": 2, "comment": null, "stage_id": 70, "driver_id": 2, "status_id": 4, "car_number": 901, "created_at": "2026-11-30T14:04:09.422", "decided_at": "2026-11-30T14:04:09.507", "decided_by": 5, "updated_at": "2026-11-30T14:04:09.507", "archived_at": null, "submitted_at": null, "rejection_reason_id": null}	\N	\N	\N	2026-11-30 14:04:09.507
467	5	stage.status.change	stage	70	{"status": "REGISTRATION_OPEN"}	{"status": "REGISTRATION_CLOSED"}	\N	\N	\N	2026-11-30 14:04:09.547
468	5	stage.status.change	stage	70	{"status": "REGISTRATION_CLOSED"}	{"status": "IN_PROGRESS"}	\N	\N	\N	2026-11-30 14:04:09.597
469	9	qualification.score.create	qualification_score	713	\N	{"score": 83.5, "stageId": "70", "applicationId": "742", "publishedResultNeedsRepublishing": false}	Интеграционная проверка	\N	\N	2026-11-30 14:04:09.762
470	17	access.denied	permission	\N	\N	{"user": "driver1", "required": ["score.edit_assigned", "score.edit_after_close"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:09.803
471	3	stage.status.change	stage	70	{"status": "IN_PROGRESS"}	{"status": "COMPLETED"}	\N	\N	\N	2026-11-30 14:04:10.149
472	3	stage.status.change	stage	70	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 14:04:10.196
473	3	stage.status.change	stage	70	{"status": "PUBLISHED"}	{"status": "COMPLETED", "republishRequired": true}	Корректировка после протеста	\N	\N	2026-11-30 14:04:10.294
474	3	qualification.score.revision	qualification_score	714	\N	{"score": 75, "stageId": "70", "applicationId": "742", "publishedResultNeedsRepublishing": true}	Корректировка после протеста	\N	\N	2026-11-30 14:04:10.497
475	3	stage.status.change	stage	70	{"status": "COMPLETED"}	{"status": "PUBLISHED"}	\N	\N	\N	2026-11-30 14:04:10.585
477	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.audit.read"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:11.386
478	1	dba.breakglass.request	emergency_access_request	7	\N	{"status": "PENDING"}	Проверка двухстороннего согласования	\N	\N	2026-11-30 14:04:11.452
479	3	access.denied	permission	\N	\N	{"user": "chief", "required": ["dba.breakglass.manage"]}	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:11.511
480	2	dba.breakglass.approve_simulation	emergency_access_request	7	\N	{"status": "ACTIVE", "expiresAt": "2026-11-30T15:04:11.534Z", "simulation": true}	\N	\N	\N	2026-11-30 14:04:11.527
481	\N	dba.breakglass.expire	emergency_access_request	7	\N	{"status": "EXPIRED", "automatic": true}	\N	\N	\N	2026-11-30 14:04:11.577
482	1	dba.backup.create	backup	10	\N	{"file": "driftcontrol_1796047451750_7217328f-bb61-4e51-8b95-91703213e58e.dump", "type": "FULL"}	\N	\N	\N	2026-11-30 14:04:12.369
\.


--
-- Data for Name: car_classes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.car_classes (id, code, name_ru, name_en, sort_order, is_active) FROM stdin;
1	PRO	Профессионалы	Pro	1	t
3	PRO2	Полупрофессионалы	Pro-2	2	t
4	STREET	Стрит	Street	3	t
5	JUNIOR	Юниоры	Junior	4	t
\.


--
-- Data for Name: cars; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cars (id, owner_driver_id, make, model, year, vin, car_class_id, created_at, updated_at, archived_at) FROM stdin;
8	8	Mazda	RX-7	2012	DEMO0000000000008	5	2026-11-30 12:56:09.531	2026-11-30 14:03:48.886	\N
9	9	Toyota	Mark II	2013	DEMO0000000000009	1	2026-11-30 12:56:09.581	2026-11-30 14:03:48.891	\N
10	10	Nissan	Silvia	2014	DEMO0000000000010	3	2026-11-30 12:56:09.633	2026-11-30 14:03:48.895	\N
11	11	BMW	E46	2005	DEMO0000000000011	4	2026-11-30 12:56:09.686	2026-11-30 14:03:48.9	\N
12	12	Mazda	RX-7	2006	DEMO0000000000012	5	2026-11-30 12:56:09.743	2026-11-30 14:03:48.905	\N
13	13	Toyota	Mark II	2007	DEMO0000000000013	1	2026-11-30 12:56:09.808	2026-11-30 14:03:48.91	\N
14	14	Nissan	Silvia	2008	DEMO0000000000014	3	2026-11-30 12:56:09.866	2026-11-30 14:03:48.914	\N
15	15	BMW	E46	2009	DEMO0000000000015	4	2026-11-30 12:56:09.918	2026-11-30 14:03:48.918	\N
16	16	Mazda	RX-7	2010	DEMO0000000000016	5	2026-11-30 12:56:09.964	2026-11-30 14:03:48.922	\N
17	17	Toyota	Mark II	2011	DEMO0000000000017	1	2026-11-30 12:56:10.044	2026-11-30 14:03:48.926	\N
18	18	Nissan	Silvia	2012	DEMO0000000000018	3	2026-11-30 12:56:10.09	2026-11-30 14:03:48.932	\N
19	19	BMW	E46	2013	DEMO0000000000019	4	2026-11-30 12:56:10.2	2026-11-30 14:03:48.938	\N
20	20	Mazda	RX-7	2014	DEMO0000000000020	5	2026-11-30 12:56:10.335	2026-11-30 14:03:48.943	\N
22	22	Nissan	Silvia	2006	DEMO0000000000022	3	2026-11-30 12:56:10.52	2026-11-30 14:03:48.953	\N
23	23	BMW	E46	2007	DEMO0000000000023	4	2026-11-30 12:56:10.577	2026-11-30 14:03:48.959	\N
24	24	Mazda	RX-7	2008	DEMO0000000000024	5	2026-11-30 12:56:10.636	2026-11-30 14:03:48.963	\N
25	25	Toyota	Mark II	2009	DEMO0000000000025	1	2026-11-30 12:56:10.732	2026-11-30 14:03:48.968	\N
26	26	Nissan	Silvia	2010	DEMO0000000000026	3	2026-11-30 12:56:10.867	2026-11-30 14:03:48.973	\N
27	27	BMW	E46	2011	DEMO0000000000027	4	2026-11-30 12:56:10.945	2026-11-30 14:03:48.977	\N
28	28	Mazda	RX-7	2012	DEMO0000000000028	5	2026-11-30 12:56:11.013	2026-11-30 14:03:48.981	\N
29	29	Toyota	Mark II	2013	DEMO0000000000029	1	2026-11-30 12:56:11.085	2026-11-30 14:03:48.986	\N
30	30	Nissan	Silvia	2014	DEMO0000000000030	3	2026-11-30 12:56:11.143	2026-11-30 14:03:48.99	\N
31	31	BMW	E46	2005	DEMO0000000000031	4	2026-11-30 12:56:11.209	2026-11-30 14:03:48.994	\N
32	32	Mazda	RX-7	2006	DEMO0000000000032	5	2026-11-30 12:56:11.268	2026-11-30 14:03:48.999	\N
33	33	Toyota	Mark II	2007	DEMO0000000000033	1	2026-11-30 12:56:11.33	2026-11-30 14:03:49.003	\N
34	34	Nissan	Silvia	2008	DEMO0000000000034	3	2026-11-30 12:56:11.382	2026-11-30 14:03:49.008	\N
35	35	BMW	E46	2009	DEMO0000000000035	4	2026-11-30 12:56:11.449	2026-11-30 14:03:49.012	\N
36	36	Mazda	RX-7	2010	DEMO0000000000036	5	2026-11-30 12:56:11.518	2026-11-30 14:03:49.017	\N
37	37	Toyota	Mark II	2011	DEMO0000000000037	1	2026-11-30 12:56:11.569	2026-11-30 14:03:49.021	\N
38	38	Nissan	Silvia	2012	DEMO0000000000038	3	2026-11-30 12:56:11.623	2026-11-30 14:03:49.025	\N
39	39	BMW	E46	2013	DEMO0000000000039	4	2026-11-30 12:56:11.682	2026-11-30 14:03:49.03	\N
40	40	Mazda	RX-7	2014	DEMO0000000000040	5	2026-11-30 12:56:11.741	2026-11-30 14:03:49.034	\N
41	41	Toyota	Mark II	2005	DEMO0000000000041	1	2026-11-30 12:56:11.806	2026-11-30 14:03:49.04	\N
42	42	Nissan	Silvia	2006	DEMO0000000000042	3	2026-11-30 12:56:11.884	2026-11-30 14:03:49.044	\N
43	43	BMW	E46	2007	DEMO0000000000043	4	2026-11-30 12:56:11.955	2026-11-30 14:03:49.048	\N
44	44	Mazda	RX-7	2008	DEMO0000000000044	5	2026-11-30 12:56:12.028	2026-11-30 14:03:49.052	\N
45	45	Toyota	Mark II	2009	DEMO0000000000045	1	2026-11-30 12:56:12.088	2026-11-30 14:03:49.056	\N
46	46	Nissan	Silvia	2010	DEMO0000000000046	3	2026-11-30 12:56:12.166	2026-11-30 14:03:49.06	\N
47	47	BMW	E46	2011	DEMO0000000000047	4	2026-11-30 12:56:12.215	2026-11-30 14:03:49.064	\N
48	48	Mazda	RX-7	2012	DEMO0000000000048	5	2026-11-30 12:56:12.269	2026-11-30 14:03:49.069	\N
49	49	Toyota	Mark II	2013	DEMO0000000000049	1	2026-11-30 12:56:12.312	2026-11-30 14:03:49.072	\N
51	51	BMW	E46	2005	DEMO0000000000051	4	2026-11-30 12:56:12.439	2026-11-30 14:03:49.08	\N
52	52	Mazda	RX-7	2006	DEMO0000000000052	5	2026-11-30 12:56:12.506	2026-11-30 14:03:49.084	\N
53	53	Toyota	Mark II	2007	DEMO0000000000053	1	2026-11-30 12:56:12.558	2026-11-30 14:03:49.089	\N
54	54	Nissan	Silvia	2008	DEMO0000000000054	3	2026-11-30 12:56:12.617	2026-11-30 14:03:49.093	\N
55	55	BMW	E46	2009	DEMO0000000000055	4	2026-11-30 12:56:12.688	2026-11-30 14:03:49.098	\N
56	56	Mazda	RX-7	2010	DEMO0000000000056	5	2026-11-30 12:56:12.749	2026-11-30 14:03:49.102	\N
57	57	Toyota	Mark II	2011	DEMO0000000000057	1	2026-11-30 12:56:12.811	2026-11-30 14:03:49.107	\N
58	58	Nissan	Silvia	2012	DEMO0000000000058	3	2026-11-30 12:56:12.861	2026-11-30 14:03:49.111	\N
59	59	BMW	E46	2013	DEMO0000000000059	4	2026-11-30 12:56:12.907	2026-11-30 14:03:49.116	\N
60	60	Mazda	RX-7	2014	DEMO0000000000060	5	2026-11-30 12:56:12.955	2026-11-30 14:03:49.12	\N
61	61	Toyota	Mark II	2005	DEMO0000000000061	1	2026-11-30 12:56:13.024	2026-11-30 14:03:49.124	\N
62	62	Nissan	Silvia	2006	DEMO0000000000062	3	2026-11-30 12:56:13.077	2026-11-30 14:03:49.129	\N
63	63	BMW	E46	2007	DEMO0000000000063	4	2026-11-30 12:56:13.13	2026-11-30 14:03:49.133	\N
64	64	Mazda	RX-7	2008	DEMO0000000000064	5	2026-11-30 12:56:13.188	2026-11-30 14:03:49.137	\N
65	65	Toyota	Mark II	2009	DEMO0000000000065	1	2026-11-30 12:56:13.247	2026-11-30 14:03:49.142	\N
66	66	Nissan	Silvia	2010	DEMO0000000000066	3	2026-11-30 12:56:13.298	2026-11-30 14:03:49.145	\N
67	67	BMW	E46	2011	DEMO0000000000067	4	2026-11-30 12:56:13.357	2026-11-30 14:03:49.149	\N
68	68	Mazda	RX-7	2012	DEMO0000000000068	5	2026-11-30 12:56:13.415	2026-11-30 14:03:49.153	\N
69	69	Toyota	Mark II	2013	DEMO0000000000069	1	2026-11-30 12:56:13.487	2026-11-30 14:03:49.157	\N
70	70	Nissan	Silvia	2014	DEMO0000000000070	3	2026-11-30 12:56:13.557	2026-11-30 14:03:49.161	\N
71	71	BMW	E46	2005	DEMO0000000000071	4	2026-11-30 12:56:13.61	2026-11-30 14:03:49.165	\N
2	2	Nissan	Silvia	2006	DEMO0000000000002	3	2026-11-30 12:56:09.187	2026-11-30 14:03:48.86	\N
3	3	BMW	E46	2007	DEMO0000000000003	4	2026-11-30 12:56:09.242	2026-11-30 14:03:48.864	\N
4	4	Mazda	RX-7	2008	DEMO0000000000004	5	2026-11-30 12:56:09.299	2026-11-30 14:03:48.869	\N
5	5	Toyota	Mark II	2009	DEMO0000000000005	1	2026-11-30 12:56:09.353	2026-11-30 14:03:48.873	\N
6	6	Nissan	Silvia	2010	DEMO0000000000006	3	2026-11-30 12:56:09.43	2026-11-30 14:03:48.878	\N
7	7	BMW	E46	2011	DEMO0000000000007	4	2026-11-30 12:56:09.481	2026-11-30 14:03:48.882	\N
78	78	Nissan	Silvia	2012	DEMO0000000000078	3	2026-11-30 12:56:14.027	2026-11-30 14:03:49.192	\N
79	79	BMW	E46	2013	DEMO0000000000079	4	2026-11-30 12:56:14.111	2026-11-30 14:03:49.196	\N
80	80	Mazda	RX-7	2014	DEMO0000000000080	5	2026-11-30 12:56:14.166	2026-11-30 14:03:49.2	\N
81	81	Toyota	Mark II	2005	DEMO0000000000081	1	2026-11-30 12:56:14.223	2026-11-30 14:03:49.204	\N
82	82	Nissan	Silvia	2006	DEMO0000000000082	3	2026-11-30 12:56:14.287	2026-11-30 14:03:49.208	\N
83	83	BMW	E46	2007	DEMO0000000000083	4	2026-11-30 12:56:14.348	2026-11-30 14:03:49.212	\N
84	84	Mazda	RX-7	2008	DEMO0000000000084	5	2026-11-30 12:56:14.401	2026-11-30 14:03:49.217	\N
85	85	Toyota	Mark II	2009	DEMO0000000000085	1	2026-11-30 12:56:14.481	2026-11-30 14:03:49.221	\N
86	86	Nissan	Silvia	2010	DEMO0000000000086	3	2026-11-30 12:56:14.595	2026-11-30 14:03:49.225	\N
87	87	BMW	E46	2011	DEMO0000000000087	4	2026-11-30 12:56:14.697	2026-11-30 14:03:49.228	\N
88	88	Mazda	RX-7	2012	DEMO0000000000088	5	2026-11-30 12:56:14.762	2026-11-30 14:03:49.232	\N
89	89	Toyota	Mark II	2013	DEMO0000000000089	1	2026-11-30 12:56:14.828	2026-11-30 14:03:49.235	\N
90	90	Nissan	Silvia	2014	DEMO0000000000090	3	2026-11-30 12:56:14.888	2026-11-30 14:03:49.239	\N
91	91	BMW	E46	2005	DEMO0000000000091	4	2026-11-30 12:56:14.946	2026-11-30 14:03:49.243	\N
92	92	Mazda	RX-7	2006	DEMO0000000000092	5	2026-11-30 12:56:14.991	2026-11-30 14:03:49.247	\N
93	93	Toyota	Mark II	2007	DEMO0000000000093	1	2026-11-30 12:56:15.052	2026-11-30 14:03:49.251	\N
94	94	Nissan	Silvia	2008	DEMO0000000000094	3	2026-11-30 12:56:15.12	2026-11-30 14:03:49.254	\N
95	95	BMW	E46	2009	DEMO0000000000095	4	2026-11-30 12:56:15.173	2026-11-30 14:03:49.258	\N
96	96	Mazda	RX-7	2010	DEMO0000000000096	5	2026-11-30 12:56:15.226	2026-11-30 14:03:49.262	\N
97	97	Toyota	Mark II	2011	DEMO0000000000097	1	2026-11-30 12:56:15.283	2026-11-30 14:03:49.266	\N
98	98	Nissan	Silvia	2012	DEMO0000000000098	3	2026-11-30 12:56:15.338	2026-11-30 14:03:49.27	\N
99	99	BMW	E46	2013	DEMO0000000000099	4	2026-11-30 12:56:15.414	2026-11-30 14:03:49.274	\N
100	100	Mazda	RX-7	2014	DEMO0000000000100	5	2026-11-30 12:56:15.482	2026-11-30 14:03:49.278	\N
101	101	Toyota	Mark II	2005	DEMO0000000000101	1	2026-11-30 12:56:15.547	2026-11-30 14:03:49.282	\N
102	102	Nissan	Silvia	2006	DEMO0000000000102	3	2026-11-30 12:56:15.633	2026-11-30 14:03:49.286	\N
103	103	BMW	E46	2007	DEMO0000000000103	4	2026-11-30 12:56:15.705	2026-11-30 14:03:49.29	\N
104	104	Mazda	RX-7	2008	DEMO0000000000104	5	2026-11-30 12:56:15.797	2026-11-30 14:03:49.294	\N
105	105	Toyota	Mark II	2009	DEMO0000000000105	1	2026-11-30 12:56:15.872	2026-11-30 14:03:49.298	\N
106	106	Nissan	Silvia	2010	DEMO0000000000106	3	2026-11-30 12:56:15.949	2026-11-30 14:03:49.302	\N
107	107	BMW	E46	2011	DEMO0000000000107	4	2026-11-30 12:56:16.029	2026-11-30 14:03:49.306	\N
108	108	Mazda	RX-7	2012	DEMO0000000000108	5	2026-11-30 12:56:16.106	2026-11-30 14:03:49.31	\N
109	109	Toyota	Mark II	2013	DEMO0000000000109	1	2026-11-30 12:56:16.167	2026-11-30 14:03:49.313	\N
110	110	Nissan	Silvia	2014	DEMO0000000000110	3	2026-11-30 12:56:16.219	2026-11-30 14:03:49.317	\N
111	111	BMW	E46	2005	DEMO0000000000111	4	2026-11-30 12:56:16.267	2026-11-30 14:03:49.321	\N
112	112	Mazda	RX-7	2006	DEMO0000000000112	5	2026-11-30 12:56:16.31	2026-11-30 14:03:49.325	\N
113	113	Toyota	Mark II	2007	DEMO0000000000113	1	2026-11-30 12:56:16.356	2026-11-30 14:03:49.329	\N
114	114	Nissan	Silvia	2008	DEMO0000000000114	3	2026-11-30 12:56:16.408	2026-11-30 14:03:49.332	\N
115	115	BMW	E46	2009	DEMO0000000000115	4	2026-11-30 12:56:16.457	2026-11-30 14:03:49.336	\N
116	116	Mazda	RX-7	2010	DEMO0000000000116	5	2026-11-30 12:56:16.506	2026-11-30 14:03:49.34	\N
117	117	Toyota	Mark II	2011	DEMO0000000000117	1	2026-11-30 12:56:16.567	2026-11-30 14:03:49.344	\N
118	118	Nissan	Silvia	2012	DEMO0000000000118	3	2026-11-30 12:56:16.63	2026-11-30 14:03:49.348	\N
119	119	BMW	E46	2013	DEMO0000000000119	4	2026-11-30 12:56:16.698	2026-11-30 14:03:49.352	\N
120	120	Mazda	RX-7	2014	DEMO0000000000120	5	2026-11-30 12:56:16.8	2026-11-30 14:03:49.356	\N
121	121	Toyota	Mark II	2005	DEMO0000000000121	1	2026-11-30 12:56:16.871	2026-11-30 14:03:49.36	\N
122	122	Nissan	Silvia	2006	DEMO0000000000122	3	2026-11-30 12:56:16.978	2026-11-30 14:03:49.364	\N
123	123	BMW	E46	2007	DEMO0000000000123	4	2026-11-30 12:56:17.037	2026-11-30 14:03:49.368	\N
124	124	Mazda	RX-7	2008	DEMO0000000000124	5	2026-11-30 12:56:17.11	2026-11-30 14:03:49.372	\N
125	125	Toyota	Mark II	2009	DEMO0000000000125	1	2026-11-30 12:56:17.174	2026-11-30 14:03:49.377	\N
126	126	Nissan	Silvia	2010	DEMO0000000000126	3	2026-11-30 12:56:17.236	2026-11-30 14:03:49.38	\N
127	127	BMW	E46	2011	DEMO0000000000127	4	2026-11-30 12:56:17.3	2026-11-30 14:03:49.385	\N
128	128	Mazda	RX-7	2012	DEMO0000000000128	5	2026-11-30 12:56:17.35	2026-11-30 14:03:49.389	\N
129	129	Toyota	Mark II	2013	DEMO0000000000129	1	2026-11-30 12:56:17.39	2026-11-30 14:03:49.392	\N
130	130	Nissan	Silvia	2014	DEMO0000000000130	3	2026-11-30 12:56:17.438	2026-11-30 14:03:49.402	\N
131	131	BMW	E46	2005	DEMO0000000000131	4	2026-11-30 12:56:17.502	2026-11-30 14:03:49.406	\N
132	132	Mazda	RX-7	2006	DEMO0000000000132	5	2026-11-30 12:56:17.561	2026-11-30 14:03:49.41	\N
133	133	Toyota	Mark II	2007	DEMO0000000000133	1	2026-11-30 12:56:17.616	2026-11-30 14:03:49.414	\N
134	134	Nissan	Silvia	2008	DEMO0000000000134	3	2026-11-30 12:56:17.668	2026-11-30 14:03:49.418	\N
1	1	Toyota	Mark II	2005	DEMO0000000000001	1	2026-11-30 12:56:09.092	2026-11-30 14:03:48.855	\N
21	21	Toyota	Mark II	2005	DEMO0000000000021	1	2026-11-30 12:56:10.439	2026-11-30 14:03:48.948	\N
50	50	Nissan	Silvia	2014	DEMO0000000000050	3	2026-11-30 12:56:12.361	2026-11-30 14:03:49.076	\N
72	72	Mazda	RX-7	2006	DEMO0000000000072	5	2026-11-30 12:56:13.656	2026-11-30 14:03:49.168	\N
73	73	Toyota	Mark II	2007	DEMO0000000000073	1	2026-11-30 12:56:13.706	2026-11-30 14:03:49.172	\N
74	74	Nissan	Silvia	2008	DEMO0000000000074	3	2026-11-30 12:56:13.766	2026-11-30 14:03:49.176	\N
75	75	BMW	E46	2009	DEMO0000000000075	4	2026-11-30 12:56:13.828	2026-11-30 14:03:49.18	\N
76	76	Mazda	RX-7	2010	DEMO0000000000076	5	2026-11-30 12:56:13.894	2026-11-30 14:03:49.184	\N
77	77	Toyota	Mark II	2011	DEMO0000000000077	1	2026-11-30 12:56:13.953	2026-11-30 14:03:49.188	\N
\.


--
-- Data for Name: championship_standings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.championship_standings (id, championship_id, driver_id, total_points, stages_counted, "position", updated_at) FROM stdin;
4785	2	87	0.00	2	87	2026-11-30 14:03:51.051
4786	2	71	0.00	2	71	2026-11-30 14:03:51.051
4787	2	68	0.00	2	68	2026-11-30 14:03:51.051
4788	2	51	2.00	2	51	2026-11-30 14:03:51.051
4789	2	80	0.00	2	80	2026-11-30 14:03:51.051
4790	2	70	0.00	2	70	2026-11-30 14:03:51.051
4791	2	52	0.00	2	52	2026-11-30 14:03:51.051
4792	2	84	0.00	2	84	2026-11-30 14:03:51.051
4793	2	92	0.00	2	92	2026-11-30 14:03:51.051
4794	2	101	0.00	2	101	2026-11-30 14:03:51.051
4795	2	69	0.00	2	69	2026-11-30 14:03:51.051
4796	2	60	0.00	2	60	2026-11-30 14:03:51.051
4797	2	97	0.00	2	97	2026-11-30 14:03:51.051
4798	2	22	116.00	2	22	2026-11-30 14:03:51.051
4799	2	59	0.00	2	59	2026-11-30 14:03:51.051
4800	2	65	0.00	2	65	2026-11-30 14:03:51.051
4801	2	98	0.00	2	98	2026-11-30 14:03:51.051
4802	2	73	0.00	2	73	2026-11-30 14:03:51.051
4803	2	103	0.00	2	103	2026-11-30 14:03:51.051
4804	2	44	29.00	2	44	2026-11-30 14:03:51.051
4805	2	11	161.00	2	11	2026-11-30 14:03:51.051
4806	2	42	38.00	2	42	2026-11-30 14:03:51.051
4807	2	88	0.00	2	88	2026-11-30 14:03:51.051
4808	2	82	0.00	2	82	2026-11-30 14:03:51.051
4809	2	40	44.00	2	40	2026-11-30 14:03:51.051
4810	2	43	32.00	2	43	2026-11-30 14:03:51.051
4811	2	9	170.00	2	9	2026-11-30 14:03:51.051
4812	2	15	146.00	2	15	2026-11-30 14:03:51.051
4813	2	79	0.00	2	79	2026-11-30 14:03:51.051
4814	2	48	14.00	2	48	2026-11-30 14:03:51.051
4815	2	26	101.00	2	26	2026-11-30 14:03:51.051
4816	2	85	0.00	2	85	2026-11-30 14:03:51.051
4817	2	72	0.00	2	72	2026-11-30 14:03:51.051
4818	2	95	0.00	2	95	2026-11-30 14:03:51.051
4819	2	57	0.00	2	57	2026-11-30 14:03:51.051
4820	2	81	0.00	2	81	2026-11-30 14:03:51.051
4821	2	61	0.00	2	61	2026-11-30 14:03:51.051
4822	2	19	128.00	2	19	2026-11-30 14:03:51.051
4823	2	77	0.00	2	77	2026-11-30 14:03:51.051
4824	2	30	86.00	2	30	2026-11-30 14:03:51.051
4825	2	21	122.00	2	21	2026-11-30 14:03:51.051
4826	2	3	194.00	2	3	2026-11-30 14:03:51.051
4827	2	17	137.00	2	17	2026-11-30 14:03:51.051
4828	2	37	56.00	2	37	2026-11-30 14:03:51.051
4829	2	28	92.00	2	28	2026-11-30 14:03:51.051
4830	2	104	0.00	2	104	2026-11-30 14:03:51.051
4831	2	5	185.00	2	5	2026-11-30 14:03:51.051
4832	2	56	0.00	2	56	2026-11-30 14:03:51.051
4833	2	91	0.00	2	91	2026-11-30 14:03:51.051
4834	2	74	0.00	2	74	2026-11-30 14:03:51.051
4835	2	54	0.00	2	54	2026-11-30 14:03:51.051
4836	2	29	89.00	2	29	2026-11-30 14:03:51.051
4837	2	4	188.00	2	4	2026-11-30 14:03:51.051
4838	2	34	68.00	2	34	2026-11-30 14:03:51.051
4839	2	96	0.00	2	96	2026-11-30 14:03:51.051
4840	2	83	0.00	2	83	2026-11-30 14:03:51.051
4841	2	67	0.00	2	67	2026-11-30 14:03:51.051
4842	2	63	0.00	2	63	2026-11-30 14:03:51.051
4843	2	90	0.00	2	90	2026-11-30 14:03:51.051
4844	2	10	164.00	2	10	2026-11-30 14:03:51.051
4845	2	105	0.00	2	105	2026-11-30 14:03:51.051
4846	2	35	65.00	2	35	2026-11-30 14:03:51.051
4847	2	45	26.00	2	45	2026-11-30 14:03:51.051
4848	2	6	182.00	2	6	2026-11-30 14:03:51.051
4849	2	86	0.00	2	86	2026-11-30 14:03:51.051
4850	2	39	50.00	2	39	2026-11-30 14:03:51.051
4851	2	93	0.00	2	93	2026-11-30 14:03:51.051
4852	2	89	0.00	2	89	2026-11-30 14:03:51.051
4853	2	36	62.00	2	36	2026-11-30 14:03:51.051
4854	2	31	80.00	2	31	2026-11-30 14:03:51.051
4855	2	50	5.00	2	50	2026-11-30 14:03:51.051
4856	2	102	0.00	2	102	2026-11-30 14:03:51.051
4857	2	14	149.00	2	14	2026-11-30 14:03:51.051
4858	2	66	0.00	2	66	2026-11-30 14:03:51.051
4859	2	13	152.00	2	13	2026-11-30 14:03:51.051
4860	2	2	197.00	2	2	2026-11-30 14:03:51.051
4861	2	16	140.00	2	16	2026-11-30 14:03:51.051
4862	2	62	0.00	2	62	2026-11-30 14:03:51.051
4863	2	75	0.00	2	75	2026-11-30 14:03:51.051
4864	2	99	0.00	2	99	2026-11-30 14:03:51.051
4865	2	41	41.00	2	41	2026-11-30 14:03:51.051
4866	2	46	20.00	2	46	2026-11-30 14:03:51.051
4867	2	53	0.00	2	53	2026-11-30 14:03:51.051
4868	2	32	77.00	2	32	2026-11-30 14:03:51.051
4869	2	7	176.00	2	7	2026-11-30 14:03:51.051
4870	2	100	0.00	2	100	2026-11-30 14:03:51.051
4871	2	38	53.00	2	38	2026-11-30 14:03:51.051
4872	2	12	158.00	2	12	2026-11-30 14:03:51.051
4873	2	78	0.00	2	78	2026-11-30 14:03:51.051
4874	2	24	110.00	2	24	2026-11-30 14:03:51.051
4875	2	25	104.00	2	25	2026-11-30 14:03:51.051
4876	2	94	0.00	2	94	2026-11-30 14:03:51.051
4877	2	49	8.00	2	49	2026-11-30 14:03:51.051
4878	2	47	17.00	2	47	2026-11-30 14:03:51.051
4879	2	20	125.00	2	20	2026-11-30 14:03:51.051
4880	2	33	74.00	2	33	2026-11-30 14:03:51.051
4881	2	1	200.00	2	1	2026-11-30 14:03:51.051
4882	2	76	0.00	2	76	2026-11-30 14:03:51.051
4883	2	18	134.00	2	18	2026-11-30 14:03:51.051
4884	2	64	0.00	2	64	2026-11-30 14:03:51.051
4885	2	55	0.00	2	55	2026-11-30 14:03:51.051
4886	2	27	98.00	2	27	2026-11-30 14:03:51.051
4887	2	23	113.00	2	23	2026-11-30 14:03:51.051
4888	2	58	0.00	2	58	2026-11-30 14:03:51.051
4889	2	8	173.00	2	8	2026-11-30 14:03:51.051
5292	1	1	200.00	2	1	2026-11-30 14:04:10.635
5293	1	2	190.00	2	2	2026-11-30 14:04:10.643
5294	1	3	180.00	2	3	2026-11-30 14:04:10.646
5295	1	4	170.00	2	4	2026-11-30 14:04:10.652
5296	1	5	160.00	2	5	2026-11-30 14:04:10.657
5297	1	6	150.00	2	6	2026-11-30 14:04:10.663
5298	1	7	140.00	2	7	2026-11-30 14:04:10.669
5299	1	8	130.00	2	8	2026-11-30 14:04:10.675
5300	1	9	120.00	2	9	2026-11-30 14:04:10.681
5301	1	10	110.00	2	10	2026-11-30 14:04:10.685
5302	1	11	100.00	2	11	2026-11-30 14:04:10.689
5303	1	12	90.00	2	12	2026-11-30 14:04:10.695
5304	1	13	80.00	2	13	2026-11-30 14:04:10.699
5305	1	14	70.00	2	14	2026-11-30 14:04:10.703
5306	1	15	60.00	2	15	2026-11-30 14:04:10.707
5307	1	16	50.00	2	16	2026-11-30 14:04:10.713
5308	1	17	40.00	2	17	2026-11-30 14:04:10.717
5309	1	18	30.00	2	18	2026-11-30 14:04:10.72
5310	1	19	20.00	2	19	2026-11-30 14:04:10.724
5311	1	20	10.00	2	20	2026-11-30 14:04:10.729
5312	1	21	0.00	2	21	2026-11-30 14:04:10.735
5313	1	22	0.00	2	22	2026-11-30 14:04:10.738
5314	1	23	0.00	2	23	2026-11-30 14:04:10.743
5315	1	24	0.00	2	24	2026-11-30 14:04:10.749
5316	1	25	0.00	2	25	2026-11-30 14:04:10.756
5317	1	26	0.00	2	26	2026-11-30 14:04:10.764
5318	1	27	0.00	2	27	2026-11-30 14:04:10.773
5319	1	28	0.00	2	28	2026-11-30 14:04:10.779
5320	1	29	0.00	2	29	2026-11-30 14:04:10.785
5321	1	30	0.00	2	30	2026-11-30 14:04:10.791
5322	1	31	0.00	2	31	2026-11-30 14:04:10.796
5323	1	32	0.00	2	32	2026-11-30 14:04:10.801
5324	1	33	0.00	2	33	2026-11-30 14:04:10.807
5325	1	34	0.00	2	34	2026-11-30 14:04:10.81
5326	1	35	0.00	2	35	2026-11-30 14:04:10.813
5327	1	36	0.00	2	36	2026-11-30 14:04:10.816
5328	1	37	0.00	2	37	2026-11-30 14:04:10.82
5329	1	38	0.00	2	38	2026-11-30 14:04:10.825
5330	1	39	0.00	2	39	2026-11-30 14:04:10.83
5331	1	40	0.00	2	40	2026-11-30 14:04:10.833
5332	1	41	0.00	2	41	2026-11-30 14:04:10.84
5333	1	42	0.00	2	42	2026-11-30 14:04:10.845
5334	1	43	0.00	2	43	2026-11-30 14:04:10.849
5335	1	44	0.00	2	44	2026-11-30 14:04:10.853
5336	1	45	0.00	2	45	2026-11-30 14:04:10.858
5337	1	46	0.00	2	46	2026-11-30 14:04:10.862
5338	1	47	0.00	2	47	2026-11-30 14:04:10.865
5339	1	48	0.00	2	48	2026-11-30 14:04:10.868
5340	1	49	0.00	2	49	2026-11-30 14:04:10.871
5341	1	50	0.00	2	50	2026-11-30 14:04:10.876
5342	1	51	0.00	2	51	2026-11-30 14:04:10.882
5343	1	52	0.00	2	52	2026-11-30 14:04:10.884
5344	1	53	0.00	2	53	2026-11-30 14:04:10.887
5345	1	54	0.00	2	54	2026-11-30 14:04:10.891
5346	1	55	0.00	2	55	2026-11-30 14:04:10.895
5347	1	56	0.00	2	56	2026-11-30 14:04:10.9
5348	1	57	0.00	2	57	2026-11-30 14:04:10.903
5349	1	58	0.00	2	58	2026-11-30 14:04:10.906
5350	1	59	0.00	2	59	2026-11-30 14:04:10.911
5351	1	60	0.00	2	60	2026-11-30 14:04:10.914
5352	1	61	0.00	2	61	2026-11-30 14:04:10.917
5353	1	62	0.00	2	62	2026-11-30 14:04:10.922
5354	1	63	0.00	2	63	2026-11-30 14:04:10.928
5355	1	64	0.00	2	64	2026-11-30 14:04:10.932
5356	1	65	0.00	2	65	2026-11-30 14:04:10.935
5357	1	66	0.00	2	66	2026-11-30 14:04:10.938
5358	1	67	0.00	2	67	2026-11-30 14:04:10.943
5359	1	68	0.00	2	68	2026-11-30 14:04:10.948
5360	1	69	0.00	2	69	2026-11-30 14:04:10.954
5361	1	70	0.00	2	70	2026-11-30 14:04:10.957
5362	1	71	0.00	2	71	2026-11-30 14:04:10.96
5363	1	72	0.00	2	72	2026-11-30 14:04:10.963
5364	1	73	0.00	2	73	2026-11-30 14:04:10.966
5365	1	74	0.00	2	74	2026-11-30 14:04:10.97
5366	1	75	0.00	2	75	2026-11-30 14:04:10.974
5367	1	76	0.00	2	76	2026-11-30 14:04:10.977
5368	1	77	0.00	2	77	2026-11-30 14:04:10.98
5369	1	78	0.00	2	78	2026-11-30 14:04:10.984
5370	1	79	0.00	2	79	2026-11-30 14:04:10.989
5371	1	80	0.00	2	80	2026-11-30 14:04:10.994
5372	1	81	0.00	2	81	2026-11-30 14:04:10.997
5373	1	82	0.00	2	82	2026-11-30 14:04:11.002
5374	1	83	0.00	2	83	2026-11-30 14:04:11.005
5375	1	84	0.00	2	84	2026-11-30 14:04:11.009
5376	1	85	0.00	2	85	2026-11-30 14:04:11.014
5377	1	86	0.00	2	86	2026-11-30 14:04:11.019
5378	1	87	0.00	2	87	2026-11-30 14:04:11.025
5379	1	88	0.00	2	88	2026-11-30 14:04:11.027
5380	1	89	0.00	2	89	2026-11-30 14:04:11.032
5381	1	90	0.00	2	90	2026-11-30 14:04:11.035
5382	1	91	0.00	2	91	2026-11-30 14:04:11.039
5383	1	92	0.00	2	92	2026-11-30 14:04:11.042
5384	1	93	0.00	2	93	2026-11-30 14:04:11.047
5385	1	94	0.00	2	94	2026-11-30 14:04:11.052
5386	1	95	0.00	2	95	2026-11-30 14:04:11.056
5387	1	96	0.00	2	96	2026-11-30 14:04:11.061
5388	1	97	0.00	2	97	2026-11-30 14:04:11.068
5389	1	98	0.00	2	98	2026-11-30 14:04:11.073
5390	1	99	0.00	2	99	2026-11-30 14:04:11.08
5391	1	100	0.00	2	100	2026-11-30 14:04:11.084
5392	1	101	0.00	2	101	2026-11-30 14:04:11.088
5393	1	102	0.00	2	102	2026-11-30 14:04:11.093
5394	1	103	0.00	2	103	2026-11-30 14:04:11.098
5395	1	104	0.00	2	104	2026-11-30 14:04:11.101
5396	1	105	0.00	2	105	2026-11-30 14:04:11.104
5397	1	106	0.00	2	106	2026-11-30 14:04:11.108
5398	1	107	0.00	2	107	2026-11-30 14:04:11.111
5399	1	108	0.00	2	108	2026-11-30 14:04:11.118
5400	1	109	0.00	2	109	2026-11-30 14:04:11.125
5401	1	110	0.00	2	110	2026-11-30 14:04:11.129
5402	1	111	0.00	2	111	2026-11-30 14:04:11.131
5403	1	112	0.00	2	112	2026-11-30 14:04:11.134
5404	1	113	0.00	2	113	2026-11-30 14:04:11.137
5405	1	114	0.00	2	114	2026-11-30 14:04:11.141
5406	1	115	0.00	2	115	2026-11-30 14:04:11.145
5407	1	116	0.00	2	116	2026-11-30 14:04:11.149
5408	1	117	0.00	2	117	2026-11-30 14:04:11.151
5409	1	118	0.00	2	118	2026-11-30 14:04:11.154
5410	1	119	0.00	2	119	2026-11-30 14:04:11.16
5411	1	120	0.00	2	120	2026-11-30 14:04:11.165
5412	1	121	0.00	2	121	2026-11-30 14:04:11.171
5413	1	122	0.00	2	122	2026-11-30 14:04:11.175
5414	1	123	0.00	2	123	2026-11-30 14:04:11.177
5415	1	124	0.00	2	124	2026-11-30 14:04:11.18
5416	1	125	0.00	2	125	2026-11-30 14:04:11.186
5417	1	126	0.00	2	126	2026-11-30 14:04:11.191
5418	1	127	0.00	2	127	2026-11-30 14:04:11.194
5419	1	128	0.00	2	128	2026-11-30 14:04:11.197
5420	1	129	0.00	2	129	2026-11-30 14:04:11.2
5421	1	130	0.00	2	130	2026-11-30 14:04:11.206
5422	1	131	0.00	2	131	2026-11-30 14:04:11.211
5423	1	132	0.00	2	132	2026-11-30 14:04:11.215
5424	1	133	0.00	2	133	2026-11-30 14:04:11.218
5425	1	134	0.00	2	134	2026-11-30 14:04:11.221
\.


--
-- Data for Name: championships; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.championships (id, season_id, name, description, points_table, status, created_at, updated_at, archived_at) FROM stdin;
1	1	DriftControl Demo Cup	\N	{"1": 100, "2": 88, "3": 77}	ACTIVE	2026-11-30 12:56:08.963	2026-11-30 12:56:08.963	\N
2	2	Кубок регионов 2025	Региональная серия прошлого сезона	{"1": 100, "2": 88, "3": 77}	COMPLETED	2026-11-30 12:56:20.739	2026-11-30 12:56:20.739	\N
\.


--
-- Data for Name: coaches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.coaches (id, full_name, phone, email, experience_years, created_at, updated_at) FROM stdin;
1	Александр Волков	\N	\N	8	2026-11-30 12:56:09.01	2026-11-30 14:03:45.35
2	Илья Смирнов	\N	\N	9	2026-11-30 12:56:09.027	2026-11-30 14:03:45.357
3	Денис Орлов	\N	\N	10	2026-11-30 12:56:09.034	2026-11-30 14:03:45.363
4	Павел Егоров	\N	\N	11	2026-11-30 12:56:09.048	2026-11-30 14:03:45.367
5	Михаил Крылов	\N	\N	12	2026-11-30 12:56:09.059	2026-11-30 14:03:45.374
\.


--
-- Data for Name: dba_backups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dba_backups (id, backup_type, file_path, size_bytes, checksum, status, verified_at, created_at) FROM stdin;
1	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796043432615_a2ef04cf-bf66-4493-8a3f-929c2f50ca8e.dump	203496	615c4cf5113dfe559883003e58d4b2d4d2d5f26c516da8d969189854e7a327eb	COMPLETED	\N	2026-11-30 12:57:12.958
2	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796043440689_209c870c-b7eb-47ce-99b6-2070875428f2.dump	204144	38f43890e473bb08c59a08eaf00769f2de703f5a3294484804ddd6e47a0bb3ca	COMPLETED	\N	2026-11-30 12:57:21.209
3	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796043443643_e3e5e2ce-033b-465f-bf6c-bf7fd4efac01.dump	205007	c25a3b57b0f2f29e90b2940075c14f06769bff4dbe4e20ae858b302809f512fc	COMPLETED	\N	2026-11-30 12:57:24.202
4	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796044654341_2cf44641-9aff-4b46-a0ee-f831407a99d8.dump	218926	0eb79d9b72e77362a45a202487b462199e299e2c47787ac8d87a1140aefa2067	COMPLETED	\N	2026-11-30 13:17:35.319
5	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796045007854_cfdb9b80-3ebe-4e77-b866-6c35d8e13978.dump	220970	da522abdf5e18d02b5bfde99b30222f048e0de946edc7aecf4951e02b1147437	COMPLETED	\N	2026-11-30 13:23:28.328
6	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796045509793_d1c2c001-7e0d-4643-a54b-b82fb0b7fd79.dump	223302	9b572da00f79fb2ad4724c5801b211fbc3879a8788b60453f8285546966a72da	COMPLETED	\N	2026-11-30 13:31:50.388
7	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796045982048_64b8ffbc-4f6c-4fb3-83b2-850bac11dcae.dump	225090	77b1a2c2a3141617d6566f794970bcb1494c0ee3be646f54242d4353b264448e	COMPLETED	\N	2026-11-30 13:39:42.812
8	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796046210081_f1edb342-9f2c-4006-93ab-02ec3c71549d.dump	223290	f62bec78ed2bbdce84c2194f652aaedbe9083a3802e9b000c9459161922a4b1d	COMPLETED	\N	2026-11-30 13:43:31.136
9	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796046439742_9529195a-835f-4729-8afa-1962997a055f.dump	228137	c6ee876726eadea04495f073a3512e098f13703bd8b1d42e752fa9959ac7621f	COMPLETED	\N	2026-11-30 13:47:20.208
10	FULL	C:\\Users\\hellt\\Downloads\\DriftControl\\backups\\driftcontrol_1796047451750_7217328f-bb61-4e51-8b95-91703213e58e.dump	231347	218a17dfc5c5e3b6ed64a49fedc48b5213f969bce0ab4c15b51ace5d45134e95	COMPLETED	\N	2026-11-30 14:04:12.372
\.


--
-- Data for Name: dba_maintenance_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dba_maintenance_jobs (id, job_name, status, message, started_at, finished_at) FROM stdin;
1	VACUUM_ANALYZE:applications	SUCCESS	VACUUM ANALYZE завершено	2026-11-29 12:56:20.746	2026-11-29 12:56:22.246
2	VACUUM_ANALYZE:audit_log	SUCCESS	VACUUM ANALYZE завершено	2026-11-28 12:56:20.746	2026-11-28 12:56:22.546
3	VACUUM_ANALYZE:stage_results	SUCCESS	VACUUM ANALYZE завершено	2026-11-27 12:56:20.746	2026-11-27 12:56:22.846
4	VACUUM_ANALYZE:qualification_scores	SUCCESS	VACUUM ANALYZE завершено	2026-11-26 12:56:20.746	2026-11-26 12:56:23.146
5	VACUUM_ANALYZE:drivers	SUCCESS	VACUUM ANALYZE завершено	2026-11-25 12:56:20.746	2026-11-25 12:56:23.446
6	VACUUM_ANALYZE:cars	SUCCESS	VACUUM ANALYZE завершено	2026-11-24 12:56:20.746	2026-11-24 12:56:23.746
7	VACUUM_ANALYZE:applications	SUCCESS	VACUUM ANALYZE завершено	2026-11-30 12:57:20.474	2026-11-30 12:57:20.487
8	VACUUM_ANALYZE:stage_results	SUCCESS	VACUUM ANALYZE завершено	2026-11-30 12:57:20.51	2026-11-30 12:57:20.523
\.


--
-- Data for Name: dba_metrics_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dba_metrics_history (id, metric, value, unit, recorded_at) FROM stdin;
\.


--
-- Data for Name: drivers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.drivers (id, user_id, first_name, last_name, birth_date, license_no, city, experience_years, is_profile_complete, created_at, updated_at, archived_at) FROM stdin;
17	33	Кирилл	Егоров	2001-05-16	DEMO-17	Москва	1	t	2026-11-30 12:56:10.039	2026-11-30 14:03:48.924	\N
18	34	Максим	Павлов	2002-06-17	DEMO-18	Санкт-Петербург	4	t	2026-11-30 12:56:10.087	2026-11-30 14:03:48.929	\N
19	35	Павел	Иванов	1985-07-18	DEMO-19	Казань	7	t	2026-11-30 12:56:10.19	2026-11-30 14:03:48.935	\N
20	36	Артём	Смирнов	1986-08-19	DEMO-20	Нижний Новгород	10	t	2026-11-30 12:56:10.33	2026-11-30 14:03:48.941	\N
22	38	Егор	Попов	1988-10-21	DEMO-22	Красноярск	4	t	2026-11-30 12:56:10.517	2026-11-30 14:03:48.95	\N
23	39	Сергей	Васильев	1989-11-22	DEMO-23	Сочи	7	t	2026-11-30 12:56:10.573	2026-11-30 14:03:48.955	\N
24	40	Роман	Петров	1990-12-23	DEMO-24	Самара	10	t	2026-11-30 12:56:10.632	2026-11-30 14:03:48.961	\N
25	41	Иван	Соколов	1991-01-24	DEMO-25	Москва	1	t	2026-11-30 12:56:10.722	2026-11-30 14:03:48.966	\N
26	42	Михаил	Михайлов	1992-02-25	DEMO-26	Санкт-Петербург	4	t	2026-11-30 12:56:10.86	2026-11-30 14:03:48.971	\N
28	44	Дмитрий	Фёдоров	1994-03-31	DEMO-28	Нижний Новгород	10	t	2026-11-30 12:56:11.01	2026-11-30 14:03:48.979	\N
29	45	Кирилл	Морозов	1995-05-01	DEMO-29	Екатеринбург	1	t	2026-11-30 12:56:11.082	2026-11-30 14:03:48.984	\N
30	46	Максим	Волков	1996-06-02	DEMO-30	Красноярск	4	t	2026-11-30 12:56:11.138	2026-11-30 14:03:48.988	\N
31	47	Павел	Алексеев	1997-07-03	DEMO-31	Сочи	7	t	2026-11-30 12:56:11.206	2026-11-30 14:03:48.992	\N
32	48	Артём	Лебедев	1998-08-04	DEMO-32	Самара	10	t	2026-11-30 12:56:11.262	2026-11-30 14:03:48.997	\N
34	50	Егор	Егоров	2000-10-06	DEMO-34	Санкт-Петербург	4	t	2026-11-30 12:56:11.377	2026-11-30 14:03:49.005	\N
35	51	Сергей	Павлов	2001-11-07	DEMO-35	Казань	7	t	2026-11-30 12:56:11.444	2026-11-30 14:03:49.01	\N
36	52	Роман	Иванов	2002-12-08	DEMO-36	Нижний Новгород	10	t	2026-11-30 12:56:11.514	2026-11-30 14:03:49.015	\N
38	54	Михаил	Кузнецов	1986-02-10	DEMO-38	Красноярск	4	t	2026-11-30 12:56:11.621	2026-11-30 14:03:49.023	\N
39	55	Никита	Попов	1987-03-11	DEMO-39	Сочи	7	t	2026-11-30 12:56:11.678	2026-11-30 14:03:49.027	\N
40	56	Дмитрий	Васильев	1988-04-12	DEMO-40	Самара	10	t	2026-11-30 12:56:11.737	2026-11-30 14:03:49.032	\N
41	57	Кирилл	Петров	1989-05-13	DEMO-41	Москва	1	t	2026-11-30 12:56:11.802	2026-11-30 14:03:49.036	\N
42	58	Максим	Соколов	1990-06-14	DEMO-42	Санкт-Петербург	4	t	2026-11-30 12:56:11.881	2026-11-30 14:03:49.042	\N
43	59	Павел	Михайлов	1991-07-15	DEMO-43	Казань	7	t	2026-11-30 12:56:11.952	2026-11-30 14:03:49.046	\N
45	61	Алексей	Фёдоров	1993-09-17	DEMO-45	Екатеринбург	1	t	2026-11-30 12:56:12.084	2026-11-30 14:03:49.054	\N
46	62	Егор	Морозов	1994-10-18	DEMO-46	Красноярск	4	t	2026-11-30 12:56:12.159	2026-11-30 14:03:49.058	\N
47	63	Сергей	Волков	1995-11-19	DEMO-47	Сочи	7	t	2026-11-30 12:56:12.213	2026-11-30 14:03:49.062	\N
48	64	Роман	Алексеев	1996-12-20	DEMO-48	Самара	10	t	2026-11-30 12:56:12.266	2026-11-30 14:03:49.066	\N
49	65	Иван	Лебедев	1997-01-21	DEMO-49	Москва	1	t	2026-11-30 12:56:12.31	2026-11-30 14:03:49.07	\N
50	66	Михаил	Семёнов	1998-02-22	DEMO-50	Санкт-Петербург	4	t	2026-11-30 12:56:12.357	2026-11-30 14:03:49.074	\N
52	68	Дмитрий	Павлов	2000-04-24	DEMO-52	Нижний Новгород	10	t	2026-11-30 12:56:12.503	2026-11-30 14:03:49.082	\N
53	69	Кирилл	Иванов	2001-05-25	DEMO-53	Екатеринбург	1	t	2026-11-30 12:56:12.554	2026-11-30 14:03:49.086	\N
54	70	Максим	Смирнов	2002-06-26	DEMO-54	Красноярск	4	t	2026-11-30 12:56:12.614	2026-11-30 14:03:49.091	\N
55	71	Павел	Кузнецов	1985-06-30	DEMO-55	Сочи	7	t	2026-11-30 12:56:12.686	2026-11-30 14:03:49.095	\N
57	73	Алексей	Васильев	1987-09-02	DEMO-57	Москва	1	t	2026-11-30 12:56:12.808	2026-11-30 14:03:49.104	\N
58	74	Егор	Петров	1988-10-03	DEMO-58	Санкт-Петербург	4	t	2026-11-30 12:56:12.858	2026-11-30 14:03:49.109	\N
59	75	Сергей	Соколов	1989-11-04	DEMO-59	Казань	7	t	2026-11-30 12:56:12.903	2026-11-30 14:03:49.113	\N
60	76	Роман	Михайлов	1990-12-05	DEMO-60	Нижний Новгород	10	t	2026-11-30 12:56:12.953	2026-11-30 14:03:49.118	\N
61	77	Иван	Новиков	1991-01-06	DEMO-61	Екатеринбург	1	t	2026-11-30 12:56:13.018	2026-11-30 14:03:49.122	\N
63	79	Никита	Морозов	1993-03-08	DEMO-63	Сочи	7	t	2026-11-30 12:56:13.126	2026-11-30 14:03:49.131	\N
64	80	Дмитрий	Волков	1994-04-09	DEMO-64	Самара	10	t	2026-11-30 12:56:13.184	2026-11-30 14:03:49.135	\N
65	81	Кирилл	Алексеев	1995-05-10	DEMO-65	Москва	1	t	2026-11-30 12:56:13.24	2026-11-30 14:03:49.139	\N
66	82	Максим	Лебедев	1996-06-11	DEMO-66	Санкт-Петербург	4	t	2026-11-30 12:56:13.295	2026-11-30 14:03:49.144	\N
67	83	Павел	Семёнов	1997-07-12	DEMO-67	Казань	7	t	2026-11-30 12:56:13.354	2026-11-30 14:03:49.147	\N
3	19	Никита	Смирнов	1987-03-02	DEMO-3	Казань	7	t	2026-11-30 12:56:09.239	2026-11-30 14:03:48.862	\N
4	20	Дмитрий	Кузнецов	1988-04-03	DEMO-4	Нижний Новгород	10	t	2026-11-30 12:56:09.295	2026-11-30 14:03:48.866	\N
5	21	Кирилл	Попов	1989-05-04	DEMO-5	Екатеринбург	1	t	2026-11-30 12:56:09.349	2026-11-30 14:03:48.871	\N
6	22	Максим	Васильев	1990-06-05	DEMO-6	Красноярск	4	t	2026-11-30 12:56:09.425	2026-11-30 14:03:48.876	\N
7	23	Павел	Петров	1991-07-06	DEMO-7	Сочи	7	t	2026-11-30 12:56:09.478	2026-11-30 14:03:48.88	\N
8	24	Артём	Соколов	1992-08-07	DEMO-8	Самара	10	t	2026-11-30 12:56:09.528	2026-11-30 14:03:48.884	\N
9	25	Алексей	Михайлов	1993-09-08	DEMO-9	Москва	1	t	2026-11-30 12:56:09.576	2026-11-30 14:03:48.889	\N
11	27	Сергей	Фёдоров	1995-11-10	DEMO-11	Казань	7	t	2026-11-30 12:56:09.682	2026-11-30 14:03:48.898	\N
12	28	Роман	Морозов	1996-12-11	DEMO-12	Нижний Новгород	10	t	2026-11-30 12:56:09.738	2026-11-30 14:03:48.902	\N
13	29	Иван	Волков	1997-01-12	DEMO-13	Екатеринбург	1	t	2026-11-30 12:56:09.804	2026-11-30 14:03:48.907	\N
14	30	Михаил	Алексеев	1998-02-13	DEMO-14	Красноярск	4	t	2026-11-30 12:56:09.863	2026-11-30 14:03:48.912	\N
15	31	Никита	Лебедев	1999-03-14	DEMO-15	Сочи	7	t	2026-11-30 12:56:09.914	2026-11-30 14:03:48.916	\N
85	101	Иван	Егоров	1997-01-03	DEMO-85	Екатеринбург	1	t	2026-11-30 12:56:14.473	2026-11-30 14:03:49.219	\N
86	102	Михаил	Павлов	1998-02-04	DEMO-86	Красноярск	4	t	2026-11-30 12:56:14.585	2026-11-30 14:03:49.223	\N
87	103	Никита	Иванов	1999-03-05	DEMO-87	Сочи	7	t	2026-11-30 12:56:14.693	2026-11-30 14:03:49.227	\N
88	104	Дмитрий	Смирнов	2000-04-06	DEMO-88	Самара	10	t	2026-11-30 12:56:14.758	2026-11-30 14:03:49.23	\N
89	105	Кирилл	Кузнецов	2001-05-07	DEMO-89	Москва	1	t	2026-11-30 12:56:14.824	2026-11-30 14:03:49.234	\N
91	107	Павел	Васильев	1985-07-09	DEMO-91	Казань	7	t	2026-11-30 12:56:14.942	2026-11-30 14:03:49.241	\N
92	108	Артём	Петров	1986-08-10	DEMO-92	Нижний Новгород	10	t	2026-11-30 12:56:14.989	2026-11-30 14:03:49.245	\N
93	109	Алексей	Соколов	1987-09-11	DEMO-93	Екатеринбург	1	t	2026-11-30 12:56:15.047	2026-11-30 14:03:49.249	\N
94	110	Егор	Михайлов	1988-10-12	DEMO-94	Красноярск	4	t	2026-11-30 12:56:15.115	2026-11-30 14:03:49.252	\N
95	111	Сергей	Новиков	1989-11-13	DEMO-95	Сочи	7	t	2026-11-30 12:56:15.17	2026-11-30 14:03:49.256	\N
96	112	Роман	Фёдоров	1990-12-14	DEMO-96	Самара	10	t	2026-11-30 12:56:15.222	2026-11-30 14:03:49.26	\N
98	114	Михаил	Волков	1992-02-16	DEMO-98	Санкт-Петербург	4	t	2026-11-30 12:56:15.333	2026-11-30 14:03:49.268	\N
99	115	Никита	Алексеев	1993-03-17	DEMO-99	Казань	7	t	2026-11-30 12:56:15.408	2026-11-30 14:03:49.272	\N
100	116	Дмитрий	Лебедев	1994-04-18	DEMO-100	Нижний Новгород	10	t	2026-11-30 12:56:15.477	2026-11-30 14:03:49.276	\N
101	117	Кирилл	Семёнов	1995-05-19	DEMO-101	Екатеринбург	1	t	2026-11-30 12:56:15.542	2026-11-30 14:03:49.281	\N
103	119	Павел	Павлов	1997-07-21	DEMO-103	Сочи	7	t	2026-11-30 12:56:15.696	2026-11-30 14:03:49.288	\N
104	120	Артём	Иванов	1998-08-22	DEMO-104	Самара	10	t	2026-11-30 12:56:15.792	2026-11-30 14:03:49.292	\N
105	121	Алексей	Смирнов	1999-09-23	DEMO-105	Москва	1	t	2026-11-30 12:56:15.866	2026-11-30 14:03:49.296	\N
106	122	Егор	Кузнецов	2000-10-24	DEMO-106	Санкт-Петербург	4	t	2026-11-30 12:56:15.944	2026-11-30 14:03:49.3	\N
107	123	Сергей	Попов	2001-11-25	DEMO-107	Казань	7	t	2026-11-30 12:56:16.023	2026-11-30 14:03:49.304	\N
108	124	Роман	Васильев	2002-12-26	DEMO-108	Нижний Новгород	10	t	2026-11-30 12:56:16.102	2026-11-30 14:03:49.308	\N
110	126	Михаил	Соколов	1986-02-01	DEMO-110	Красноярск	4	t	2026-11-30 12:56:16.216	2026-11-30 14:03:49.315	\N
111	127	Никита	Михайлов	1987-03-02	DEMO-111	Сочи	7	t	2026-11-30 12:56:16.262	2026-11-30 14:03:49.319	\N
112	128	Дмитрий	Новиков	1988-04-03	DEMO-112	Самара	10	t	2026-11-30 12:56:16.307	2026-11-30 14:03:49.323	\N
113	129	Кирилл	Фёдоров	1989-05-04	DEMO-113	Москва	1	t	2026-11-30 12:56:16.353	2026-11-30 14:03:49.326	\N
114	130	Максим	Морозов	1990-06-05	DEMO-114	Санкт-Петербург	4	t	2026-11-30 12:56:16.402	2026-11-30 14:03:49.331	\N
115	131	Павел	Волков	1991-07-06	DEMO-115	Казань	7	t	2026-11-30 12:56:16.452	2026-11-30 14:03:49.335	\N
117	133	Алексей	Лебедев	1993-09-08	DEMO-117	Екатеринбург	1	t	2026-11-30 12:56:16.563	2026-11-30 14:03:49.342	\N
118	134	Егор	Семёнов	1994-10-09	DEMO-118	Красноярск	4	t	2026-11-30 12:56:16.626	2026-11-30 14:03:49.346	\N
119	135	Сергей	Егоров	1995-11-10	DEMO-119	Сочи	7	t	2026-11-30 12:56:16.693	2026-11-30 14:03:49.35	\N
120	136	Роман	Павлов	1996-12-11	DEMO-120	Самара	10	t	2026-11-30 12:56:16.792	2026-11-30 14:03:49.354	\N
121	137	Иван	Иванов	1997-01-12	DEMO-121	Москва	1	t	2026-11-30 12:56:16.865	2026-11-30 14:03:49.358	\N
122	138	Михаил	Смирнов	1998-02-13	DEMO-122	Санкт-Петербург	4	t	2026-11-30 12:56:16.974	2026-11-30 14:03:49.362	\N
124	140	Дмитрий	Попов	2000-04-15	DEMO-124	Нижний Новгород	10	t	2026-11-30 12:56:17.106	2026-11-30 14:03:49.37	\N
125	141	Кирилл	Васильев	2001-05-16	DEMO-125	Екатеринбург	1	t	2026-11-30 12:56:17.171	2026-11-30 14:03:49.375	\N
126	142	Максим	Петров	2002-06-17	DEMO-126	Красноярск	4	t	2026-11-30 12:56:17.231	2026-11-30 14:03:49.379	\N
127	143	Павел	Соколов	1985-07-18	DEMO-127	Сочи	7	t	2026-11-30 12:56:17.296	2026-11-30 14:03:49.383	\N
128	144	Артём	Михайлов	1986-08-19	DEMO-128	Самара	10	t	2026-11-30 12:56:17.348	2026-11-30 14:03:49.387	\N
130	146	Егор	Фёдоров	1988-10-21	DEMO-130	Санкт-Петербург	4	t	2026-11-30 12:56:17.435	2026-11-30 14:03:49.394	\N
131	147	Сергей	Морозов	1989-11-22	DEMO-131	Казань	7	t	2026-11-30 12:56:17.498	2026-11-30 14:03:49.404	\N
132	148	Роман	Волков	1990-12-23	DEMO-132	Нижний Новгород	10	t	2026-11-30 12:56:17.558	2026-11-30 14:03:49.408	\N
133	149	Иван	Алексеев	1991-01-24	DEMO-133	Екатеринбург	1	t	2026-11-30 12:56:17.611	2026-11-30 14:03:49.412	\N
134	150	Михаил	Лебедев	1992-02-25	DEMO-134	Красноярск	4	t	2026-11-30 12:56:17.663	2026-11-30 14:03:49.416	\N
70	86	Егор	Иванов	2000-10-15	DEMO-70	Красноярск	4	t	2026-11-30 12:56:13.554	2026-11-30 14:03:49.159	\N
72	88	Роман	Кузнецов	2002-12-17	DEMO-72	Самара	10	t	2026-11-30 12:56:13.652	2026-11-30 14:03:49.167	\N
73	89	Иван	Попов	1985-01-18	DEMO-73	Москва	1	t	2026-11-30 12:56:13.703	2026-11-30 14:03:49.17	\N
74	90	Михаил	Васильев	1986-02-19	DEMO-74	Санкт-Петербург	4	t	2026-11-30 12:56:13.763	2026-11-30 14:03:49.174	\N
75	91	Никита	Петров	1987-03-20	DEMO-75	Казань	7	t	2026-11-30 12:56:13.825	2026-11-30 14:03:49.178	\N
76	92	Дмитрий	Соколов	1988-04-21	DEMO-76	Нижний Новгород	10	t	2026-11-30 12:56:13.89	2026-11-30 14:03:49.182	\N
78	94	Максим	Новиков	1990-06-23	DEMO-78	Красноярск	4	t	2026-11-30 12:56:14.018	2026-11-30 14:03:49.19	\N
79	95	Павел	Фёдоров	1991-07-24	DEMO-79	Сочи	7	t	2026-11-30 12:56:14.105	2026-11-30 14:03:49.194	\N
80	96	Артём	Морозов	1992-08-25	DEMO-80	Самара	10	t	2026-11-30 12:56:14.163	2026-11-30 14:03:49.198	\N
81	97	Алексей	Волков	1993-09-26	DEMO-81	Москва	1	t	2026-11-30 12:56:14.219	2026-11-30 14:03:49.202	\N
82	98	Егор	Алексеев	1994-09-30	DEMO-82	Санкт-Петербург	4	t	2026-11-30 12:56:14.283	2026-11-30 14:03:49.206	\N
83	99	Сергей	Лебедев	1995-11-01	DEMO-83	Казань	7	t	2026-11-30 12:56:14.343	2026-11-30 14:03:49.21	\N
90	106	Максим	Попов	2002-06-08	DEMO-90	Санкт-Петербург	4	t	2026-11-30 12:56:14.884	2026-11-30 14:03:49.237	\N
97	113	Иван	Морозов	1991-01-15	DEMO-97	Москва	1	t	2026-11-30 12:56:15.279	2026-11-30 14:03:49.264	\N
102	118	Максим	Егоров	1996-06-20	DEMO-102	Красноярск	4	t	2026-11-30 12:56:15.627	2026-11-30 14:03:49.284	\N
109	125	Иван	Петров	1984-12-31	DEMO-109	Екатеринбург	1	t	2026-11-30 12:56:16.163	2026-11-30 14:03:49.312	\N
116	132	Артём	Алексеев	1992-08-07	DEMO-116	Нижний Новгород	10	t	2026-11-30 12:56:16.504	2026-11-30 14:03:49.338	\N
123	139	Никита	Кузнецов	1999-03-14	DEMO-123	Казань	7	t	2026-11-30 12:56:17.033	2026-11-30 14:03:49.366	\N
129	145	Алексей	Новиков	1987-09-20	DEMO-129	Москва	1	t	2026-11-30 12:56:17.386	2026-11-30 14:03:49.391	\N
1	17	Иван	Павлов	1984-12-31	DEMO-1	Москва	1	t	2026-11-30 12:56:09.083	2026-11-30 14:03:48.852	\N
2	18	Михаил	Иванов	1986-02-01	DEMO-2	Санкт-Петербург	4	t	2026-11-30 12:56:09.183	2026-11-30 14:03:48.858	\N
10	26	Егор	Новиков	1994-10-09	DEMO-10	Санкт-Петербург	4	t	2026-11-30 12:56:09.628	2026-11-30 14:03:48.893	\N
16	32	Дмитрий	Семёнов	2000-04-15	DEMO-16	Самара	10	t	2026-11-30 12:56:09.96	2026-11-30 14:03:48.92	\N
21	37	Алексей	Кузнецов	1987-09-20	DEMO-21	Екатеринбург	1	t	2026-11-30 12:56:10.433	2026-11-30 14:03:48.945	\N
27	43	Никита	Новиков	1993-03-26	DEMO-27	Казань	7	t	2026-11-30 12:56:10.941	2026-11-30 14:03:48.975	\N
33	49	Алексей	Семёнов	1999-09-05	DEMO-33	Москва	1	t	2026-11-30 12:56:11.325	2026-11-30 14:03:49.001	\N
37	53	Иван	Смирнов	1985-01-09	DEMO-37	Екатеринбург	1	t	2026-11-30 12:56:11.565	2026-11-30 14:03:49.019	\N
44	60	Артём	Новиков	1992-08-16	DEMO-44	Нижний Новгород	10	t	2026-11-30 12:56:12.023	2026-11-30 14:03:49.05	\N
51	67	Никита	Егоров	1999-03-23	DEMO-51	Казань	7	t	2026-11-30 12:56:12.432	2026-11-30 14:03:49.078	\N
56	72	Артём	Попов	1986-08-01	DEMO-56	Самара	10	t	2026-11-30 12:56:12.747	2026-11-30 14:03:49.1	\N
62	78	Михаил	Фёдоров	1992-02-07	DEMO-62	Красноярск	4	t	2026-11-30 12:56:13.072	2026-11-30 14:03:49.126	\N
68	84	Артём	Егоров	1998-08-13	DEMO-68	Нижний Новгород	10	t	2026-11-30 12:56:13.413	2026-11-30 14:03:49.151	\N
69	85	Алексей	Павлов	1999-09-14	DEMO-69	Екатеринбург	1	t	2026-11-30 12:56:13.484	2026-11-30 14:03:49.155	\N
71	87	Сергей	Смирнов	2001-11-16	DEMO-71	Сочи	7	t	2026-11-30 12:56:13.605	2026-11-30 14:03:49.163	\N
77	93	Кирилл	Михайлов	1989-05-22	DEMO-77	Екатеринбург	1	t	2026-11-30 12:56:13.949	2026-11-30 14:03:49.186	\N
84	100	Роман	Семёнов	1996-12-02	DEMO-84	Нижний Новгород	10	t	2026-11-30 12:56:14.396	2026-11-30 14:03:49.215	\N
\.


--
-- Data for Name: emergency_access_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.emergency_access_requests (id, initiator_id, approver_id, reason, status, expires_at, activated_at, created_at) FROM stdin;
\.


--
-- Data for Name: import_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.import_jobs (id, owner_id, status, total_rows, processed_rows, error_count, created_at, started_at, finished_at) FROM stdin;
1	5	FAILED	24	0	2	2026-11-30 12:56:24.745+00	2026-11-28 12:56:20.746+00	2026-11-28 12:56:24.746+00
2	5	READY	12	0	0	2026-11-30 12:56:24.764+00	\N	\N
\.


--
-- Data for Name: import_rows; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.import_rows (id, import_job_id, row_number, stage_id, driver_id, car_id, car_number, error, created_at) FROM stdin;
1	1	2	4	71	71	300	\N	2026-11-30 12:56:24.745+00
2	1	3	4	72	72	301	\N	2026-11-30 12:56:24.745+00
3	1	4	4	73	73	302	\N	2026-11-30 12:56:24.745+00
4	1	5	4	74	74	303	\N	2026-11-30 12:56:24.745+00
5	1	6	4	75	75	304	\N	2026-11-30 12:56:24.745+00
6	1	7	4	76	76	305	\N	2026-11-30 12:56:24.745+00
7	1	8	4	77	77	306	\N	2026-11-30 12:56:24.745+00
8	1	9	4	78	78	307	Автомобиль не принадлежит пилоту	2026-11-30 12:56:24.745+00
9	1	10	4	79	79	308	\N	2026-11-30 12:56:24.745+00
10	1	11	4	80	80	309	\N	2026-11-30 12:56:24.745+00
11	1	12	4	81	81	310	\N	2026-11-30 12:56:24.745+00
12	1	13	4	82	82	311	\N	2026-11-30 12:56:24.745+00
13	1	14	4	83	83	312	\N	2026-11-30 12:56:24.745+00
14	1	15	4	84	84	313	\N	2026-11-30 12:56:24.745+00
15	1	16	4	85	85	314	\N	2026-11-30 12:56:24.745+00
16	1	17	4	86	86	315	Неизвестная лицензия пилота	2026-11-30 12:56:24.745+00
17	1	18	4	87	87	316	\N	2026-11-30 12:56:24.745+00
18	1	19	4	88	88	317	\N	2026-11-30 12:56:24.745+00
19	1	20	4	89	89	318	\N	2026-11-30 12:56:24.745+00
20	1	21	4	90	90	319	\N	2026-11-30 12:56:24.745+00
21	1	22	4	91	91	320	\N	2026-11-30 12:56:24.745+00
22	1	23	4	92	92	321	\N	2026-11-30 12:56:24.745+00
23	1	24	4	93	93	322	\N	2026-11-30 12:56:24.745+00
24	1	25	4	94	94	323	\N	2026-11-30 12:56:24.745+00
25	2	2	4	71	71	300	\N	2026-11-30 12:56:24.764+00
26	2	3	4	72	72	301	\N	2026-11-30 12:56:24.764+00
27	2	4	4	73	73	302	\N	2026-11-30 12:56:24.764+00
28	2	5	4	74	74	303	\N	2026-11-30 12:56:24.764+00
29	2	6	4	75	75	304	\N	2026-11-30 12:56:24.764+00
30	2	7	4	76	76	305	\N	2026-11-30 12:56:24.764+00
31	2	8	4	77	77	306	\N	2026-11-30 12:56:24.764+00
32	2	9	4	78	78	307	\N	2026-11-30 12:56:24.764+00
33	2	10	4	79	79	308	\N	2026-11-30 12:56:24.764+00
34	2	11	4	80	80	309	\N	2026-11-30 12:56:24.764+00
35	2	12	4	81	81	310	\N	2026-11-30 12:56:24.764+00
36	2	13	4	82	82	311	\N	2026-11-30 12:56:24.764+00
\.


--
-- Data for Name: judge_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.judge_assignments (id, stage_id, judge_user_id, assigned_at) FROM stdin;
1	1	9	2026-11-30 12:56:17.753+00
2	1	10	2026-11-30 12:56:17.872+00
3	1	11	2026-11-30 12:56:17.988+00
4	1	12	2026-11-30 12:56:18.133+00
5	1	13	2026-11-30 12:56:18.243+00
6	4	14	2026-11-30 12:56:18.413+00
7	4	15	2026-11-30 12:56:18.428+00
8	4	16	2026-11-30 12:56:18.441+00
9	6	10	2026-11-30 12:56:20.712+00
10	6	11	2026-11-30 12:56:20.718+00
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permissions (id, code, object, action) FROM stdin;
1	account.read_own	account	read_own
2	account.update_own	account	update_own
3	dashboard.read	dashboard	read
4	access_matrix.read	access_matrix	read
5	dba.health.read	dba	health.read
6	dba.backup.manage	dba	backup.manage
7	dba.maintenance.manage	dba	maintenance.manage
8	dba.performance.read	dba	performance.read
9	dba.sessions.manage	dba	sessions.manage
10	dba.privileges.read	dba	privileges.read
11	dba.audit.read	dba	audit.read
12	dba.breakglass.manage	dba	breakglass.manage
13	dba.migrations.read	dba	migrations.read
14	championship.read	championship	read
15	stage.read	stage	read
16	stage.close	stage	close
17	application.read	application	read
18	score.edit_after_close	score	edit_after_close
19	result.publish	result	publish
20	team.read	team	read
21	report.read	report	read
22	dictionary.manage	dictionary	manage
23	audit.read	audit	read
24	stage.create	stage	create
25	stage.update	stage	update
26	stage.publish	stage	publish
27	judge.assign	judge	assign
28	application.approve	application	approve
29	application.reject	application	reject
30	import.manage	import	manage
31	stage.read_assigned	stage	read_assigned
32	application.read_assigned	application	read_assigned
33	score.edit_assigned	score	edit_assigned
34	stage.read_available	stage	read_available
35	application.read_own	application	read_own
36	application.create	application	create
37	application.update_own	application	update_own
38	application.withdraw_own	application	withdraw_own
39	driver.update_own	driver	update_own
40	car.read_own	car	read_own
41	car.write_own	car	write_own
42	result.read_own	result	read_own
43	public_results.read	public_results	read
44	ticket.manage	ticket	manage
45	ticket.book_own	ticket	book_own
\.


--
-- Data for Name: qualification_scores; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.qualification_scores (id, stage_id, application_id, judge_user_id, score, reason, created_at, updated_at) FROM stdin;
27	1	79	10	91.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.917+00	2026-11-30 14:03:48.735427+00
28	1	91	10	98.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.922+00	2026-11-30 14:03:48.737917+00
29	1	103	10	74.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.928+00	2026-11-30 14:03:48.740771+00
30	1	115	10	81.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.935+00	2026-11-30 14:03:48.743372+00
31	1	127	10	88.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.942+00	2026-11-30 14:03:48.745989+00
32	1	139	10	95.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.948+00	2026-11-30 14:03:48.748629+00
33	1	151	10	71.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.953+00	2026-11-30 14:03:48.751136+00
34	1	163	10	78.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.958+00	2026-11-30 14:03:48.753469+00
35	1	175	10	85.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.961+00	2026-11-30 14:03:48.75579+00
36	1	187	10	92.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.965+00	2026-11-30 14:03:48.758236+00
37	1	199	10	99.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.969+00	2026-11-30 14:03:48.760739+00
38	1	211	10	75.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.972+00	2026-11-30 14:03:48.762993+00
40	1	235	10	89.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.983+00	2026-11-30 14:03:48.768663+00
1	1	7	9	79.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.762+00	2026-11-30 14:03:48.565703+00
43	1	31	11	95.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.032+00	2026-11-30 14:03:48.673515+00
4	1	43	9	100.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.777+00	2026-11-30 14:03:48.573506+00
5	1	55	9	76.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.782+00	2026-11-30 14:03:48.576219+00
22	1	19	10	87.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.892+00	2026-11-30 14:03:48.722615+00
2	1	19	9	86.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.769+00	2026-11-30 14:03:48.568121+00
42	1	19	11	88.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.022+00	2026-11-30 14:03:48.671023+00
3	1	31	9	93.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.773+00	2026-11-30 14:03:48.570914+00
26	1	67	10	84.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.911+00	2026-11-30 14:03:48.732627+00
6	1	67	9	83.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.788+00	2026-11-30 14:03:48.57868+00
7	1	79	9	90.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.796+00	2026-11-30 14:03:48.580773+00
8	1	91	9	97.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.803+00	2026-11-30 14:03:48.583101+00
9	1	103	9	73.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.809+00	2026-11-30 14:03:48.585302+00
10	1	115	9	80.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.813+00	2026-11-30 14:03:48.587503+00
11	1	127	9	87.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.817+00	2026-11-30 14:03:48.58998+00
12	1	139	9	94.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.823+00	2026-11-30 14:03:48.592231+00
13	1	151	9	70.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.829+00	2026-11-30 14:03:48.594622+00
14	1	163	9	77.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.833+00	2026-11-30 14:03:48.596823+00
15	1	175	9	84.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.837+00	2026-11-30 14:03:48.598784+00
16	1	187	9	91.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.84+00	2026-11-30 14:03:48.600951+00
17	1	199	9	98.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.844+00	2026-11-30 14:03:48.603215+00
18	1	211	9	74.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.847+00	2026-11-30 14:03:48.605309+00
19	1	223	9	81.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.855+00	2026-11-30 14:03:48.607647+00
20	1	235	9	88.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.863+00	2026-11-30 14:03:48.610027+00
41	1	7	11	81.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.011+00	2026-11-30 14:03:48.668693+00
23	1	31	10	94.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.898+00	2026-11-30 14:03:48.725105+00
24	1	43	10	70.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.902+00	2026-11-30 14:03:48.727655+00
44	1	43	11	71.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.043+00	2026-11-30 14:03:48.676143+00
25	1	55	10	77.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.906+00	2026-11-30 14:03:48.730287+00
45	1	55	11	78.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.054+00	2026-11-30 14:03:48.678419+00
52	1	139	11	96.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.093+00	2026-11-30 14:03:48.695381+00
53	1	151	11	72.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.098+00	2026-11-30 14:03:48.697741+00
54	1	163	11	79.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.102+00	2026-11-30 14:03:48.700112+00
55	1	175	11	86.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.105+00	2026-11-30 14:03:48.702243+00
56	1	187	11	93.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.109+00	2026-11-30 14:03:48.704512+00
57	1	199	11	100.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.112+00	2026-11-30 14:03:48.707043+00
58	1	211	11	76.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.117+00	2026-11-30 14:03:48.709614+00
59	1	223	11	83.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.121+00	2026-11-30 14:03:48.712265+00
60	1	235	11	90.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.125+00	2026-11-30 14:03:48.714653+00
81	1	7	13	83.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.249+00	2026-11-30 14:03:48.508629+00
82	1	19	13	90.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.254+00	2026-11-30 14:03:48.513746+00
83	1	31	13	97.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.262+00	2026-11-30 14:03:48.516863+00
66	1	67	12	86.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.169+00	2026-11-30 14:03:48.627825+00
67	1	79	12	93.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.172+00	2026-11-30 14:03:48.630117+00
68	1	91	12	100.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.176+00	2026-11-30 14:03:48.632866+00
69	1	103	12	76.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.179+00	2026-11-30 14:03:48.635219+00
70	1	115	12	83.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.184+00	2026-11-30 14:03:48.637869+00
71	1	127	12	90.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.188+00	2026-11-30 14:03:48.640481+00
72	1	139	12	97.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.192+00	2026-11-30 14:03:48.643003+00
73	1	151	12	73.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.205+00	2026-11-30 14:03:48.645601+00
74	1	163	12	80.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.211+00	2026-11-30 14:03:48.647931+00
75	1	175	12	87.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.216+00	2026-11-30 14:03:48.650788+00
76	1	187	12	94.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.22+00	2026-11-30 14:03:48.65333+00
77	1	199	12	70.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.225+00	2026-11-30 14:03:48.655807+00
78	1	211	12	77.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.23+00	2026-11-30 14:03:48.658204+00
79	1	223	12	84.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.234+00	2026-11-30 14:03:48.660461+00
80	1	235	12	91.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.239+00	2026-11-30 14:03:48.663014+00
47	1	79	11	92.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.07+00	2026-11-30 14:03:48.684158+00
48	1	91	11	99.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.075+00	2026-11-30 14:03:48.686566+00
49	1	103	11	75.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.079+00	2026-11-30 14:03:48.688677+00
84	1	43	13	73.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.27+00	2026-11-30 14:03:48.519865+00
85	1	55	13	80.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.277+00	2026-11-30 14:03:48.52228+00
86	1	67	13	87.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.282+00	2026-11-30 14:03:48.524692+00
87	1	79	13	94.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.288+00	2026-11-30 14:03:48.527325+00
88	1	91	13	70.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.295+00	2026-11-30 14:03:48.530112+00
89	1	103	13	77.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.301+00	2026-11-30 14:03:48.532448+00
90	1	115	13	84.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.306+00	2026-11-30 14:03:48.534925+00
61	1	7	12	82.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.143+00	2026-11-30 14:03:48.615225+00
62	1	19	12	89.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.148+00	2026-11-30 14:03:48.617513+00
63	1	31	12	96.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.153+00	2026-11-30 14:03:48.620421+00
50	1	115	11	82.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.084+00	2026-11-30 14:03:48.690682+00
65	1	55	12	79.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.164+00	2026-11-30 14:03:48.625425+00
51	1	127	11	89.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.088+00	2026-11-30 14:03:48.693063+00
95	1	175	13	88.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.346+00	2026-11-30 14:03:48.546889+00
96	1	187	13	95.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.358+00	2026-11-30 14:03:48.549329+00
97	1	199	13	71.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.371+00	2026-11-30 14:03:48.552005+00
98	1	211	13	78.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.378+00	2026-11-30 14:03:48.554615+00
99	1	223	13	85.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.384+00	2026-11-30 14:03:48.556926+00
100	1	235	13	92.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.395+00	2026-11-30 14:03:48.55947+00
64	1	43	12	72.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.158+00	2026-11-30 14:03:48.622894+00
46	1	67	11	85.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.064+00	2026-11-30 14:03:48.681707+00
21	1	7	10	80.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.887+00	2026-11-30 14:03:48.720131+00
39	1	223	10	82.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:17.978+00	2026-11-30 14:03:48.766144+00
91	1	127	13	91.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.31+00	2026-11-30 14:03:48.537396+00
92	1	139	13	98.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.315+00	2026-11-30 14:03:48.539867+00
93	1	151	13	74.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.323+00	2026-11-30 14:03:48.542328+00
94	1	163	13	81.00	Демонстрационная оценка квалификационного заезда	2026-11-30 12:56:18.334+00	2026-11-30 14:03:48.544531+00
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.refresh_tokens (id, user_id, token_hash, expires_at, revoked_at, ip, user_agent, created_at) FROM stdin;
1	17	42a006b8c6548c670155aa1aa8fd60e639ddf4bce1e9e60a9ef03d14e599fffd	2026-12-07 12:57:09.989	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:09.99
2	5	d49a39d52aca3e5340385f6ebaf542a9e886911cdd9a8bfe814c73097ee8c54e	2026-12-07 12:57:09.995	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:09.997
3	1	0b5cf43005e5950ca188ac9f854add4bffb48fa31472f37ba3df9e32725ecce8	2026-12-07 12:57:10.021	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.023
4	2	83ec382c0c0c672995e5227eeca12e215a1eae157e27ca95d0feb8036e3cbe5f	2026-12-07 12:57:10.023	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.024
5	9	d1c43f3b6ce078248f9845adddc164093aa5722b5344c2cb03247cb0e7bfc18f	2026-12-07 12:57:10.101	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.102
6	3	bfbd2c936891c6306d41f37ea806effe8d8bdcf36376f893d779e28a5d4895a8	2026-12-07 12:57:10.109	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.11
7	10	071bd4cca07d2ef3e3cc922d6879a04f4fbe754135b41c01ff8767232dc639e7	2026-12-07 12:57:10.123	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:10.125
8	1	4e1a5c1acf73e9d017849d882f10bacaf1bde24dcbea2302dfb2ffdac0c11c3d	2026-12-07 12:57:20.36	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT; Windows NT 10.0; ru-RU) WindowsPowerShell/5.1.26100.9818	2026-11-30 12:57:20.36
9	17	1884302c5fad61e19896b05b71d6a17b8b2a0950ab8e982407976293953c2826	2026-12-07 12:57:21.585	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.586
10	9	8ac84bc2155b9444bbdcef14a8f9b2f703e9f3a27e904b9acc6a93e939448ae3	2026-12-07 12:57:21.985	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:21.987
11	5	cfe1c5246e0236854ce94b2f61de759afc68a58a824c8ce9e6d56e203e34f110	2026-12-07 12:57:22.434	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.435
12	3	6e52f779ffbe21dd89a8abfa7238f36e16d680ac9472899657fd33d7d05adc0d	2026-12-07 12:57:22.886	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:22.887
13	1	fb4db29aa3cf3dd47335101fbd9bdc649fcf097ab042adc45bd9b79d1c688c5b	2026-12-07 12:57:23.358	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:23.358
14	5	1426119fd9d2596f519ba305fbe63b4c92cbb76f56828043e2d9a7f87ff9cb5a	2026-12-07 12:57:34.066	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:34.067
15	3	228e0a7ce7d24bb08d95962cb4153bbfaf06751de02b83b6862dc3b75d98ae1e	2026-12-07 12:57:39.405	\N	::ffff:127.0.0.1	node	2026-11-30 12:57:39.406
16	5	1b0294b8f455fba3a0ac971d30737f27d555ac57bdddfdf0d76d5d4358a42d50	2026-12-07 12:58:04.499	\N	::ffff:127.0.0.1	node	2026-11-30 12:58:04.501
17	3	219ec463bea480a4a1f4467a00ddebb632d3f39dd87b68296fafdf90e2f6a895	2026-12-07 12:58:32.199	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:58:32.2
18	5	b5fa7f329ea1128f0be7c02c79147a383482ebad7d7e363d8a2db7eae39f36af	2026-12-07 12:58:48.964	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:58:48.965
19	9	dba2dd6a287e556f6a9c9f1955bdff027aae48a8012b0d666e41dfc64ce20513	2026-12-07 12:58:59.166	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:58:59.168
20	17	5c8ec8257c1682400b0ad0736efde5844db639166a3a298e0d8af728855af4ae	2026-12-07 12:59:05.822	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:59:05.823
21	1	4fb1f04504195cf2a17936a83bec471c3f49ab6e4bba72bf01ebf0c9b74d45ba	2026-12-07 12:59:18.048	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:59:18.05
22	3	7eb5a8f32ea969fd9a255359c56c00efb4a0fdba5d81d99939eab8d52b48651e	2026-12-07 12:59:41.806	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 12:59:41.807
23	5	79663804a0b82be6fa6c29c34edb734fc943315e32f81fc18f7630d48b19604b	2026-12-07 13:00:01.055	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:01.056
24	9	cefb2c6b64a65548230a0dddb3cd0f91e23af318f3cede6eb4de3fb7adea97e6	2026-12-07 13:00:10.827	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:10.828
25	17	2d7d7226fe800091567ce1365fdcfabbe5243cc6689a8af7ddf705bbb7a7724d	2026-12-07 13:00:17.271	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:17.272
26	1	4d619257e827fd13adb631cf4e5c033b16e8680f27f3312770d07e105afaa571	2026-12-07 13:00:28.418	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:00:28.419
27	3	51b5731bfdd99bf336669f33598e4f56fc9e36a0185618e1060254208bd6d242	2026-12-07 13:03:28.26	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:03:28.261
28	5	e94d33130fbf157ae4189890f91d21b47598359663eb0b28e80fb03eb8f19f68	2026-12-07 13:03:46.323	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:03:46.325
29	9	ba46792737cfb4a57bbb96b4bd38cfe50a694c89c1e15a2a57119560a34c0300	2026-12-07 13:03:56.802	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:03:56.804
30	17	4147a0e0f32588d64c3540b2eaa35a326096e0eaac137ba6b74cf61edadfcf8c	2026-12-07 13:04:05.261	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:04:05.263
31	1	c4d6e81eb04a7720f532bbaf9b2ed783d67e256afaec613f2c8f4e081e4e14cf	2026-12-07 13:04:20.984	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:04:20.986
32	5	72d158047d4bc6ce5444bc9351d72b1167ce30b6b849f6bdfd3f2f64666b38c7	2026-12-07 13:04:41.243	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:04:41.245
33	5	6a739682eb3fed575b22caef3e3b5614369ea3c64bde249b7c695b65b803681b	2026-12-07 13:17:27.736	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.737
34	17	432750e09124ca261cae3c312869f73acafdac340b6acd8b48b9cdbf0bcb4d9b	2026-12-07 13:17:27.742	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.747
35	2	1c45b9e53d441fa4f43dcd7d74a19df62ca74fd1e05ccd3e4bb63c84773c90b2	2026-12-07 13:17:27.741	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.742
36	3	adefd0558c49a6392011fbf58a6ec64837491d01a237efe967a236f6f560bcf9	2026-12-07 13:17:27.779	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:27.78
37	1	5e1743c55d0345e882298f2ea86b6ee3ba30d5d1bb80c7e6edf08d985f7d186a	2026-12-07 13:17:28.189	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.19
38	9	ad3db6bf5be1a7be4c9ff9f4a20be6c91958523774f21cbba33d651eafcfac7c	2026-12-07 13:17:28.212	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.214
39	10	4adb87c7ee6abf5bd2ec721bb44ac1b012b91675627ad1d575459bf4881981e7	2026-12-07 13:17:28.215	\N	::ffff:127.0.0.1	node	2026-11-30 13:17:28.216
40	3	605808dcc67ce3ab3012ee37313add09738fddd0b62f960c14841ee39eab226b	2026-12-07 13:18:01.564	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:01.565
41	5	77a4031fd1e3ce517d1112bbe27f9af46384a920b14a362c1a44370b8ffb9db2	2026-12-07 13:18:18.885	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:18.887
44	1	24bbc1a59257e67bdbdfaadd29577100b08bcfb32c5d97f730b9d544ef981151	2026-12-07 13:18:59.564	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:59.566
47	5	c6cfc4c2b25c46c0608c146596bcf555bd77c3171e3312a19e31e637357f51d9	2026-12-07 13:19:52.372	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:19:52.374
42	9	25de62c7d2b9590351669d7a4eb71999cd8d71a13b02169e29e049c2104379d4	2026-12-07 13:18:35.355	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:35.357
43	17	9211b6c6f07ba23087a40cd0aaa394e4947133a85649d96dea399305b1d29ada	2026-12-07 13:18:44.451	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:18:44.452
45	3	87d4db93859870b36b9c1b3ed3ca0ad7aefd3f4963c10f7091d18bcfc0c55f85	2026-12-07 13:19:28.815	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:19:28.817
48	9	66f984a9704fd08ba24fedafccb1c9440c0f3d82e64593a426b5e4102a63240e	2026-12-07 13:20:09.544	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:20:09.545
49	17	acb67bba4aacecfd7dfe21e299c4681e8ab2c708cb4147fabd4209428b1608f5	2026-12-07 13:20:19.243	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:20:19.244
46	1	d1aaee0fdbca9a6ebd49a9be2a3daa095474983c5e6be9674045fc8f740c99aa	2026-12-07 13:19:33.035	2026-11-30 13:20:30.286	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:19:33.038
50	1	e6a42b079776b3252f221d5ef633853cb8dc79530ebd6969609774fefe41fb14	2026-12-07 13:20:34.48	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:20:34.481
51	17	79b320699b8afaa4e397bad4e4862a7ada0762127fcead3022931f13581ef5bd	2026-12-07 13:20:34.919	2026-11-30 13:21:18.34	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:20:34.92
52	9	5f7e70a0d8511bc896bfe632d9125d56484e41fe1860843bdd812b4c78fbf025	2026-12-07 13:21:22.929	2026-11-30 13:21:41.36	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:21:22.933
53	5	10fa9805be74e6a3561b177f53cec394345c966b8dc6cd815f80d18c46074800	2026-12-07 13:21:45.43	2026-11-30 13:21:52.543	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:21:45.436
55	17	4f95696211f0b8d8156cbb5fa94104deae915e67e41998b778a572ef12ffc0a8	2026-12-07 13:23:25.754	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:25.755
56	9	7ef64eff959347a8780c5e50d68985249bb413c67c559f4457f5546ece098cd4	2026-12-07 13:23:26.312	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.314
57	5	d9d960d6da33847d6636fda30055e0437cc072bde8effb95d61276e2df15dae6	2026-12-07 13:23:26.715	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:26.717
58	3	11809ea098f213a2ed1c7e218cb6a048438287cd443123a524dd670a679ccc7f	2026-12-07 13:23:27.084	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.086
59	1	4d5ae58e681076a16c7b9160e4c08049e214a63735fc2f30ebc9abb93aee2597	2026-12-07 13:23:27.533	\N	::ffff:127.0.0.1	node	2026-11-30 13:23:27.534
60	3	25ba564866eeffd38045916cd2e2129c9fa992dba18b22d2c7f9d814e34938fe	2026-12-07 13:23:57.536	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:23:57.537
61	5	248211a966f143bf57cbb6e47ea47203336fdf3b49be43cc4af188d5a531dba1	2026-12-07 13:24:15.716	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:15.717
62	9	a6129929ba24de276883712097f55a46a5ef109b6cbaf672a68993b151ee07b8	2026-12-07 13:24:28.988	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:28.989
63	17	3dabe2fda1e18e3e266769d9eb9dd4354997ad586d86085b1dccd54fcd40f3fc	2026-12-07 13:24:37.27	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:37.272
64	1	d0a73e44f2d3685951f16be04b9f0d517f2a70413673ef30cba58979ef4f2aff	2026-12-07 13:24:52.95	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:24:52.951
65	5	5cefeedc646cf10c876ecddaa909048509650757a8f9b1fe341a20e7950c84de	2026-12-07 13:25:13.313	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:25:13.315
66	3	0c4f13d1845ce9286d49d40c71a4c9f53f2959dc23a6d993f4b0504114afde05	2026-12-07 13:26:19.603	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:19.604
67	5	44a835fcd5cf5a5b4608f945476929e64116ba56f5370ccfb7763cb6ef249ad7	2026-12-07 13:26:37.586	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:37.588
68	9	92c861d83738687d4eb48511b3b5c656b4dd067607363d7c71ae6895e3c48fa4	2026-12-07 13:26:50.749	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:50.751
69	17	fff8b7bd65786a400a87d0f7e03f65e39d559217293b120fcf27f2f53bde2686	2026-12-07 13:26:59.02	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:26:59.021
54	3	c6171ec51768ac4d52290ac728fab715de0b7a87824db3b3fb2aa356a7224fc3	2026-12-07 13:21:56.47	2026-11-30 13:33:12.448	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36	2026-11-30 13:21:56.471
111	1	89f213004bfb16dcba054f8b10f16ae328813e94f8351dd84af4b3ac0b9d9438	2026-12-07 13:47:17.094	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.095
112	5	697775e9d6811970d28e66d80ec9269d7e18686a37300eb67a0b2824ac76d22e	2026-12-07 13:47:17.1	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.101
113	2	38a005c4224cbc13f6e14005f84b45bcab7e869fe1f67ad46cf23a158fd62634	2026-12-07 13:47:17.107	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.108
114	17	76cb50192378f75ac039a0236d05526c9b296b10ea7b3da41825b88f052d61cf	2026-12-07 13:47:17.106	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.107
115	3	38afa7eb1d38ef2755ca76814b84a6616eef66296e3c2178c6f1c49b09961e12	2026-12-07 13:47:17.214	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.215
116	9	dd03095098f8b08d5b6bc928d602d83a709aed60e9f8b61e610cb04c168e21ee	2026-12-07 13:47:17.216	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.217
70	1	ed2ea61d7527a2abc8f38cd855321cf39e385afe417fcea5ac62f9770847584d	2026-12-07 13:27:14.738	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:27:14.74
71	5	a647446969cbf3a71f02fe3fde589ad621453085ba708cd1dccc194578b66ee6	2026-12-07 13:27:35.204	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:27:35.205
72	9	310cf1c83b8c1366818294e53606ea0f9f880c335c8cbfaf020bf7b46b406839	2026-12-07 13:31:44.216	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.217
73	1	96d6d68bec99f7af36d0e191eca074c1aa02363e90c19f503aeee1920c336788	2026-12-07 13:31:44.23	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.232
74	17	bfb3b242b62e08036ae5a2a06fd7be99156edd884190a025dae94d7521374ecf	2026-12-07 13:31:44.243	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.244
75	5	aa07af8b0707e5588f77940ed3411fd1771adb715ecbdc5578be8eff1c59754a	2026-12-07 13:31:44.303	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.304
76	10	d3c2b63df077002375f9047294e60b3783a143130352952198844f052a1ac3b8	2026-12-07 13:31:44.973	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.974
77	3	b58fbcaf5d9d423f41152a19a5fd5a8ac1993f904f80a268f065ca56ddfe24d6	2026-12-07 13:31:44.993	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.995
78	2	e6d0ff0123ee4bc261eef1ec10c5250664b86182cab810ac0beb4a4efb16343d	2026-12-07 13:31:44.996	\N	::ffff:127.0.0.1	node	2026-11-30 13:31:44.997
79	3	e2d382ac432c0a4c58d32ca183d7b4d08027ebc205d3ccb598de49f177936b14	2026-12-07 13:33:04.921	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:04.922
80	5	c69d86962d04f15835d8d2693fa0673ae82ab84a2c460c65a55675691f61c994	2026-12-07 13:33:25.897	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:25.898
81	9	3c0d1a9215af3e4468e426452881008485f32681e44502b7670fcdda04efce89	2026-12-07 13:33:40.83	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:40.831
82	17	9a2c7244452c3dea9f35ca0cf991abab3f19af473e060137efb93b9e87c201ea	2026-12-07 13:33:50.204	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:33:50.205
83	1	97b2be59b99b2feb1c4af6c6693bc43c335010d92133cde9f0de7d2d5233c8c2	2026-12-07 13:34:07.693	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:34:07.693
84	17	b6e15253d5a60466243b6035cc9dbd08ba9389088e4a852b63a155b538571e84	2026-12-07 13:39:38.047	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.05
85	1	4f42a4e3ab9af8272fb88f85bf24e5893b54c1c87b34085d57a6844832773604	2026-12-07 13:39:38.051	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.054
87	9	46b79e7e35476962ec663f7e0cfe17b45cc4cfbb04e30199b847ee835b863b73	2026-12-07 13:39:38.055	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.058
86	5	517ecb04cddbe8af01e01a5b2fa97e491cdd2be930c93a47b9f1227388e8c2b5	2026-12-07 13:39:38.053	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.056
88	2	ecea6631f2401e7a5a669207f54f6274642a5a04e2750ea33723f0d99f908aea	2026-12-07 13:39:38.179	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.181
89	10	57ea933aac23df7fd2d8aa1f3a0239640b81be52eb14c186c6d71978c2b2f096	2026-12-07 13:39:38.18	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.182
90	3	dac9a5137851bc5f5280d80a4f37045e8d4722dc315b866ad42cb8ae82ef7be7	2026-12-07 13:39:38.181	\N	::ffff:127.0.0.1	node	2026-11-30 13:39:38.183
91	1	51717df50b70aa658280a5296c9ab3ad0efcf94fdc999a2fff305b2b7931a8a8	2026-12-07 13:40:49.104	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.106
93	17	75f5b6ba16a62ad504fad149f3b92b4bb84ec9db38df49a11446f9eead382200	2026-12-07 13:40:49.114	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.116
92	5	50e95141edd7bbf966478676d531a7d5da9614e87f820ada0ad4a8deb058c787	2026-12-07 13:40:49.117	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.119
94	9	4dd9fb3c45843aa5458d30150b0cefd69b904bcf7b8b28d883d2c24a83bf84fa	2026-12-07 13:40:49.124	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.126
95	10	7bd1e464279e0f73937a5fc09823ea40d66d9588ed5b716138e032f08278d436	2026-12-07 13:40:49.212	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.213
96	2	c9a07ec46fa38d6435ecb82d6966d081f7ba8ebfa055f25898c234336c7036e6	2026-12-07 13:40:49.218	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.219
97	3	b6e0d871ad362c58e57073c0405a1eae598058234a2c2c7910ed420af2b6d861	2026-12-07 13:40:49.223	\N	::ffff:127.0.0.1	node	2026-11-30 13:40:49.225
98	17	b55bc99ef41de81fd62c0c233569cefcba7b67b4e19ee2b7dbee1be49a1681fe	2026-12-07 13:43:22.233	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.234
99	1	8396f5b84062f4950de8836bab8de2a7fe83444281872c795dca1be87cdb0a1d	2026-12-07 13:43:22.238	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.24
100	2	6020be9e870eeeaf13cc9d9c64234582de7c6273e5197e11c4d906d15b729731	2026-12-07 13:43:22.259	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.267
101	5	b6103b301e243a4ac0aa735e8f8a852902246f4300a95f030f7a18e1ae2f1629	2026-12-07 13:43:22.268	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.269
102	9	52076c4e0b7186f5f46cf95f1f5353a6fce476a0de85d74c9390fadc523b11d0	2026-12-07 13:43:22.645	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.647
103	10	1dbabc3eae5c21ccda961af699acf23ce27abf10c86a7225f8bb536a640e2544	2026-12-07 13:43:22.671	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.674
104	3	77c84367a48034cead50a7d6f88a1909bba328ee905e8ba725772c5a8be3f460	2026-12-07 13:43:22.687	\N	::ffff:127.0.0.1	node	2026-11-30 13:43:22.689
105	3	15c86276e82db0d82f78b4dbaa6a21632f468505221b62ca476ed91951d5b083	2026-12-07 13:43:58.074	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:43:58.076
106	5	f6854ed3c1a3bee2bf82a691aed5dbfc2eda891d934c5936aed1e596b98ad014	2026-12-07 13:44:21.648	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:44:21.649
107	9	bac8e3f711102e2abfafd3d37031e37e80e5ee5dc3dd8a574a7f5beb0e1e73b5	2026-12-07 13:44:39.937	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:44:39.938
108	17	a5009e8bdc785b18007a60afac95feb0b952e25cbad555132d16840ffb26c65c	2026-12-07 13:44:51.1	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:44:51.105
109	1	fb473540d994e283754b6bf499467e7900f481ad72ea258934132a7e98e480d7	2026-12-07 13:45:11.776	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:45:11.778
110	5	38361b9e1119f83a08ebc1337624fbafb77f6bdaaf95b0e16f045e014c453eab	2026-12-07 13:45:36.022	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:45:36.023
117	10	d8f5e402bb993cfb1ec3cc92973c122996bfb1afa8cf157e06d2b7f7b95f8d56	2026-12-07 13:47:17.216	\N	::ffff:127.0.0.1	node	2026-11-30 13:47:17.217
118	3	f402a012f208d71c49bd8d77c3e3ed504fb96c832599385479a90738d211f659	2026-12-07 13:48:30.164	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:48:30.165
119	5	8ccb5d66599f246cdf3c2f4b18c2097a382765450e7cac22d80084b7d58d2530	2026-12-07 13:48:48.04	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:48:48.041
120	9	6f07d6868ee1f4df0a6a03647cfbab7e361393f59b00e64d84ed359569e7da04	2026-12-07 13:49:01.498	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:01.499
121	17	eef2333b817db724107eeadc2787eb9b7f000099064fbbd7053a724f3a8596c0	2026-12-07 13:49:10.226	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:10.228
122	1	699bc64772445fab87a5e0f3f6bfcad57e716fd4e3f33d542aaf1e416728ca8b	2026-12-07 13:49:25.687	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:25.688
123	5	a3635aca07ee767e893e885b23aa3f2d34de261a3b10e36f0a653517af4f19d1	2026-12-07 13:49:46.114	\N	::ffff:127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	2026-11-30 13:49:46.116
124	17	e21fed8e3635c7af8e47e4f1709545fc3a86216fee60de0329b159c159ea7574	2026-12-07 14:04:07.392	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.395
125	2	70f583a8d88aad396be3bcd2ac24c904dba76cb28345d3929ef51ab64c33c631	2026-12-07 14:04:07.416	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.418
126	5	f83dd6393cee554001a3719456642fb057494d5a728721bd2bea6c0a38e9450c	2026-12-07 14:04:07.42	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.423
127	1	a6e36e687982e04968a6fdef8f540a4c7150e3563aa84e65b18239150874af79	2026-12-07 14:04:07.424	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.426
128	9	3e1701dddddb3d73c96876ed5316a4a18b7232a6d72a8b3d0c95da004b04fc21	2026-12-07 14:04:07.532	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.535
129	10	f3579808d2d56b32dca05ee3350b8a7473cba31ecd0fa6491caa112532290db0	2026-12-07 14:04:07.551	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.552
130	3	60b7bebe0625defe0a6bb974320d04d8cac55620c297d087cfb5062c0f53efcf	2026-12-07 14:04:07.555	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.556
131	8	98c28a5f74cc837032ec48f758f30aa989fb5ee199e8a7b23182c18cd7734263	2026-12-07 14:04:07.561	\N	::ffff:127.0.0.1	node	2026-11-30 14:04:07.563
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permissions (role_id, permission_id) FROM stdin;
1	1
1	2
1	3
1	4
1	5
1	6
1	7
1	8
1	9
1	10
1	11
1	12
1	13
2	1
2	2
2	3
2	4
2	14
2	15
2	16
2	17
2	18
2	19
2	20
2	21
2	22
2	23
2	44
2	45
3	1
3	2
3	3
3	14
3	15
3	24
3	25
3	26
3	27
3	17
3	28
3	29
3	20
3	30
3	44
3	45
4	1
4	2
4	3
4	31
4	32
4	33
4	45
5	1
5	2
5	3
5	34
5	35
5	36
5	37
5	38
5	39
5	40
5	41
5	42
5	45
6	43
6	1
6	2
6	45
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, code, name, is_system, created_at, updated_at) FROM stdin;
1	DBA	Администратор БД	t	2026-11-30 12:56:05.026	2026-11-30 12:56:05.026
2	CHIEF_ORGANIZER	Главный организатор	t	2026-11-30 12:56:05.198	2026-11-30 12:56:05.198
3	ORGANIZER	Организатор	t	2026-11-30 12:56:05.33	2026-11-30 12:56:05.33
4	JUDGE	Судья	t	2026-11-30 12:56:05.559	2026-11-30 12:56:05.559
5	DRIVER	Пилот	t	2026-11-30 12:56:05.646	2026-11-30 12:56:05.646
6	GUEST	Гость	t	2026-11-30 12:56:05.898	2026-11-30 12:56:05.898
\.


--
-- Data for Name: seasons; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.seasons (id, year, name, starts_on, ends_on, created_at, updated_at) FROM stdin;
1	2026	Демонстрационный сезон	2026-01-01	2026-12-31	2026-11-30 12:56:08.953	2026-11-30 12:56:08.953
2	2025	Сезон 2025	2025-03-01	2025-11-30	2026-11-30 12:56:20.729	2026-11-30 12:56:20.729
\.


--
-- Data for Name: stage_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stage_results (id, stage_id, application_id, qualification_total, qualification_rank, final_place, points_awarded, calculated_at, is_final) FROM stdin;
1	2	2	99.00	1	1	100.00	2026-11-30 12:56:09.143	t
2	3	3	99.00	1	1	100.00	2026-11-30 12:56:09.165	t
3	2	5	98.40	2	2	95.00	2026-11-30 12:56:09.213	t
4	3	6	98.40	2	2	95.00	2026-11-30 12:56:09.231	t
5	2	8	97.80	3	3	90.00	2026-11-30 12:56:09.273	t
6	3	9	97.80	3	3	90.00	2026-11-30 12:56:09.286	t
7	2	11	97.20	4	4	85.00	2026-11-30 12:56:09.332	t
8	3	12	97.20	4	4	85.00	2026-11-30 12:56:09.343	t
9	2	14	96.60	5	5	80.00	2026-11-30 12:56:09.384	t
10	3	15	96.60	5	5	80.00	2026-11-30 12:56:09.405	t
11	2	17	96.00	6	6	75.00	2026-11-30 12:56:09.457	t
12	3	18	96.00	6	6	75.00	2026-11-30 12:56:09.47	t
13	2	20	95.40	7	7	70.00	2026-11-30 12:56:09.506	t
14	3	21	95.40	7	7	70.00	2026-11-30 12:56:09.52	t
15	2	23	94.80	8	8	65.00	2026-11-30 12:56:09.552	t
16	3	24	94.80	8	8	65.00	2026-11-30 12:56:09.568	t
17	2	26	94.20	9	9	60.00	2026-11-30 12:56:09.606	t
18	3	27	94.20	9	9	60.00	2026-11-30 12:56:09.619	t
19	2	29	93.60	10	10	55.00	2026-11-30 12:56:09.661	t
20	3	30	93.60	10	10	55.00	2026-11-30 12:56:09.675	t
21	2	32	93.00	11	11	50.00	2026-11-30 12:56:09.713	t
22	3	33	93.00	11	11	50.00	2026-11-30 12:56:09.729	t
23	2	35	92.40	12	12	45.00	2026-11-30 12:56:09.772	t
24	3	36	92.40	12	12	45.00	2026-11-30 12:56:09.795	t
25	2	38	91.80	13	13	40.00	2026-11-30 12:56:09.834	t
26	3	39	91.80	13	13	40.00	2026-11-30 12:56:09.854	t
27	2	41	91.20	14	14	35.00	2026-11-30 12:56:09.89	t
28	3	42	91.20	14	14	35.00	2026-11-30 12:56:09.905	t
29	2	44	90.60	15	15	30.00	2026-11-30 12:56:09.939	t
30	3	45	90.60	15	15	30.00	2026-11-30 12:56:09.952	t
31	2	47	90.00	16	16	25.00	2026-11-30 12:56:09.993	t
32	3	48	90.00	16	16	25.00	2026-11-30 12:56:10.023	t
33	2	50	89.40	17	17	20.00	2026-11-30 12:56:10.066	t
34	3	51	89.40	17	17	20.00	2026-11-30 12:56:10.079	t
35	2	53	88.80	18	18	15.00	2026-11-30 12:56:10.137	t
36	3	54	88.80	18	18	15.00	2026-11-30 12:56:10.172	t
37	2	56	88.20	19	19	10.00	2026-11-30 12:56:10.272	t
38	3	57	88.20	19	19	10.00	2026-11-30 12:56:10.316	t
39	2	59	87.60	20	20	5.00	2026-11-30 12:56:10.387	t
40	3	60	87.60	20	20	5.00	2026-11-30 12:56:10.413	t
41	2	62	87.00	21	21	0.00	2026-11-30 12:56:10.475	t
42	3	63	87.00	21	21	0.00	2026-11-30 12:56:10.504	t
43	2	65	86.40	22	22	0.00	2026-11-30 12:56:10.55	t
44	3	66	86.40	22	22	0.00	2026-11-30 12:56:10.564	t
45	2	68	85.80	23	23	0.00	2026-11-30 12:56:10.61	t
46	3	69	85.80	23	23	0.00	2026-11-30 12:56:10.624	t
47	2	71	85.20	24	24	0.00	2026-11-30 12:56:10.665	t
48	3	72	85.20	24	24	0.00	2026-11-30 12:56:10.684	t
49	2	74	84.60	25	25	0.00	2026-11-30 12:56:10.798	t
50	3	75	84.60	25	25	0.00	2026-11-30 12:56:10.837	t
51	2	77	84.00	26	26	0.00	2026-11-30 12:56:10.908	t
52	3	78	84.00	26	26	0.00	2026-11-30 12:56:10.929	t
53	2	80	83.40	27	27	0.00	2026-11-30 12:56:10.982	t
54	3	81	83.40	27	27	0.00	2026-11-30 12:56:11.002	t
55	2	83	82.80	28	28	0.00	2026-11-30 12:56:11.051	t
56	3	84	82.80	28	28	0.00	2026-11-30 12:56:11.074	t
57	2	86	82.20	29	29	0.00	2026-11-30 12:56:11.113	t
58	3	87	82.20	29	29	0.00	2026-11-30 12:56:11.13	t
59	2	89	81.60	30	30	0.00	2026-11-30 12:56:11.177	t
60	3	90	81.60	30	30	0.00	2026-11-30 12:56:11.199	t
61	2	92	81.00	31	31	0.00	2026-11-30 12:56:11.236	t
62	3	93	81.00	31	31	0.00	2026-11-30 12:56:11.25	t
63	2	95	80.40	32	32	0.00	2026-11-30 12:56:11.288	t
64	3	96	80.40	32	32	0.00	2026-11-30 12:56:11.315	t
65	2	98	79.80	33	33	0.00	2026-11-30 12:56:11.351	t
66	3	99	79.80	33	33	0.00	2026-11-30 12:56:11.368	t
67	2	101	79.20	34	34	0.00	2026-11-30 12:56:11.413	t
68	3	102	79.20	34	34	0.00	2026-11-30 12:56:11.428	t
69	2	104	78.60	35	35	0.00	2026-11-30 12:56:11.488	t
70	3	105	78.60	35	35	0.00	2026-11-30 12:56:11.506	t
71	2	107	78.00	36	36	0.00	2026-11-30 12:56:11.544	t
72	3	108	78.00	36	36	0.00	2026-11-30 12:56:11.556	t
73	2	110	77.40	37	37	0.00	2026-11-30 12:56:11.598	t
74	3	111	77.40	37	37	0.00	2026-11-30 12:56:11.613	t
75	2	113	76.80	38	38	0.00	2026-11-30 12:56:11.653	t
76	3	114	76.80	38	38	0.00	2026-11-30 12:56:11.671	t
77	2	116	76.20	39	39	0.00	2026-11-30 12:56:11.711	t
78	3	117	76.20	39	39	0.00	2026-11-30 12:56:11.728	t
79	2	119	75.60	40	40	0.00	2026-11-30 12:56:11.768	t
80	3	120	75.60	40	40	0.00	2026-11-30 12:56:11.787	t
81	2	122	75.00	41	41	0.00	2026-11-30 12:56:11.833	t
82	3	123	75.00	41	41	0.00	2026-11-30 12:56:11.865	t
83	2	125	74.40	42	42	0.00	2026-11-30 12:56:11.916	t
84	3	126	74.40	42	42	0.00	2026-11-30 12:56:11.942	t
85	2	128	73.80	43	43	0.00	2026-11-30 12:56:11.987	t
86	3	129	73.80	43	43	0.00	2026-11-30 12:56:12.015	t
87	2	131	73.20	44	44	0.00	2026-11-30 12:56:12.061	t
88	3	132	73.20	44	44	0.00	2026-11-30 12:56:12.077	t
89	2	134	72.60	45	45	0.00	2026-11-30 12:56:12.135	t
90	3	135	72.60	45	45	0.00	2026-11-30 12:56:12.151	t
91	2	137	72.00	46	46	0.00	2026-11-30 12:56:12.19	t
92	3	138	72.00	46	46	0.00	2026-11-30 12:56:12.206	t
93	2	140	71.40	47	47	0.00	2026-11-30 12:56:12.24	t
94	3	141	71.40	47	47	0.00	2026-11-30 12:56:12.258	t
95	2	143	70.80	48	48	0.00	2026-11-30 12:56:12.288	t
96	3	144	70.80	48	48	0.00	2026-11-30 12:56:12.303	t
97	2	146	70.20	49	49	0.00	2026-11-30 12:56:12.34	t
98	3	147	70.20	49	49	0.00	2026-11-30 12:56:12.351	t
99	2	149	69.60	50	50	0.00	2026-11-30 12:56:12.396	t
100	3	150	69.60	50	50	0.00	2026-11-30 12:56:12.417	t
101	2	152	69.00	51	51	0.00	2026-11-30 12:56:12.477	t
102	3	153	69.00	51	51	0.00	2026-11-30 12:56:12.49	t
103	2	155	68.40	52	52	0.00	2026-11-30 12:56:12.534	t
104	3	156	68.40	52	52	0.00	2026-11-30 12:56:12.547	t
105	2	158	67.80	53	53	0.00	2026-11-30 12:56:12.592	t
106	3	159	67.80	53	53	0.00	2026-11-30 12:56:12.607	t
107	2	161	67.20	54	54	0.00	2026-11-30 12:56:12.654	t
108	3	162	67.20	54	54	0.00	2026-11-30 12:56:12.676	t
109	2	164	66.60	55	55	0.00	2026-11-30 12:56:12.722	t
110	3	165	66.60	55	55	0.00	2026-11-30 12:56:12.74	t
111	2	167	66.00	56	56	0.00	2026-11-30 12:56:12.781	t
112	3	168	66.00	56	56	0.00	2026-11-30 12:56:12.801	t
113	2	170	65.40	57	57	0.00	2026-11-30 12:56:12.837	t
114	3	171	65.40	57	57	0.00	2026-11-30 12:56:12.85	t
115	2	173	64.80	58	58	0.00	2026-11-30 12:56:12.883	t
116	3	174	64.80	58	58	0.00	2026-11-30 12:56:12.894	t
117	2	176	64.20	59	59	0.00	2026-11-30 12:56:12.936	t
118	3	177	64.20	59	59	0.00	2026-11-30 12:56:12.947	t
119	2	179	63.60	60	60	0.00	2026-11-30 12:56:12.981	t
120	3	180	63.60	60	60	0.00	2026-11-30 12:56:13	t
121	2	182	63.00	61	61	0.00	2026-11-30 12:56:13.054	t
122	3	183	63.00	61	61	0.00	2026-11-30 12:56:13.066	t
123	2	185	62.40	62	62	0.00	2026-11-30 12:56:13.1	t
124	3	186	62.40	62	62	0.00	2026-11-30 12:56:13.119	t
125	2	188	61.80	63	63	0.00	2026-11-30 12:56:13.157	t
126	3	189	61.80	63	63	0.00	2026-11-30 12:56:13.174	t
127	2	191	61.20	64	64	0.00	2026-11-30 12:56:13.22	t
128	3	192	61.20	64	64	0.00	2026-11-30 12:56:13.232	t
129	2	194	60.60	65	65	0.00	2026-11-30 12:56:13.27	t
130	3	195	60.60	65	65	0.00	2026-11-30 12:56:13.288	t
131	2	197	60.00	66	66	0.00	2026-11-30 12:56:13.327	t
132	3	198	60.00	66	66	0.00	2026-11-30 12:56:13.346	t
133	2	200	59.40	67	67	0.00	2026-11-30 12:56:13.385	t
134	3	201	59.40	67	67	0.00	2026-11-30 12:56:13.406	t
135	2	203	58.80	68	68	0.00	2026-11-30 12:56:13.449	t
136	3	204	58.80	68	68	0.00	2026-11-30 12:56:13.474	t
137	2	206	58.20	69	69	0.00	2026-11-30 12:56:13.522	t
138	3	207	58.20	69	69	0.00	2026-11-30 12:56:13.546	t
139	2	209	57.60	70	70	0.00	2026-11-30 12:56:13.583	t
140	3	210	57.60	70	70	0.00	2026-11-30 12:56:13.596	t
141	2	212	57.00	71	71	0.00	2026-11-30 12:56:13.63	t
142	3	213	57.00	71	71	0.00	2026-11-30 12:56:13.643	t
143	2	215	56.40	72	72	0.00	2026-11-30 12:56:13.685	t
144	3	216	56.40	72	72	0.00	2026-11-30 12:56:13.697	t
145	2	218	55.80	73	73	0.00	2026-11-30 12:56:13.736	t
146	3	219	55.80	73	73	0.00	2026-11-30 12:56:13.756	t
147	2	221	55.20	74	74	0.00	2026-11-30 12:56:13.801	t
148	3	222	55.20	74	74	0.00	2026-11-30 12:56:13.816	t
149	2	224	54.60	75	75	0.00	2026-11-30 12:56:13.86	t
150	3	225	54.60	75	75	0.00	2026-11-30 12:56:13.88	t
151	2	227	54.00	76	76	0.00	2026-11-30 12:56:13.922	t
152	3	228	54.00	76	76	0.00	2026-11-30 12:56:13.94	t
153	2	230	53.40	77	77	0.00	2026-11-30 12:56:13.983	t
154	3	231	53.40	77	77	0.00	2026-11-30 12:56:14.002	t
155	2	233	52.80	78	78	0.00	2026-11-30 12:56:14.081	t
156	3	234	52.80	78	78	0.00	2026-11-30 12:56:14.098	t
157	2	236	52.20	79	79	0.00	2026-11-30 12:56:14.144	t
158	3	237	52.20	79	79	0.00	2026-11-30 12:56:14.157	t
159	2	239	51.60	80	80	0.00	2026-11-30 12:56:14.193	t
160	3	240	51.60	80	80	0.00	2026-11-30 12:56:14.212	t
161	2	242	51.00	81	81	0.00	2026-11-30 12:56:14.252	t
162	3	243	51.00	81	81	0.00	2026-11-30 12:56:14.272	t
163	2	245	50.40	82	82	0.00	2026-11-30 12:56:14.314	t
164	3	246	50.40	82	82	0.00	2026-11-30 12:56:14.333	t
165	2	248	49.80	83	83	0.00	2026-11-30 12:56:14.369	t
166	3	249	49.80	83	83	0.00	2026-11-30 12:56:14.388	t
167	2	251	49.20	84	84	0.00	2026-11-30 12:56:14.427	t
168	3	252	49.20	84	84	0.00	2026-11-30 12:56:14.453	t
169	2	254	48.60	85	85	0.00	2026-11-30 12:56:14.52	t
170	3	255	48.60	85	85	0.00	2026-11-30 12:56:14.554	t
171	2	257	48.00	86	86	0.00	2026-11-30 12:56:14.658	t
172	3	258	48.00	86	86	0.00	2026-11-30 12:56:14.684	t
173	2	260	47.40	87	87	0.00	2026-11-30 12:56:14.728	t
174	3	261	47.40	87	87	0.00	2026-11-30 12:56:14.75	t
175	2	263	46.80	88	88	0.00	2026-11-30 12:56:14.796	t
176	3	264	46.80	88	88	0.00	2026-11-30 12:56:14.815	t
177	2	266	46.20	89	89	0.00	2026-11-30 12:56:14.856	t
178	3	267	46.20	89	89	0.00	2026-11-30 12:56:14.874	t
179	2	269	45.60	90	90	0.00	2026-11-30 12:56:14.917	t
180	3	270	45.60	90	90	0.00	2026-11-30 12:56:14.932	t
181	2	272	45.00	91	91	0.00	2026-11-30 12:56:14.968	t
182	3	273	45.00	91	91	0.00	2026-11-30 12:56:14.981	t
183	2	275	44.40	92	92	0.00	2026-11-30 12:56:15.018	t
184	3	276	44.40	92	92	0.00	2026-11-30 12:56:15.032	t
185	2	278	43.80	93	93	0.00	2026-11-30 12:56:15.091	t
186	3	279	43.80	93	93	0.00	2026-11-30 12:56:15.104	t
187	2	281	43.20	94	94	0.00	2026-11-30 12:56:15.148	t
188	3	282	43.20	94	94	0.00	2026-11-30 12:56:15.162	t
189	2	284	42.60	95	95	0.00	2026-11-30 12:56:15.203	t
190	3	285	42.60	95	95	0.00	2026-11-30 12:56:15.216	t
191	2	287	42.00	96	96	0.00	2026-11-30 12:56:15.253	t
192	3	288	42.00	96	96	0.00	2026-11-30 12:56:15.271	t
193	2	290	41.40	97	97	0.00	2026-11-30 12:56:15.303	t
194	3	291	41.40	97	97	0.00	2026-11-30 12:56:15.323	t
195	2	293	40.80	98	98	0.00	2026-11-30 12:56:15.366	t
196	3	294	40.80	98	98	0.00	2026-11-30 12:56:15.392	t
197	2	296	40.20	99	99	0.00	2026-11-30 12:56:15.442	t
198	3	297	40.20	99	99	0.00	2026-11-30 12:56:15.464	t
199	2	299	39.60	100	100	0.00	2026-11-30 12:56:15.505	t
200	3	300	39.60	100	100	0.00	2026-11-30 12:56:15.528	t
201	2	302	39.00	101	101	0.00	2026-11-30 12:56:15.571	t
202	3	303	39.00	101	101	0.00	2026-11-30 12:56:15.61	t
203	2	305	38.40	102	102	0.00	2026-11-30 12:56:15.668	t
204	3	306	38.40	102	102	0.00	2026-11-30 12:56:15.687	t
205	2	308	37.80	103	103	0.00	2026-11-30 12:56:15.761	t
206	3	309	37.80	103	103	0.00	2026-11-30 12:56:15.782	t
207	2	311	37.20	104	104	0.00	2026-11-30 12:56:15.828	t
208	3	312	37.20	104	104	0.00	2026-11-30 12:56:15.849	t
209	2	314	36.60	105	105	0.00	2026-11-30 12:56:15.901	t
210	3	315	36.60	105	105	0.00	2026-11-30 12:56:15.929	t
211	2	317	36.00	106	106	0.00	2026-11-30 12:56:15.975	t
212	3	318	36.00	106	106	0.00	2026-11-30 12:56:16.003	t
213	2	320	35.40	107	107	0.00	2026-11-30 12:56:16.07	t
214	3	321	35.40	107	107	0.00	2026-11-30 12:56:16.092	t
215	2	323	34.80	108	108	0.00	2026-11-30 12:56:16.14	t
216	3	324	34.80	108	108	0.00	2026-11-30 12:56:16.155	t
217	2	326	34.20	109	109	0.00	2026-11-30 12:56:16.194	t
218	3	327	34.20	109	109	0.00	2026-11-30 12:56:16.209	t
219	2	329	33.60	110	110	0.00	2026-11-30 12:56:16.238	t
220	3	330	33.60	110	110	0.00	2026-11-30 12:56:16.254	t
221	2	332	33.00	111	111	0.00	2026-11-30 12:56:16.289	t
222	3	333	33.00	111	111	0.00	2026-11-30 12:56:16.301	t
223	2	335	32.40	112	112	0.00	2026-11-30 12:56:16.334	t
224	3	336	32.40	112	112	0.00	2026-11-30 12:56:16.347	t
225	2	338	31.80	113	113	0.00	2026-11-30 12:56:16.378	t
226	3	339	31.80	113	113	0.00	2026-11-30 12:56:16.393	t
227	2	341	31.20	114	114	0.00	2026-11-30 12:56:16.431	t
228	3	342	31.20	114	114	0.00	2026-11-30 12:56:16.442	t
229	2	344	30.60	115	115	0.00	2026-11-30 12:56:16.486	t
230	3	345	30.60	115	115	0.00	2026-11-30 12:56:16.497	t
231	2	347	30.00	116	116	0.00	2026-11-30 12:56:16.539	t
232	3	348	30.00	116	116	0.00	2026-11-30 12:56:16.556	t
233	2	350	29.40	117	117	0.00	2026-11-30 12:56:16.6	t
234	3	351	29.40	117	117	0.00	2026-11-30 12:56:16.618	t
235	2	353	28.80	118	118	0.00	2026-11-30 12:56:16.655	t
236	3	354	28.80	118	118	0.00	2026-11-30 12:56:16.681	t
237	2	356	28.20	119	119	0.00	2026-11-30 12:56:16.728	t
238	3	357	28.20	119	119	0.00	2026-11-30 12:56:16.771	t
239	2	359	27.60	120	120	0.00	2026-11-30 12:56:16.835	t
240	3	360	27.60	120	120	0.00	2026-11-30 12:56:16.856	t
241	2	362	27.00	121	121	0.00	2026-11-30 12:56:16.935	t
242	3	363	27.00	121	121	0.00	2026-11-30 12:56:16.966	t
243	2	365	26.40	122	122	0.00	2026-11-30 12:56:17.012	t
244	3	366	26.40	122	122	0.00	2026-11-30 12:56:17.025	t
245	2	368	25.80	123	123	0.00	2026-11-30 12:56:17.079	t
246	3	369	25.80	123	123	0.00	2026-11-30 12:56:17.094	t
247	2	371	25.20	124	124	0.00	2026-11-30 12:56:17.145	t
248	3	372	25.20	124	124	0.00	2026-11-30 12:56:17.163	t
249	2	374	24.60	125	125	0.00	2026-11-30 12:56:17.208	t
250	3	375	24.60	125	125	0.00	2026-11-30 12:56:17.223	t
251	2	377	24.00	126	126	0.00	2026-11-30 12:56:17.275	t
252	3	378	24.00	126	126	0.00	2026-11-30 12:56:17.29	t
253	2	380	23.40	127	127	0.00	2026-11-30 12:56:17.325	t
254	3	381	23.40	127	127	0.00	2026-11-30 12:56:17.341	t
255	2	383	22.80	128	128	0.00	2026-11-30 12:56:17.368	t
256	3	384	22.80	128	128	0.00	2026-11-30 12:56:17.379	t
257	2	386	22.20	129	129	0.00	2026-11-30 12:56:17.417	t
258	3	387	22.20	129	129	0.00	2026-11-30 12:56:17.428	t
259	2	389	21.60	130	130	0.00	2026-11-30 12:56:17.462	t
260	3	390	21.60	130	130	0.00	2026-11-30 12:56:17.487	t
261	2	392	21.00	131	131	0.00	2026-11-30 12:56:17.53	t
262	3	393	21.00	131	131	0.00	2026-11-30 12:56:17.55	t
263	2	395	20.40	132	132	0.00	2026-11-30 12:56:17.582	t
264	3	396	20.40	132	132	0.00	2026-11-30 12:56:17.602	t
265	2	398	19.80	133	133	0.00	2026-11-30 12:56:17.64	t
266	3	399	19.80	133	133	0.00	2026-11-30 12:56:17.652	t
267	2	401	19.20	134	134	0.00	2026-11-30 12:56:17.694	t
268	3	402	19.20	134	134	0.00	2026-11-30 12:56:17.707	t
269	7	513	96.70	1	1	100.00	2025-05-18 00:00:00	t
270	7	514	95.80	2	2	97.00	2025-05-18 00:00:00	t
271	7	515	94.90	3	3	94.00	2025-05-18 00:00:00	t
272	7	516	94.00	4	4	91.00	2025-05-18 00:00:00	t
273	7	517	93.10	5	5	88.00	2025-05-18 00:00:00	t
274	7	518	92.20	6	6	85.00	2025-05-18 00:00:00	t
275	7	519	91.30	7	7	82.00	2025-05-18 00:00:00	t
276	7	520	90.40	8	8	79.00	2025-05-18 00:00:00	t
277	7	521	89.50	9	9	76.00	2025-05-18 00:00:00	t
278	7	522	88.60	10	10	73.00	2025-05-18 00:00:00	t
279	7	523	87.70	11	11	70.00	2025-05-18 00:00:00	t
280	7	524	86.80	12	12	67.00	2025-05-18 00:00:00	t
281	7	525	85.90	13	13	64.00	2025-05-18 00:00:00	t
282	7	526	85.00	14	14	61.00	2025-05-18 00:00:00	t
283	7	527	84.10	15	15	58.00	2025-05-18 00:00:00	t
284	7	528	83.20	16	16	55.00	2025-05-18 00:00:00	t
285	7	529	82.30	17	17	52.00	2025-05-18 00:00:00	t
286	7	530	81.40	18	18	49.00	2025-05-18 00:00:00	t
287	7	531	80.50	19	19	46.00	2025-05-18 00:00:00	t
288	7	532	79.60	20	20	43.00	2025-05-18 00:00:00	t
289	7	533	78.70	21	21	40.00	2025-05-18 00:00:00	t
290	7	534	77.80	22	22	37.00	2025-05-18 00:00:00	t
291	7	535	76.90	23	23	34.00	2025-05-18 00:00:00	t
292	7	536	76.00	24	24	31.00	2025-05-18 00:00:00	t
293	7	537	75.10	25	25	28.00	2025-05-18 00:00:00	t
294	7	538	74.20	26	26	25.00	2025-05-18 00:00:00	t
295	7	539	73.30	27	27	22.00	2025-05-18 00:00:00	t
296	7	540	72.40	28	28	19.00	2025-05-18 00:00:00	t
297	7	541	71.50	29	29	16.00	2025-05-18 00:00:00	t
298	7	542	70.60	30	30	13.00	2025-05-18 00:00:00	t
299	7	543	69.70	31	31	10.00	2025-05-18 00:00:00	t
300	7	544	68.80	32	32	7.00	2025-05-18 00:00:00	t
301	7	545	67.90	33	33	4.00	2025-05-18 00:00:00	t
302	7	546	67.00	34	34	1.00	2025-05-18 00:00:00	t
303	7	547	66.10	35	35	0.00	2025-05-18 00:00:00	t
304	7	548	65.20	36	36	0.00	2025-05-18 00:00:00	t
305	7	549	64.30	37	37	0.00	2025-05-18 00:00:00	t
306	7	550	63.40	38	38	0.00	2025-05-18 00:00:00	t
307	7	551	62.50	39	39	0.00	2025-05-18 00:00:00	t
308	7	552	61.60	40	40	0.00	2025-05-18 00:00:00	t
309	7	553	60.70	41	41	0.00	2025-05-18 00:00:00	t
310	7	554	59.80	42	42	0.00	2025-05-18 00:00:00	t
311	7	555	58.90	43	43	0.00	2025-05-18 00:00:00	t
312	7	556	58.00	44	44	0.00	2025-05-18 00:00:00	t
313	7	557	57.10	45	45	0.00	2025-05-18 00:00:00	t
314	7	558	56.20	46	46	0.00	2025-05-18 00:00:00	t
315	7	559	55.30	47	47	0.00	2025-05-18 00:00:00	t
316	7	560	54.40	48	48	0.00	2025-05-18 00:00:00	t
317	7	561	53.50	49	49	0.00	2025-05-18 00:00:00	t
318	7	562	52.60	50	50	0.00	2025-05-18 00:00:00	t
319	7	563	51.70	51	51	0.00	2025-05-18 00:00:00	t
320	7	564	50.80	52	52	0.00	2025-05-18 00:00:00	t
321	7	565	49.90	53	53	0.00	2025-05-18 00:00:00	t
322	7	566	49.00	54	54	0.00	2025-05-18 00:00:00	t
323	7	567	48.10	55	55	0.00	2025-05-18 00:00:00	t
324	7	568	47.20	56	56	0.00	2025-05-18 00:00:00	t
325	7	569	46.30	57	57	0.00	2025-05-18 00:00:00	t
326	7	570	45.40	58	58	0.00	2025-05-18 00:00:00	t
327	7	571	44.50	59	59	0.00	2025-05-18 00:00:00	t
328	7	572	43.60	60	60	0.00	2025-05-18 00:00:00	t
329	7	573	42.70	61	61	0.00	2025-05-18 00:00:00	t
330	7	574	41.80	62	62	0.00	2025-05-18 00:00:00	t
331	7	575	40.90	63	63	0.00	2025-05-18 00:00:00	t
332	7	576	40.00	64	64	0.00	2025-05-18 00:00:00	t
333	7	577	39.10	65	65	0.00	2025-05-18 00:00:00	t
334	7	578	38.20	66	66	0.00	2025-05-18 00:00:00	t
335	7	579	37.30	67	67	0.00	2025-05-18 00:00:00	t
336	7	580	36.40	68	68	0.00	2025-05-18 00:00:00	t
337	7	581	35.50	69	69	0.00	2025-05-18 00:00:00	t
338	7	582	34.60	70	70	0.00	2025-05-18 00:00:00	t
339	8	583	97.00	1	1	100.00	2025-07-13 00:00:00	t
340	8	584	96.10	2	2	97.00	2025-07-13 00:00:00	t
341	8	585	95.20	3	3	94.00	2025-07-13 00:00:00	t
342	8	586	94.30	4	4	91.00	2025-07-13 00:00:00	t
343	8	587	93.40	5	5	88.00	2025-07-13 00:00:00	t
344	8	588	92.50	6	6	85.00	2025-07-13 00:00:00	t
345	8	589	91.60	7	7	82.00	2025-07-13 00:00:00	t
346	8	590	90.70	8	8	79.00	2025-07-13 00:00:00	t
347	8	591	89.80	9	9	76.00	2025-07-13 00:00:00	t
348	8	592	88.90	10	10	73.00	2025-07-13 00:00:00	t
349	8	593	88.00	11	11	70.00	2025-07-13 00:00:00	t
350	8	594	87.10	12	12	67.00	2025-07-13 00:00:00	t
351	8	595	86.20	13	13	64.00	2025-07-13 00:00:00	t
352	8	596	85.30	14	14	61.00	2025-07-13 00:00:00	t
353	8	597	84.40	15	15	58.00	2025-07-13 00:00:00	t
354	8	598	83.50	16	16	55.00	2025-07-13 00:00:00	t
355	8	599	82.60	17	17	52.00	2025-07-13 00:00:00	t
356	8	600	81.70	18	18	49.00	2025-07-13 00:00:00	t
357	8	601	80.80	19	19	46.00	2025-07-13 00:00:00	t
358	8	602	79.90	20	20	43.00	2025-07-13 00:00:00	t
359	8	603	79.00	21	21	40.00	2025-07-13 00:00:00	t
360	8	604	78.10	22	22	37.00	2025-07-13 00:00:00	t
361	8	605	77.20	23	23	34.00	2025-07-13 00:00:00	t
362	8	606	76.30	24	24	31.00	2025-07-13 00:00:00	t
363	8	607	75.40	25	25	28.00	2025-07-13 00:00:00	t
364	8	608	74.50	26	26	25.00	2025-07-13 00:00:00	t
365	8	609	73.60	27	27	22.00	2025-07-13 00:00:00	t
366	8	610	72.70	28	28	19.00	2025-07-13 00:00:00	t
367	8	611	71.80	29	29	16.00	2025-07-13 00:00:00	t
368	8	612	70.90	30	30	13.00	2025-07-13 00:00:00	t
369	8	613	70.00	31	31	10.00	2025-07-13 00:00:00	t
370	8	614	69.10	32	32	7.00	2025-07-13 00:00:00	t
371	8	615	68.20	33	33	4.00	2025-07-13 00:00:00	t
372	8	616	67.30	34	34	1.00	2025-07-13 00:00:00	t
373	8	617	66.40	35	35	0.00	2025-07-13 00:00:00	t
374	8	618	65.50	36	36	0.00	2025-07-13 00:00:00	t
375	8	619	64.60	37	37	0.00	2025-07-13 00:00:00	t
376	8	620	63.70	38	38	0.00	2025-07-13 00:00:00	t
377	8	621	62.80	39	39	0.00	2025-07-13 00:00:00	t
378	8	622	61.90	40	40	0.00	2025-07-13 00:00:00	t
379	8	623	61.00	41	41	0.00	2025-07-13 00:00:00	t
380	8	624	60.10	42	42	0.00	2025-07-13 00:00:00	t
381	8	625	59.20	43	43	0.00	2025-07-13 00:00:00	t
382	8	626	58.30	44	44	0.00	2025-07-13 00:00:00	t
383	8	627	57.40	45	45	0.00	2025-07-13 00:00:00	t
384	8	628	56.50	46	46	0.00	2025-07-13 00:00:00	t
385	8	629	55.60	47	47	0.00	2025-07-13 00:00:00	t
386	8	630	54.70	48	48	0.00	2025-07-13 00:00:00	t
387	8	631	53.80	49	49	0.00	2025-07-13 00:00:00	t
388	8	632	52.90	50	50	0.00	2025-07-13 00:00:00	t
389	8	633	52.00	51	51	0.00	2025-07-13 00:00:00	t
390	8	634	51.10	52	52	0.00	2025-07-13 00:00:00	t
391	8	635	50.20	53	53	0.00	2025-07-13 00:00:00	t
392	8	636	49.30	54	54	0.00	2025-07-13 00:00:00	t
393	8	637	48.40	55	55	0.00	2025-07-13 00:00:00	t
394	8	638	47.50	56	56	0.00	2025-07-13 00:00:00	t
395	8	639	46.60	57	57	0.00	2025-07-13 00:00:00	t
396	8	640	45.70	58	58	0.00	2025-07-13 00:00:00	t
397	8	641	44.80	59	59	0.00	2025-07-13 00:00:00	t
398	8	642	43.90	60	60	0.00	2025-07-13 00:00:00	t
399	8	643	43.00	61	61	0.00	2025-07-13 00:00:00	t
400	8	644	42.10	62	62	0.00	2025-07-13 00:00:00	t
401	8	645	41.20	63	63	0.00	2025-07-13 00:00:00	t
402	8	646	40.30	64	64	0.00	2025-07-13 00:00:00	t
403	8	647	39.40	65	65	0.00	2025-07-13 00:00:00	t
404	8	648	38.50	66	66	0.00	2025-07-13 00:00:00	t
405	8	649	37.60	67	67	0.00	2025-07-13 00:00:00	t
406	8	650	36.70	68	68	0.00	2025-07-13 00:00:00	t
407	8	651	35.80	69	69	0.00	2025-07-13 00:00:00	t
408	8	652	34.90	70	70	0.00	2025-07-13 00:00:00	t
409	9	653	96.70	1	1	100.00	2025-09-21 00:00:00	t
410	9	654	95.80	2	2	97.00	2025-09-21 00:00:00	t
411	9	655	94.90	3	3	94.00	2025-09-21 00:00:00	t
412	9	656	94.00	4	4	91.00	2025-09-21 00:00:00	t
413	9	657	93.10	5	5	88.00	2025-09-21 00:00:00	t
414	9	658	92.20	6	6	85.00	2025-09-21 00:00:00	t
415	9	659	91.30	7	7	82.00	2025-09-21 00:00:00	t
416	9	660	90.40	8	8	79.00	2025-09-21 00:00:00	t
417	9	661	89.50	9	9	76.00	2025-09-21 00:00:00	t
418	9	662	88.60	10	10	73.00	2025-09-21 00:00:00	t
419	9	663	87.70	11	11	70.00	2025-09-21 00:00:00	t
420	9	664	86.80	12	12	67.00	2025-09-21 00:00:00	t
421	9	665	85.90	13	13	64.00	2025-09-21 00:00:00	t
422	9	666	85.00	14	14	61.00	2025-09-21 00:00:00	t
423	9	667	84.10	15	15	58.00	2025-09-21 00:00:00	t
424	9	668	83.20	16	16	55.00	2025-09-21 00:00:00	t
425	9	669	82.30	17	17	52.00	2025-09-21 00:00:00	t
426	9	670	81.40	18	18	49.00	2025-09-21 00:00:00	t
427	9	671	80.50	19	19	46.00	2025-09-21 00:00:00	t
428	9	672	79.60	20	20	43.00	2025-09-21 00:00:00	t
429	9	673	78.70	21	21	40.00	2025-09-21 00:00:00	t
430	9	674	77.80	22	22	37.00	2025-09-21 00:00:00	t
431	9	675	76.90	23	23	34.00	2025-09-21 00:00:00	t
432	9	676	76.00	24	24	31.00	2025-09-21 00:00:00	t
433	9	677	75.10	25	25	28.00	2025-09-21 00:00:00	t
434	9	678	74.20	26	26	25.00	2025-09-21 00:00:00	t
435	9	679	73.30	27	27	22.00	2025-09-21 00:00:00	t
436	9	680	72.40	28	28	19.00	2025-09-21 00:00:00	t
437	9	681	71.50	29	29	16.00	2025-09-21 00:00:00	t
438	9	682	70.60	30	30	13.00	2025-09-21 00:00:00	t
439	9	683	69.70	31	31	10.00	2025-09-21 00:00:00	t
440	9	684	68.80	32	32	7.00	2025-09-21 00:00:00	t
441	9	685	67.90	33	33	4.00	2025-09-21 00:00:00	t
442	9	686	67.00	34	34	1.00	2025-09-21 00:00:00	t
443	9	687	66.10	35	35	0.00	2025-09-21 00:00:00	t
444	9	688	65.20	36	36	0.00	2025-09-21 00:00:00	t
445	9	689	64.30	37	37	0.00	2025-09-21 00:00:00	t
446	9	690	63.40	38	38	0.00	2025-09-21 00:00:00	t
447	9	691	62.50	39	39	0.00	2025-09-21 00:00:00	t
448	9	692	61.60	40	40	0.00	2025-09-21 00:00:00	t
449	9	693	60.70	41	41	0.00	2025-09-21 00:00:00	t
450	9	694	59.80	42	42	0.00	2025-09-21 00:00:00	t
451	9	695	58.90	43	43	0.00	2025-09-21 00:00:00	t
452	9	696	58.00	44	44	0.00	2025-09-21 00:00:00	t
453	9	697	57.10	45	45	0.00	2025-09-21 00:00:00	t
454	9	698	56.20	46	46	0.00	2025-09-21 00:00:00	t
455	9	699	55.30	47	47	0.00	2025-09-21 00:00:00	t
456	9	700	54.40	48	48	0.00	2025-09-21 00:00:00	t
457	9	701	53.50	49	49	0.00	2025-09-21 00:00:00	t
458	9	702	52.60	50	50	0.00	2025-09-21 00:00:00	t
459	9	703	51.70	51	51	0.00	2025-09-21 00:00:00	t
460	9	704	50.80	52	52	0.00	2025-09-21 00:00:00	t
461	9	705	49.90	53	53	0.00	2025-09-21 00:00:00	t
462	9	706	49.00	54	54	0.00	2025-09-21 00:00:00	t
463	9	707	48.10	55	55	0.00	2025-09-21 00:00:00	t
464	9	708	47.20	56	56	0.00	2025-09-21 00:00:00	t
465	9	709	46.30	57	57	0.00	2025-09-21 00:00:00	t
466	9	710	45.40	58	58	0.00	2025-09-21 00:00:00	t
467	9	711	44.50	59	59	0.00	2025-09-21 00:00:00	t
468	9	712	43.60	60	60	0.00	2025-09-21 00:00:00	t
469	9	713	42.70	61	61	0.00	2025-09-21 00:00:00	t
470	9	714	41.80	62	62	0.00	2025-09-21 00:00:00	t
471	9	715	40.90	63	63	0.00	2025-09-21 00:00:00	t
472	9	716	40.00	64	64	0.00	2025-09-21 00:00:00	t
473	9	717	39.10	65	65	0.00	2025-09-21 00:00:00	t
474	9	718	38.20	66	66	0.00	2025-09-21 00:00:00	t
475	9	719	37.30	67	67	0.00	2025-09-21 00:00:00	t
476	9	720	36.40	68	68	0.00	2025-09-21 00:00:00	t
477	9	721	35.50	69	69	0.00	2025-09-21 00:00:00	t
478	9	722	34.60	70	70	0.00	2025-09-21 00:00:00	t
\.


--
-- Data for Name: stages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stages (id, championship_id, track_id, stage_no, name, event_date, registration_opens_at, registration_closes_at, participants_limit, status, created_at, updated_at, archived_at, schedule_published_at) FROM stdin;
4	1	4	4	Этап 4 — Казань	2026-12-20	2026-11-23 14:03:45.335	2026-12-30 14:03:45.335	150	REGISTRATION_OPEN	2026-11-30 12:56:09.002	2026-11-30 14:03:48.842	\N	2026-11-30 14:03:48.497
5	1	9	5	Этап 5 — Екатеринбург	2027-02-14	2027-01-10 00:00:00	2027-02-07 00:00:00	100	DRAFT	2026-11-30 12:56:20.338	2026-11-30 14:03:49.598	\N	\N
6	1	8	6	Этап 6 — Сочи	2026-12-12	2026-10-20 00:00:00	2026-11-25 00:00:00	60	REGISTRATION_CLOSED	2026-11-30 12:56:20.347	2026-11-30 14:03:49.771	\N	2026-11-27 14:03:49.596
7	2	5	1	Этап 1 — Волоколамск	2025-05-18	2025-04-08 00:00:00	2025-05-13 00:00:00	80	PUBLISHED	2026-11-30 12:56:20.747	2026-11-30 14:03:50.205	\N	2025-04-08 00:00:00
8	2	6	2	Этап 2 — Красноярск	2025-07-13	2025-06-03 00:00:00	2025-07-08 00:00:00	80	PUBLISHED	2026-11-30 12:56:22.021	2026-11-30 14:03:50.615	\N	2025-06-03 00:00:00
9	2	8	3	Этап 3 — Сочи	2025-09-21	2025-08-12 00:00:00	2025-09-16 00:00:00	80	PUBLISHED	2026-11-30 12:56:23.276	2026-11-30 14:03:51.048	\N	2025-08-12 00:00:00
1	1	1	1	Этап 1 — Москва	2026-11-29	2026-11-23 14:03:45.335	2026-12-30 14:03:45.335	150	IN_PROGRESS	2026-11-30 12:56:08.982	2026-11-30 14:03:48.834	\N	\N
2	1	2	2	Этап 2 — Санкт-Петербург	2026-09-20	2026-11-23 14:03:45.335	2026-12-30 14:03:45.335	150	COMPLETED	2026-11-30 12:56:08.988	2026-11-30 14:03:48.838	\N	\N
3	1	3	3	Этап 3 — Нижний Новгород	2026-10-25	2026-11-23 14:03:45.335	2026-12-30 14:03:45.335	150	PUBLISHED	2026-11-30 12:56:08.995	2026-11-30 14:03:48.84	\N	\N
\.


--
-- Data for Name: team_members; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.team_members (team_id, driver_id, role, joined_at, left_at) FROM stdin;
5	4	MEMBER	2026-11-30 12:56:09.317	\N
5	5	MEMBER	2026-11-30 12:56:09.36	\N
1	5	MEMBER	2026-11-30 12:56:09.364	\N
1	6	CAPTAIN	2026-11-30 12:56:09.438	\N
2	7	MEMBER	2026-11-30 12:56:09.487	\N
3	8	MEMBER	2026-11-30 12:56:09.536	\N
4	9	MEMBER	2026-11-30 12:56:09.589	\N
5	10	MEMBER	2026-11-30 12:56:09.64	\N
1	11	CAPTAIN	2026-11-30 12:56:09.693	\N
2	12	MEMBER	2026-11-30 12:56:09.75	\N
3	13	MEMBER	2026-11-30 12:56:09.816	\N
5	15	MEMBER	2026-11-30 12:56:09.923	\N
1	16	CAPTAIN	2026-11-30 12:56:09.972	\N
2	17	MEMBER	2026-11-30 12:56:10.05	\N
3	18	MEMBER	2026-11-30 12:56:10.099	\N
4	19	MEMBER	2026-11-30 12:56:10.223	\N
5	20	MEMBER	2026-11-30 12:56:10.358	\N
1	21	CAPTAIN	2026-11-30 12:56:10.447	\N
2	22	MEMBER	2026-11-30 12:56:10.534	\N
3	23	MEMBER	2026-11-30 12:56:10.584	\N
4	24	MEMBER	2026-11-30 12:56:10.647	\N
5	25	MEMBER	2026-11-30 12:56:10.749	\N
1	26	CAPTAIN	2026-11-30 12:56:10.879	\N
2	27	MEMBER	2026-11-30 12:56:10.952	\N
3	28	MEMBER	2026-11-30 12:56:11.02	\N
5	30	MEMBER	2026-11-30 12:56:11.151	\N
1	31	CAPTAIN	2026-11-30 12:56:11.216	\N
2	32	MEMBER	2026-11-30 12:56:11.274	\N
3	33	MEMBER	2026-11-30 12:56:11.337	\N
4	34	MEMBER	2026-11-30 12:56:11.392	\N
5	35	MEMBER	2026-11-30 12:56:11.459	\N
1	36	CAPTAIN	2026-11-30 12:56:11.524	\N
2	37	MEMBER	2026-11-30 12:56:11.577	\N
3	38	MEMBER	2026-11-30 12:56:11.634	\N
4	39	MEMBER	2026-11-30 12:56:11.687	\N
5	40	MEMBER	2026-11-30 12:56:11.748	\N
1	41	CAPTAIN	2026-11-30 12:56:11.813	\N
2	42	MEMBER	2026-11-30 12:56:11.89	\N
3	43	MEMBER	2026-11-30 12:56:11.963	\N
5	45	MEMBER	2026-11-30 12:56:12.102	\N
1	46	CAPTAIN	2026-11-30 12:56:12.172	\N
2	47	MEMBER	2026-11-30 12:56:12.221	\N
3	48	MEMBER	2026-11-30 12:56:12.276	\N
4	49	MEMBER	2026-11-30 12:56:12.321	\N
5	50	MEMBER	2026-11-30 12:56:12.371	\N
1	51	CAPTAIN	2026-11-30 12:56:12.452	\N
2	52	MEMBER	2026-11-30 12:56:12.513	\N
3	53	MEMBER	2026-11-30 12:56:12.57	\N
4	54	MEMBER	2026-11-30 12:56:12.623	\N
5	55	MEMBER	2026-11-30 12:56:12.698	\N
1	56	CAPTAIN	2026-11-30 12:56:12.754	\N
2	57	MEMBER	2026-11-30 12:56:12.817	\N
3	58	MEMBER	2026-11-30 12:56:12.867	\N
5	60	MEMBER	2026-11-30 12:56:12.962	\N
1	61	CAPTAIN	2026-11-30 12:56:13.031	\N
2	62	MEMBER	2026-11-30 12:56:13.086	\N
3	63	MEMBER	2026-11-30 12:56:13.136	\N
4	64	MEMBER	2026-11-30 12:56:13.196	\N
5	65	MEMBER	2026-11-30 12:56:13.255	\N
1	66	CAPTAIN	2026-11-30 12:56:13.305	\N
2	67	MEMBER	2026-11-30 12:56:13.363	\N
3	68	MEMBER	2026-11-30 12:56:13.421	\N
4	69	MEMBER	2026-11-30 12:56:13.493	\N
5	70	MEMBER	2026-11-30 12:56:13.563	\N
1	71	CAPTAIN	2026-11-30 12:56:13.617	\N
2	72	MEMBER	2026-11-30 12:56:13.662	\N
3	73	MEMBER	2026-11-30 12:56:13.716	\N
5	75	MEMBER	2026-11-30 12:56:13.835	\N
1	76	CAPTAIN	2026-11-30 12:56:13.899	\N
2	77	MEMBER	2026-11-30 12:56:13.958	\N
3	78	MEMBER	2026-11-30 12:56:14.049	\N
4	79	MEMBER	2026-11-30 12:56:14.121	\N
5	80	MEMBER	2026-11-30 12:56:14.171	\N
1	81	CAPTAIN	2026-11-30 12:56:14.229	\N
2	82	MEMBER	2026-11-30 12:56:14.293	\N
3	83	MEMBER	2026-11-30 12:56:14.354	\N
4	84	MEMBER	2026-11-30 12:56:14.411	\N
5	85	MEMBER	2026-11-30 12:56:14.491	\N
1	86	CAPTAIN	2026-11-30 12:56:14.616	\N
2	87	MEMBER	2026-11-30 12:56:14.703	\N
3	88	MEMBER	2026-11-30 12:56:14.768	\N
5	90	MEMBER	2026-11-30 12:56:14.896	\N
1	91	CAPTAIN	2026-11-30 12:56:14.952	\N
2	92	MEMBER	2026-11-30 12:56:15	\N
3	93	MEMBER	2026-11-30 12:56:15.063	\N
4	94	MEMBER	2026-11-30 12:56:15.128	\N
5	95	MEMBER	2026-11-30 12:56:15.182	\N
1	96	CAPTAIN	2026-11-30 12:56:15.232	\N
2	97	MEMBER	2026-11-30 12:56:15.288	\N
3	98	MEMBER	2026-11-30 12:56:15.345	\N
4	99	MEMBER	2026-11-30 12:56:15.424	\N
5	100	MEMBER	2026-11-30 12:56:15.488	\N
1	101	CAPTAIN	2026-11-30 12:56:15.555	\N
2	102	MEMBER	2026-11-30 12:56:15.64	\N
3	103	MEMBER	2026-11-30 12:56:15.729	\N
5	105	MEMBER	2026-11-30 12:56:15.882	\N
1	106	CAPTAIN	2026-11-30 12:56:15.956	\N
2	107	MEMBER	2026-11-30 12:56:16.037	\N
3	108	MEMBER	2026-11-30 12:56:16.112	\N
4	109	MEMBER	2026-11-30 12:56:16.174	\N
5	110	MEMBER	2026-11-30 12:56:16.223	\N
1	111	CAPTAIN	2026-11-30 12:56:16.276	\N
2	112	MEMBER	2026-11-30 12:56:16.317	\N
3	113	MEMBER	2026-11-30 12:56:16.362	\N
4	114	MEMBER	2026-11-30 12:56:16.416	\N
5	115	MEMBER	2026-11-30 12:56:16.463	\N
1	116	CAPTAIN	2026-11-30 12:56:16.515	\N
2	117	MEMBER	2026-11-30 12:56:16.573	\N
3	118	MEMBER	2026-11-30 12:56:16.635	\N
5	120	MEMBER	2026-11-30 12:56:16.815	\N
1	121	CAPTAIN	2026-11-30 12:56:16.891	\N
2	122	MEMBER	2026-11-30 12:56:16.989	\N
3	123	MEMBER	2026-11-30 12:56:17.044	\N
4	124	MEMBER	2026-11-30 12:56:17.119	\N
5	125	MEMBER	2026-11-30 12:56:17.183	\N
1	126	CAPTAIN	2026-11-30 12:56:17.245	\N
2	127	MEMBER	2026-11-30 12:56:17.305	\N
3	128	MEMBER	2026-11-30 12:56:17.355	\N
4	129	MEMBER	2026-11-30 12:56:17.4	\N
5	130	MEMBER	2026-11-30 12:56:17.442	\N
1	131	CAPTAIN	2026-11-30 12:56:17.507	\N
2	1	MEMBER	2026-11-30 12:56:09.111	\N
2	2	MEMBER	2026-11-30 12:56:09.194	\N
3	3	MEMBER	2026-11-30 12:56:09.248	\N
4	3	MEMBER	2026-11-30 12:56:09.251	\N
4	4	MEMBER	2026-11-30 12:56:09.311	\N
1	1	CAPTAIN	2026-11-30 12:56:09.104	\N
3	2	MEMBER	2026-11-30 12:56:09.197	\N
4	14	MEMBER	2026-11-30 12:56:09.874	\N
4	29	MEMBER	2026-11-30 12:56:11.091	\N
4	44	MEMBER	2026-11-30 12:56:12.038	\N
4	59	MEMBER	2026-11-30 12:56:12.917	\N
4	74	MEMBER	2026-11-30 12:56:13.773	\N
4	89	MEMBER	2026-11-30 12:56:14.834	\N
4	104	MEMBER	2026-11-30 12:56:15.809	\N
4	119	MEMBER	2026-11-30 12:56:16.704	\N
2	132	MEMBER	2026-11-30 12:56:17.567	\N
3	133	MEMBER	2026-11-30 12:56:17.622	\N
4	134	MEMBER	2026-11-30 12:56:17.675	\N
\.


--
-- Data for Name: teams; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.teams (id, name, city, founded_year, created_at, updated_at, archived_at, coach_id) FROM stdin;
1	Drift Kings	Москва	2018	2026-11-30 12:56:09.01	2026-11-30 12:56:09.01	\N	1
2	Smoke Squad	Москва	2019	2026-11-30 12:56:09.027	2026-11-30 12:56:09.027	\N	2
3	Angle Masters	Москва	2020	2026-11-30 12:56:09.034	2026-11-30 12:56:09.034	\N	3
4	Tire Burners	Москва	2021	2026-11-30 12:56:09.048	2026-11-30 12:56:09.048	\N	4
5	Sideways Co	Москва	2022	2026-11-30 12:56:09.059	2026-11-30 12:56:09.059	\N	5
\.


--
-- Data for Name: ticket_reservations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ticket_reservations (id, code, stage_id, full_name, phone, quantity, ticket_type, status, created_at, issued_at, issued_by, user_id) FROM stdin;
393	DC-BU2DAA	4	Павлов Иван	+79101000000	1	PADDOCK	CANCELLED	2026-11-30 12:03:49.783	\N	5	17
394	DC-SKAEAA	6	Соколов Артём	+79471048271	2	STANDARD	ISSUED	2026-11-30 07:03:49.783	2026-12-01 07:03:49.783	5	24
395	DC-9AJEAA	4	Лебедев Никита	+79841096542	3	STANDARD	RESERVED	2026-11-30 02:03:49.783	\N	\N	31
396	DC-Q2REAA	6	Попов Егор	+79311144813	4	STANDARD	RESERVED	2026-11-29 21:03:49.783	\N	\N	38
397	DC-7RZEAA	4	Морозов Кирилл	+79681193084	1	STANDARD	RESERVED	2026-11-29 16:03:49.783	\N	\N	45
398	DC-NH9EAA	6	Иванов Роман	+79151241355	2	PADDOCK	RESERVED	2026-11-29 11:03:49.783	\N	\N	52
399	DC-58GFAA	4	Михайлов Павел	+79521289626	3	STANDARD	ISSUED	2026-11-29 06:03:49.783	2026-11-30 06:03:49.783	5	59
400	DC-LYQFAA	6	Семёнов Михаил	+79891337897	4	STANDARD	RESERVED	2026-11-29 01:03:49.783	\N	\N	66
401	DC-3PYFAA	4	Васильев Алексей	+79361386168	1	STANDARD	RESERVED	2026-11-28 20:03:49.783	\N	\N	73
402	DC-JF8FAA	6	Волков Дмитрий	+79731434439	2	STANDARD	RESERVED	2026-11-28 15:03:49.783	\N	\N	80
403	DC-Z6FGAA	4	Смирнов Сергей	+79201482710	3	PADDOCK	RESERVED	2026-11-28 10:03:49.783	\N	\N	87
404	DC-GWPGAA	6	Новиков Максим	+79571530981	4	STANDARD	CANCELLED	2026-11-28 05:03:49.783	\N	5	94
405	DC-XMXGAA	4	Егоров Иван	+79941579252	1	STANDARD	RESERVED	2026-11-28 00:03:49.783	\N	\N	101
406	DC-ED7GAA	6	Петров Артём	+79411627523	2	STANDARD	RESERVED	2026-11-27 19:03:49.783	\N	\N	108
407	DC-V4EHAA	4	Алексеев Никита	+79781675794	3	STANDARD	RESERVED	2026-11-27 14:03:49.783	\N	\N	115
408	DC-CUNHAA	6	Кузнецов Егор	+79251724065	4	PADDOCK	RESERVED	2026-11-27 09:03:49.783	\N	\N	122
409	DC-TKWHAA	4	Фёдоров Кирилл	+79621772336	1	STANDARD	ISSUED	2026-11-27 04:03:49.783	2026-11-28 04:03:49.783	5	129
410	DC-AB6HAA	6	Павлов Роман	+79991820607	2	STANDARD	RESERVED	2026-11-26 23:03:49.783	\N	\N	136
411	DC-R2DJAA	4	Соколов Павел	+79461868878	3	STANDARD	RESERVED	2026-11-26 18:03:49.783	\N	\N	143
412	DC-8RMJAA	6	Лебедев Михаил	+79831917149	4	STANDARD	RESERVED	2026-11-26 13:03:49.783	\N	\N	150
413	DC-PHVJAA	4	Петров Павел	+79301965420	1	PADDOCK	RESERVED	2026-11-26 08:03:49.783	\N	\N	23
414	DC-684JAA	6	Алексеев Михаил	+79672013691	2	STANDARD	ISSUED	2026-11-26 03:03:49.783	2026-11-27 03:03:49.783	5	30
415	DC-MYCKAA	4	Кузнецов Алексей	+79142061962	3	STANDARD	CANCELLED	2026-11-25 22:03:49.783	\N	5	37
416	DC-4PLKAA	6	Фёдоров Дмитрий	+79512110233	4	STANDARD	RESERVED	2026-11-25 17:03:49.783	\N	\N	44
417	DC-KFUKAA	4	Павлов Сергей	+79882158504	1	STANDARD	RESERVED	2026-11-25 12:03:49.783	\N	\N	51
418	DC-263KAA	6	Соколов Максим	+79352206775	2	PADDOCK	RESERVED	2026-11-25 07:03:49.783	\N	\N	58
419	DC-HWBLAA	4	Лебедев Иван	+79722255046	3	STANDARD	ISSUED	2026-11-25 02:03:49.783	2026-11-26 02:03:49.783	5	65
420	DC-YMKLAA	6	Попов Артём	+79192303317	4	STANDARD	RESERVED	2026-11-24 21:03:49.783	\N	\N	72
421	DC-FDTLAA	4	Морозов Никита	+79562351588	1	STANDARD	RESERVED	2026-11-24 16:03:49.783	\N	\N	79
422	DC-W42LAA	6	Иванов Егор	+79932399859	2	STANDARD	RESERVED	2026-11-24 11:03:49.783	\N	\N	86
423	DC-DUAMAA	4	Михайлов Кирилл	+79402448130	3	PADDOCK	RESERVED	2026-11-24 06:03:49.783	\N	\N	93
424	DC-UKJMAA	6	Семёнов Роман	+79772496401	4	STANDARD	ISSUED	2026-11-24 01:03:49.783	2026-11-25 01:03:49.783	5	100
425	DC-BBSMAA	4	Васильев Павел	+79242544672	1	STANDARD	RESERVED	2026-11-23 20:03:49.783	\N	\N	107
426	DC-S2ZMAA	6	Волков Михаил	+79612592943	2	STANDARD	CANCELLED	2026-11-23 15:03:49.783	\N	5	114
427	DC-9R9MAA	4	Смирнов Алексей	+79982641214	3	STANDARD	RESERVED	2026-11-23 10:03:49.783	\N	\N	121
428	DC-QHHNAA	6	Новиков Дмитрий	+79452689485	4	PADDOCK	RESERVED	2026-11-23 05:03:49.783	\N	\N	128
429	DC-78QNAA	4	Егоров Сергей	+79822737756	1	STANDARD	ISSUED	2026-11-23 00:03:49.783	2026-11-24 00:03:49.783	5	135
430	DC-NYYNAA	6	Петров Максим	+79292786027	2	STANDARD	RESERVED	2026-11-22 19:03:49.783	\N	\N	142
431	DC-5P8NAA	4	Алексеев Иван	+79662834298	3	STANDARD	RESERVED	2026-11-22 14:03:49.783	\N	\N	149
432	DC-LFGPAA	6	Васильев Максим	+79132882569	4	STANDARD	RESERVED	2026-11-22 09:03:49.783	\N	\N	22
433	DC-36PPAA	4	Волков Иван	+79502930840	1	PADDOCK	RESERVED	2026-11-22 04:03:49.783	\N	\N	29
434	DC-JWXPAA	6	Смирнов Артём	+79872979111	2	STANDARD	ISSUED	2026-11-21 23:03:49.783	2026-11-22 23:03:49.783	5	36
435	DC-ZM7PAA	4	Новиков Никита	+79343027382	3	STANDARD	RESERVED	2026-11-21 18:03:49.783	\N	\N	43
436	DC-GDFQAA	6	Егоров Егор	+79713075653	4	STANDARD	RESERVED	2026-11-21 13:03:49.783	\N	\N	50
437	DC-X4NQAA	4	Петров Кирилл	+79183123924	1	STANDARD	CANCELLED	2026-11-21 08:03:49.783	\N	5	57
438	DC-EUWQAA	6	Алексеев Роман	+79553172195	2	PADDOCK	RESERVED	2026-11-21 03:03:49.783	\N	\N	64
439	DC-VK6QAA	4	Кузнецов Павел	+79923220466	3	STANDARD	ISSUED	2026-11-20 22:03:49.783	2026-11-21 22:03:49.783	5	71
440	DC-CBERAA	6	Фёдоров Михаил	+79393268737	4	STANDARD	RESERVED	2026-11-20 17:03:49.783	\N	\N	78
441	DC-T2MRAA	4	Павлов Алексей	+79763317008	1	STANDARD	RESERVED	2026-11-20 12:03:49.783	\N	\N	85
442	DC-ASVRAA	6	Соколов Дмитрий	+79233365279	2	STANDARD	RESERVED	2026-11-20 07:03:49.783	\N	\N	92
443	DC-RH5RAA	4	Лебедев Сергей	+79603413550	3	PADDOCK	RESERVED	2026-11-20 02:03:49.783	\N	\N	99
444	DC-88CSAA	6	Попов Максим	+79973461821	4	STANDARD	ISSUED	2026-11-19 21:03:49.783	2026-11-20 21:03:49.783	5	106
445	DC-PYLSAA	4	Морозов Иван	+79443510092	1	STANDARD	RESERVED	2026-11-19 16:03:49.783	\N	\N	113
446	DC-6PUSAA	6	Иванов Артём	+79813558363	2	STANDARD	RESERVED	2026-11-19 11:03:49.783	\N	\N	120
447	DC-MF4SAA	4	Михайлов Никита	+79283606634	3	STANDARD	RESERVED	2026-11-19 06:03:49.783	\N	\N	127
448	DC-46BTAA	6	Семёнов Егор	+79653654905	4	PADDOCK	CANCELLED	2026-11-19 01:03:49.783	\N	5	134
449	DC-KWKTAA	4	Васильев Кирилл	+79123703176	1	STANDARD	ISSUED	2026-11-18 20:03:49.783	2026-11-19 20:03:49.783	5	141
450	DC-2MTTAA	6	Волков Роман	+79493751447	2	STANDARD	RESERVED	2026-11-18 15:03:49.783	\N	\N	148
451	DC-HD3TAA	4	Попов Кирилл	+79863799718	3	STANDARD	RESERVED	2026-11-18 10:03:49.783	\N	\N	21
452	DC-Y4AUAA	6	Морозов Роман	+79333847989	4	STANDARD	RESERVED	2026-11-18 05:03:49.783	\N	\N	28
453	DC-FUJUAA	4	Иванов Павел	+79703896260	1	PADDOCK	RESERVED	2026-11-18 00:03:49.783	\N	\N	35
454	DC-WKSUAA	6	Михайлов Михаил	+79173944531	2	STANDARD	ISSUED	2026-11-17 19:03:49.783	2026-11-18 19:03:49.783	5	42
455	DC-DB2UAA	4	Семёнов Алексей	+79543992802	3	STANDARD	RESERVED	2026-11-17 14:03:49.783	\N	\N	49
456	DC-U29UAA	6	Васильев Дмитрий	+79914041073	4	STANDARD	RESERVED	2026-11-17 09:03:49.783	\N	\N	56
457	DC-BSHVAA	4	Волков Сергей	+79384089344	1	STANDARD	RESERVED	2026-11-17 04:03:49.783	\N	\N	63
458	DC-SHRVAA	6	Смирнов Максим	+79754137615	2	PADDOCK	RESERVED	2026-11-16 23:03:49.783	\N	\N	70
459	DC-98YVAA	4	Новиков Иван	+79224185886	3	STANDARD	CANCELLED	2026-11-16 18:03:49.783	\N	5	77
460	DC-QY8VAA	6	Егоров Артём	+79594234157	4	STANDARD	RESERVED	2026-11-16 13:03:49.783	\N	\N	84
461	DC-7PGWAA	4	Петров Никита	+79964282428	1	STANDARD	RESERVED	2026-11-16 08:03:49.783	\N	\N	91
462	DC-NFQWAA	6	Алексеев Егор	+79434330699	2	STANDARD	RESERVED	2026-11-16 03:03:49.783	\N	\N	98
463	DC-56XWAA	4	Кузнецов Кирилл	+79804378970	3	PADDOCK	RESERVED	2026-11-15 22:03:49.783	\N	\N	105
464	DC-LW7WAA	6	Фёдоров Роман	+79274427241	4	STANDARD	ISSUED	2026-11-15 17:03:49.783	2026-11-16 17:03:49.783	5	112
465	DC-3MFXAA	4	Павлов Павел	+79644475512	1	STANDARD	RESERVED	2026-11-15 12:03:49.783	\N	\N	119
466	DC-JDPXAA	6	Соколов Михаил	+79114523783	2	STANDARD	RESERVED	2026-11-15 07:03:49.783	\N	\N	126
467	DC-Z4WXAA	4	Лебедев Алексей	+79484572054	3	STANDARD	RESERVED	2026-11-15 02:03:49.783	\N	\N	133
468	DC-GU6XAA	6	Попов Дмитрий	+79854620325	4	PADDOCK	RESERVED	2026-11-14 21:03:49.783	\N	\N	140
469	DC-XKEYAA	4	Морозов Сергей	+79324668596	1	STANDARD	ISSUED	2026-11-14 16:03:49.783	2026-11-15 16:03:49.783	5	147
470	DC-EBNYAA	6	Кузнецов Дмитрий	+79694716867	2	STANDARD	CANCELLED	2026-11-14 11:03:49.783	\N	5	20
471	DC-V2VYAA	4	Фёдоров Сергей	+79164765138	3	STANDARD	RESERVED	2026-11-14 06:03:49.783	\N	\N	27
472	DC-CS5YAA	6	Павлов Максим	+79534813409	4	STANDARD	RESERVED	2026-11-14 01:03:49.783	\N	\N	34
473	DC-THDZAA	4	Соколов Иван	+79904861680	1	PADDOCK	RESERVED	2026-11-13 20:03:49.783	\N	\N	41
474	DC-A9LZAA	6	Лебедев Артём	+79374909951	2	STANDARD	ISSUED	2026-11-13 15:03:49.783	2026-11-14 15:03:49.783	5	48
475	DC-RYUZAA	4	Попов Никита	+79744958222	3	STANDARD	RESERVED	2026-11-13 10:03:49.783	\N	\N	55
476	DC-8P4ZAA	6	Морозов Егор	+79215006493	4	STANDARD	RESERVED	2026-11-13 05:03:49.783	\N	\N	62
477	DC-PFC2AA	4	Иванов Кирилл	+79585054764	1	STANDARD	RESERVED	2026-11-13 00:03:49.783	\N	\N	69
478	DC-66K2AA	6	Михайлов Роман	+79955103035	2	PADDOCK	RESERVED	2026-11-12 19:03:49.783	\N	\N	76
479	DC-MWT2AA	4	Семёнов Павел	+79425151306	3	STANDARD	ISSUED	2026-11-12 14:03:49.783	2026-11-13 14:03:49.783	5	83
480	DC-4M32AA	6	Васильев Михаил	+79795199577	4	STANDARD	RESERVED	2026-11-12 09:03:49.783	\N	\N	90
481	DC-KDB3AA	4	Волков Алексей	+79265247848	1	STANDARD	CANCELLED	2026-11-12 04:03:49.783	\N	5	97
482	DC-24J3AA	6	Смирнов Дмитрий	+79635296119	2	STANDARD	RESERVED	2026-11-11 23:03:49.783	\N	\N	104
483	DC-HUS3AA	4	Новиков Сергей	+79105344390	3	PADDOCK	RESERVED	2026-11-11 18:03:49.783	\N	\N	111
484	DC-YK23AA	6	Егоров Максим	+79475392661	4	STANDARD	ISSUED	2026-11-11 13:03:49.783	2026-11-12 13:03:49.783	5	118
485	DC-FBA4AA	4	Петров Иван	+79845440932	1	STANDARD	RESERVED	2026-11-11 08:03:49.783	\N	\N	125
486	DC-W2H4AA	6	Алексеев Артём	+79315489203	2	STANDARD	RESERVED	2026-11-11 03:03:49.783	\N	\N	132
487	DC-DSR4AA	4	Кузнецов Никита	+79685537474	3	STANDARD	RESERVED	2026-11-10 22:03:49.783	\N	\N	139
488	DC-UHZ4AA	6	Фёдоров Егор	+79155585745	4	PADDOCK	RESERVED	2026-11-10 17:03:49.783	\N	\N	146
489	DC-B984AA	4	Смирнов Никита	+79525634016	1	STANDARD	ISSUED	2026-11-10 12:03:49.783	2026-11-11 12:03:49.783	5	19
490	DC-SYG5AA	6	Новиков Егор	+79895682287	2	STANDARD	RESERVED	2026-11-10 07:03:49.783	\N	\N	26
491	DC-9PQ5AA	4	Егоров Кирилл	+79365730558	3	STANDARD	RESERVED	2026-11-10 02:03:49.783	\N	\N	33
492	DC-QFY5AA	6	Петров Роман	+79735778829	4	STANDARD	CANCELLED	2026-11-09 21:03:49.783	\N	5	40
493	DC-7675AA	4	Алексеев Павел	+79205827100	1	PADDOCK	RESERVED	2026-11-09 16:03:49.783	\N	\N	47
494	DC-NWF6AA	6	Кузнецов Михаил	+79575875371	2	STANDARD	ISSUED	2026-11-09 11:03:49.783	2026-11-10 11:03:49.783	5	54
495	DC-5MP6AA	4	Фёдоров Алексей	+79945923642	3	STANDARD	RESERVED	2026-11-09 06:03:49.783	\N	\N	61
496	DC-LDX6AA	6	Павлов Дмитрий	+79415971913	4	STANDARD	RESERVED	2026-11-09 01:03:49.783	\N	\N	68
497	DC-3466AA	4	Соколов Сергей	+79786020184	1	STANDARD	RESERVED	2026-11-08 20:03:49.783	\N	\N	75
498	DC-JUE7AA	6	Лебедев Максим	+79256068455	2	PADDOCK	RESERVED	2026-11-08 15:03:49.783	\N	\N	82
499	DC-ZKN7AA	4	Попов Иван	+79626116726	3	STANDARD	ISSUED	2026-11-08 10:03:49.783	2026-11-09 10:03:49.783	5	89
500	DC-GBW7AA	6	Морозов Артём	+79996164997	4	STANDARD	RESERVED	2026-11-08 05:03:49.783	\N	\N	96
501	DC-X257AA	4	Иванов Никита	+79466213268	1	STANDARD	RESERVED	2026-11-08 00:03:49.783	\N	\N	103
502	DC-ESD8AA	6	Михайлов Егор	+79836261539	2	STANDARD	RESERVED	2026-11-07 19:03:49.783	\N	\N	110
503	DC-VHM8AA	4	Семёнов Кирилл	+79306309810	3	PADDOCK	CANCELLED	2026-11-07 14:03:49.783	\N	5	117
504	DC-C9U8AA	6	Васильев Роман	+79676358081	4	STANDARD	ISSUED	2026-11-07 09:03:49.783	2026-11-08 09:03:49.783	5	124
505	DC-TY48AA	4	Волков Павел	+79146406352	1	STANDARD	RESERVED	2026-11-07 04:03:49.783	\N	\N	131
506	DC-AQC9AA	6	Смирнов Михаил	+79516454623	2	STANDARD	RESERVED	2026-11-06 23:03:49.783	\N	\N	138
507	DC-RFL9AA	4	Новиков Алексей	+79886502894	3	STANDARD	RESERVED	2026-11-06 18:03:49.783	\N	\N	145
508	DC-86T9AA	6	Иванов Михаил	+79356551165	4	PADDOCK	RESERVED	2026-11-06 13:03:49.783	\N	\N	18
509	DC-PW39AA	4	Михайлов Алексей	+79726599436	1	STANDARD	ISSUED	2026-11-06 08:03:49.783	2026-11-07 08:03:49.783	5	25
510	DC-6MBABA	6	Семёнов Дмитрий	+79196647707	2	STANDARD	RESERVED	2026-11-06 03:03:49.783	\N	\N	32
511	DC-DEMO26	4	Михайлов Дмитрий	+79001234567	2	STANDARD	RESERVED	2026-11-30 13:03:49.783	\N	\N	8
512	DC-GUEST1	6	Михайлов Дмитрий	+79001234567	3	PADDOCK	ISSUED	2026-11-26 14:03:49.783	2026-11-28 14:03:49.783	5	8
513	DC-GUEST2	6	Михайлов Дмитрий	+79001234567	1	STANDARD	CANCELLED	2026-11-24 14:03:49.783	\N	\N	8
\.


--
-- Data for Name: tracks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tracks (id, name, city, address, length_m, surface, created_at, updated_at, archived_at) FROM stdin;
1	Учебная трасса	Москва	Москва, ул. Автозаводская, 23	900	асфальт	2026-11-30 12:56:08.976	2026-11-30 14:03:48.81	\N
2	Igora Drive	Санкт-Петербург	Ленинградская обл., Приозерское ш., 54 км	1200	асфальт	2026-11-30 12:56:18.512	2026-11-30 14:03:48.814	\N
3	Нижегородское кольцо	Нижний Новгород	Нижегородская обл., Богородский р-н	1100	асфальт	2026-11-30 12:56:18.524	2026-11-30 14:03:48.817	\N
4	Kazan Ring	Казань	Республика Татарстан, Высокогорский р-н	1350	асфальт	2026-11-30 12:56:18.537	2026-11-30 14:03:48.82	\N
5	Moscow Raceway	Волоколамск	Московская обл., Волоколамский г.о.	1500	асфальт	2026-11-30 12:56:18.553	2026-11-30 14:03:48.823	\N
6	Красное кольцо	Красноярск	Красноярский край, Емельяновский р-н	1000	асфальт	2026-11-30 12:56:18.568	2026-11-30 14:03:48.826	\N
9	Уральское кольцо	Екатеринбург	Свердловская обл., Берёзовский г.о.	1250	асфальт	2026-11-30 13:01:35.347	2026-11-30 14:03:48.829	\N
8	Sochi Autodrom	Сочи	Сочи, Олимпийский пр-т, 23	1400	асфальт	2026-11-30 12:56:18.59	2026-11-30 14:03:48.832	\N
\.


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_roles (user_id, role_id, granted_by, granted_at) FROM stdin;
1	1	\N	2026-11-30 14:03:43.401
2	1	\N	2026-11-30 14:03:43.415
3	2	\N	2026-11-30 14:03:43.429
4	2	\N	2026-11-30 14:03:43.443
5	3	\N	2026-11-30 14:03:43.459
6	3	\N	2026-11-30 14:03:43.471
7	3	\N	2026-11-30 14:03:43.485
8	6	\N	2026-11-30 14:03:43.5
9	4	\N	2026-11-30 14:03:43.516
10	4	\N	2026-11-30 14:03:43.531
11	4	\N	2026-11-30 14:03:43.544
12	4	\N	2026-11-30 14:03:43.556
13	4	\N	2026-11-30 14:03:43.57
14	4	\N	2026-11-30 14:03:43.584
15	4	\N	2026-11-30 14:03:43.597
16	4	\N	2026-11-30 14:03:43.609
17	5	\N	2026-11-30 14:03:43.625
18	5	\N	2026-11-30 14:03:43.638
19	5	\N	2026-11-30 14:03:43.652
20	5	\N	2026-11-30 14:03:43.664
21	5	\N	2026-11-30 14:03:43.677
22	5	\N	2026-11-30 14:03:43.69
23	5	\N	2026-11-30 14:03:43.703
24	5	\N	2026-11-30 14:03:43.716
25	5	\N	2026-11-30 14:03:43.729
26	5	\N	2026-11-30 14:03:43.741
27	5	\N	2026-11-30 14:03:43.753
28	5	\N	2026-11-30 14:03:43.764
29	5	\N	2026-11-30 14:03:43.775
30	5	\N	2026-11-30 14:03:43.787
31	5	\N	2026-11-30 14:03:43.8
32	5	\N	2026-11-30 14:03:43.812
33	5	\N	2026-11-30 14:03:43.824
34	5	\N	2026-11-30 14:03:43.836
35	5	\N	2026-11-30 14:03:43.848
36	5	\N	2026-11-30 14:03:43.859
37	5	\N	2026-11-30 14:03:43.871
38	5	\N	2026-11-30 14:03:43.882
39	5	\N	2026-11-30 14:03:43.896
40	5	\N	2026-11-30 14:03:43.913
41	5	\N	2026-11-30 14:03:43.927
42	5	\N	2026-11-30 14:03:43.943
43	5	\N	2026-11-30 14:03:43.956
44	5	\N	2026-11-30 14:03:43.969
45	5	\N	2026-11-30 14:03:43.985
46	5	\N	2026-11-30 14:03:43.999
47	5	\N	2026-11-30 14:03:44.012
48	5	\N	2026-11-30 14:03:44.025
49	5	\N	2026-11-30 14:03:44.043
50	5	\N	2026-11-30 14:03:44.074
51	5	\N	2026-11-30 14:03:44.097
52	5	\N	2026-11-30 14:03:44.116
53	5	\N	2026-11-30 14:03:44.135
54	5	\N	2026-11-30 14:03:44.149
55	5	\N	2026-11-30 14:03:44.162
56	5	\N	2026-11-30 14:03:44.176
57	5	\N	2026-11-30 14:03:44.193
58	5	\N	2026-11-30 14:03:44.211
59	5	\N	2026-11-30 14:03:44.225
60	5	\N	2026-11-30 14:03:44.238
61	5	\N	2026-11-30 14:03:44.248
62	5	\N	2026-11-30 14:03:44.259
63	5	\N	2026-11-30 14:03:44.27
64	5	\N	2026-11-30 14:03:44.28
65	5	\N	2026-11-30 14:03:44.291
66	5	\N	2026-11-30 14:03:44.301
67	5	\N	2026-11-30 14:03:44.311
68	5	\N	2026-11-30 14:03:44.322
69	5	\N	2026-11-30 14:03:44.332
70	5	\N	2026-11-30 14:03:44.342
71	5	\N	2026-11-30 14:03:44.356
72	5	\N	2026-11-30 14:03:44.373
73	5	\N	2026-11-30 14:03:44.386
74	5	\N	2026-11-30 14:03:44.398
75	5	\N	2026-11-30 14:03:44.409
76	5	\N	2026-11-30 14:03:44.421
77	5	\N	2026-11-30 14:03:44.433
78	5	\N	2026-11-30 14:03:44.445
79	5	\N	2026-11-30 14:03:44.457
80	5	\N	2026-11-30 14:03:44.468
81	5	\N	2026-11-30 14:03:44.48
82	5	\N	2026-11-30 14:03:44.492
83	5	\N	2026-11-30 14:03:44.509
84	5	\N	2026-11-30 14:03:44.529
85	5	\N	2026-11-30 14:03:44.541
86	5	\N	2026-11-30 14:03:44.554
87	5	\N	2026-11-30 14:03:44.566
88	5	\N	2026-11-30 14:03:44.577
89	5	\N	2026-11-30 14:03:44.588
90	5	\N	2026-11-30 14:03:44.601
91	5	\N	2026-11-30 14:03:44.615
92	5	\N	2026-11-30 14:03:44.626
93	5	\N	2026-11-30 14:03:44.637
94	5	\N	2026-11-30 14:03:44.648
95	5	\N	2026-11-30 14:03:44.659
96	5	\N	2026-11-30 14:03:44.673
97	5	\N	2026-11-30 14:03:44.685
98	5	\N	2026-11-30 14:03:44.696
99	5	\N	2026-11-30 14:03:44.708
100	5	\N	2026-11-30 14:03:44.72
101	5	\N	2026-11-30 14:03:44.731
102	5	\N	2026-11-30 14:03:44.742
103	5	\N	2026-11-30 14:03:44.755
104	5	\N	2026-11-30 14:03:44.767
105	5	\N	2026-11-30 14:03:44.779
106	5	\N	2026-11-30 14:03:44.789
107	5	\N	2026-11-30 14:03:44.8
108	5	\N	2026-11-30 14:03:44.811
109	5	\N	2026-11-30 14:03:44.824
110	5	\N	2026-11-30 14:03:44.838
111	5	\N	2026-11-30 14:03:44.85
112	5	\N	2026-11-30 14:03:44.869
113	5	\N	2026-11-30 14:03:44.887
114	5	\N	2026-11-30 14:03:44.903
115	5	\N	2026-11-30 14:03:44.915
116	5	\N	2026-11-30 14:03:44.928
117	5	\N	2026-11-30 14:03:44.941
118	5	\N	2026-11-30 14:03:44.954
119	5	\N	2026-11-30 14:03:44.965
120	5	\N	2026-11-30 14:03:44.975
121	5	\N	2026-11-30 14:03:44.986
122	5	\N	2026-11-30 14:03:44.996
123	5	\N	2026-11-30 14:03:45.007
124	5	\N	2026-11-30 14:03:45.022
125	5	\N	2026-11-30 14:03:45.034
126	5	\N	2026-11-30 14:03:45.047
127	5	\N	2026-11-30 14:03:45.064
128	5	\N	2026-11-30 14:03:45.078
129	5	\N	2026-11-30 14:03:45.09
130	5	\N	2026-11-30 14:03:45.102
131	5	\N	2026-11-30 14:03:45.114
132	5	\N	2026-11-30 14:03:45.125
133	5	\N	2026-11-30 14:03:45.136
134	5	\N	2026-11-30 14:03:45.147
135	5	\N	2026-11-30 14:03:45.158
136	5	\N	2026-11-30 14:03:45.168
137	5	\N	2026-11-30 14:03:45.178
138	5	\N	2026-11-30 14:03:45.187
139	5	\N	2026-11-30 14:03:45.197
140	5	\N	2026-11-30 14:03:45.207
141	5	\N	2026-11-30 14:03:45.216
142	5	\N	2026-11-30 14:03:45.227
143	5	\N	2026-11-30 14:03:45.237
144	5	\N	2026-11-30 14:03:45.247
145	5	\N	2026-11-30 14:03:45.257
146	5	\N	2026-11-30 14:03:45.267
147	5	\N	2026-11-30 14:03:45.277
148	5	\N	2026-11-30 14:03:45.287
149	5	\N	2026-11-30 14:03:45.297
150	5	\N	2026-11-30 14:03:45.307
\.


--
-- Data for Name: user_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_settings (user_id, theme, locale, date_format, page_size, default_filters) FROM stdin;
1	dark	ru	DD.MM.YYYY	25	{}
2	dark	ru	DD.MM.YYYY	25	{}
3	dark	ru	DD.MM.YYYY	25	{}
4	dark	ru	DD.MM.YYYY	25	{}
5	dark	ru	DD.MM.YYYY	25	{}
6	dark	ru	DD.MM.YYYY	25	{}
7	dark	ru	DD.MM.YYYY	25	{}
8	dark	ru	DD.MM.YYYY	25	{}
9	dark	ru	DD.MM.YYYY	25	{}
10	dark	ru	DD.MM.YYYY	25	{}
11	dark	ru	DD.MM.YYYY	25	{}
12	dark	ru	DD.MM.YYYY	25	{}
13	dark	ru	DD.MM.YYYY	25	{}
14	dark	ru	DD.MM.YYYY	25	{}
15	dark	ru	DD.MM.YYYY	25	{}
16	dark	ru	DD.MM.YYYY	25	{}
17	dark	ru	DD.MM.YYYY	25	{}
18	dark	ru	DD.MM.YYYY	25	{}
19	dark	ru	DD.MM.YYYY	25	{}
20	dark	ru	DD.MM.YYYY	25	{}
21	dark	ru	DD.MM.YYYY	25	{}
22	dark	ru	DD.MM.YYYY	25	{}
23	dark	ru	DD.MM.YYYY	25	{}
24	dark	ru	DD.MM.YYYY	25	{}
25	dark	ru	DD.MM.YYYY	25	{}
26	dark	ru	DD.MM.YYYY	25	{}
27	dark	ru	DD.MM.YYYY	25	{}
28	dark	ru	DD.MM.YYYY	25	{}
29	dark	ru	DD.MM.YYYY	25	{}
30	dark	ru	DD.MM.YYYY	25	{}
31	dark	ru	DD.MM.YYYY	25	{}
32	dark	ru	DD.MM.YYYY	25	{}
33	dark	ru	DD.MM.YYYY	25	{}
34	dark	ru	DD.MM.YYYY	25	{}
35	dark	ru	DD.MM.YYYY	25	{}
36	dark	ru	DD.MM.YYYY	25	{}
37	dark	ru	DD.MM.YYYY	25	{}
38	dark	ru	DD.MM.YYYY	25	{}
39	dark	ru	DD.MM.YYYY	25	{}
40	dark	ru	DD.MM.YYYY	25	{}
41	dark	ru	DD.MM.YYYY	25	{}
42	dark	ru	DD.MM.YYYY	25	{}
43	dark	ru	DD.MM.YYYY	25	{}
44	dark	ru	DD.MM.YYYY	25	{}
45	dark	ru	DD.MM.YYYY	25	{}
46	dark	ru	DD.MM.YYYY	25	{}
47	dark	ru	DD.MM.YYYY	25	{}
48	dark	ru	DD.MM.YYYY	25	{}
49	dark	ru	DD.MM.YYYY	25	{}
50	dark	ru	DD.MM.YYYY	25	{}
51	dark	ru	DD.MM.YYYY	25	{}
52	dark	ru	DD.MM.YYYY	25	{}
53	dark	ru	DD.MM.YYYY	25	{}
54	dark	ru	DD.MM.YYYY	25	{}
55	dark	ru	DD.MM.YYYY	25	{}
56	dark	ru	DD.MM.YYYY	25	{}
57	dark	ru	DD.MM.YYYY	25	{}
58	dark	ru	DD.MM.YYYY	25	{}
59	dark	ru	DD.MM.YYYY	25	{}
60	dark	ru	DD.MM.YYYY	25	{}
61	dark	ru	DD.MM.YYYY	25	{}
62	dark	ru	DD.MM.YYYY	25	{}
63	dark	ru	DD.MM.YYYY	25	{}
64	dark	ru	DD.MM.YYYY	25	{}
65	dark	ru	DD.MM.YYYY	25	{}
66	dark	ru	DD.MM.YYYY	25	{}
67	dark	ru	DD.MM.YYYY	25	{}
68	dark	ru	DD.MM.YYYY	25	{}
69	dark	ru	DD.MM.YYYY	25	{}
70	dark	ru	DD.MM.YYYY	25	{}
71	dark	ru	DD.MM.YYYY	25	{}
72	dark	ru	DD.MM.YYYY	25	{}
73	dark	ru	DD.MM.YYYY	25	{}
74	dark	ru	DD.MM.YYYY	25	{}
75	dark	ru	DD.MM.YYYY	25	{}
76	dark	ru	DD.MM.YYYY	25	{}
77	dark	ru	DD.MM.YYYY	25	{}
78	dark	ru	DD.MM.YYYY	25	{}
79	dark	ru	DD.MM.YYYY	25	{}
80	dark	ru	DD.MM.YYYY	25	{}
81	dark	ru	DD.MM.YYYY	25	{}
82	dark	ru	DD.MM.YYYY	25	{}
83	dark	ru	DD.MM.YYYY	25	{}
84	dark	ru	DD.MM.YYYY	25	{}
85	dark	ru	DD.MM.YYYY	25	{}
86	dark	ru	DD.MM.YYYY	25	{}
87	dark	ru	DD.MM.YYYY	25	{}
88	dark	ru	DD.MM.YYYY	25	{}
89	dark	ru	DD.MM.YYYY	25	{}
90	dark	ru	DD.MM.YYYY	25	{}
91	dark	ru	DD.MM.YYYY	25	{}
92	dark	ru	DD.MM.YYYY	25	{}
93	dark	ru	DD.MM.YYYY	25	{}
94	dark	ru	DD.MM.YYYY	25	{}
95	dark	ru	DD.MM.YYYY	25	{}
96	dark	ru	DD.MM.YYYY	25	{}
97	dark	ru	DD.MM.YYYY	25	{}
98	dark	ru	DD.MM.YYYY	25	{}
99	dark	ru	DD.MM.YYYY	25	{}
100	dark	ru	DD.MM.YYYY	25	{}
101	dark	ru	DD.MM.YYYY	25	{}
102	dark	ru	DD.MM.YYYY	25	{}
103	dark	ru	DD.MM.YYYY	25	{}
104	dark	ru	DD.MM.YYYY	25	{}
105	dark	ru	DD.MM.YYYY	25	{}
106	dark	ru	DD.MM.YYYY	25	{}
107	dark	ru	DD.MM.YYYY	25	{}
108	dark	ru	DD.MM.YYYY	25	{}
109	dark	ru	DD.MM.YYYY	25	{}
110	dark	ru	DD.MM.YYYY	25	{}
111	dark	ru	DD.MM.YYYY	25	{}
112	dark	ru	DD.MM.YYYY	25	{}
113	dark	ru	DD.MM.YYYY	25	{}
114	dark	ru	DD.MM.YYYY	25	{}
115	dark	ru	DD.MM.YYYY	25	{}
116	dark	ru	DD.MM.YYYY	25	{}
117	dark	ru	DD.MM.YYYY	25	{}
118	dark	ru	DD.MM.YYYY	25	{}
119	dark	ru	DD.MM.YYYY	25	{}
120	dark	ru	DD.MM.YYYY	25	{}
121	dark	ru	DD.MM.YYYY	25	{}
122	dark	ru	DD.MM.YYYY	25	{}
123	dark	ru	DD.MM.YYYY	25	{}
124	dark	ru	DD.MM.YYYY	25	{}
125	dark	ru	DD.MM.YYYY	25	{}
126	dark	ru	DD.MM.YYYY	25	{}
127	dark	ru	DD.MM.YYYY	25	{}
128	dark	ru	DD.MM.YYYY	25	{}
129	dark	ru	DD.MM.YYYY	25	{}
130	dark	ru	DD.MM.YYYY	25	{}
131	dark	ru	DD.MM.YYYY	25	{}
132	dark	ru	DD.MM.YYYY	25	{}
133	dark	ru	DD.MM.YYYY	25	{}
134	dark	ru	DD.MM.YYYY	25	{}
135	dark	ru	DD.MM.YYYY	25	{}
136	dark	ru	DD.MM.YYYY	25	{}
137	dark	ru	DD.MM.YYYY	25	{}
138	dark	ru	DD.MM.YYYY	25	{}
139	dark	ru	DD.MM.YYYY	25	{}
140	dark	ru	DD.MM.YYYY	25	{}
141	dark	ru	DD.MM.YYYY	25	{}
142	dark	ru	DD.MM.YYYY	25	{}
143	dark	ru	DD.MM.YYYY	25	{}
144	dark	ru	DD.MM.YYYY	25	{}
145	dark	ru	DD.MM.YYYY	25	{}
146	dark	ru	DD.MM.YYYY	25	{}
147	dark	ru	DD.MM.YYYY	25	{}
148	dark	ru	DD.MM.YYYY	25	{}
149	dark	ru	DD.MM.YYYY	25	{}
150	dark	ru	DD.MM.YYYY	25	{}
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, login, email, password_hash, full_name, phone, is_active, last_login_at, failed_attempts, locked_until, created_at, updated_at, created_by, updated_by, archived_at, archived_by, archive_reason) FROM stdin;
8	guest	guest@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Дмитрий	+79001234567	t	2026-11-30 14:04:07.556	0	\N	2026-11-30 12:56:06.127	2026-11-30 14:04:07.557	\N	\N	\N	\N	\N
4	chief2	chief2@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Роман	\N	t	\N	0	\N	2026-11-30 12:56:06.03	2026-11-30 14:03:43.434	\N	\N	\N	\N	\N
15	judge7	judge7@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Сергей	\N	t	\N	0	\N	2026-11-30 12:56:06.419	2026-11-30 14:03:43.588	\N	\N	\N	\N	\N
5	organizer	organizer@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Иван	\N	t	2026-11-30 14:04:07.394	0	\N	2026-11-30 12:56:06.048	2026-11-30 14:04:07.396	\N	\N	\N	\N	\N
16	judge8	judge8@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Роман	\N	t	\N	0	\N	2026-11-30 12:56:06.449	2026-11-30 14:03:43.601	\N	\N	\N	\N	\N
9	judge	judge@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Кирилл	\N	t	2026-11-30 14:04:07.515	0	\N	2026-11-30 12:56:06.178	2026-11-30 14:04:07.517	\N	\N	\N	\N	\N
6	organizer2	organizer2@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Михаил	\N	t	\N	0	\N	2026-11-30 12:56:06.068	2026-11-30 14:03:43.463	\N	\N	\N	\N	\N
14	judge6	judge6@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Егор	\N	t	\N	0	\N	2026-11-30 12:56:06.38	2026-11-30 14:03:43.574	\N	\N	\N	\N	\N
13	judge5	judge5@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Алексей	\N	t	\N	0	\N	2026-11-30 12:56:06.338	2026-11-30 14:03:43.561	\N	\N	\N	\N	\N
18	driver2	driver2@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:06.52	2026-11-30 14:03:43.63	\N	\N	\N	\N	\N
19	driver3	driver3@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Никита	\N	t	\N	0	\N	2026-11-30 12:56:06.543	2026-11-30 14:03:43.643	\N	\N	\N	\N	\N
20	driver4	driver4@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:06.559	2026-11-30 14:03:43.656	\N	\N	\N	\N	\N
21	driver5	driver5@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:06.572	2026-11-30 14:03:43.668	\N	\N	\N	\N	\N
22	driver6	driver6@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Максим	\N	t	\N	0	\N	2026-11-30 12:56:06.59	2026-11-30 14:03:43.682	\N	\N	\N	\N	\N
23	driver7	driver7@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Павел	\N	t	\N	0	\N	2026-11-30 12:56:06.612	2026-11-30 14:03:43.695	\N	\N	\N	\N	\N
24	driver8	driver8@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Артём	\N	t	\N	0	\N	2026-11-30 12:56:06.627	2026-11-30 14:03:43.708	\N	\N	\N	\N	\N
25	driver9	driver9@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Алексей	\N	t	\N	0	\N	2026-11-30 12:56:06.646	2026-11-30 14:03:43.722	\N	\N	\N	\N	\N
26	driver10	driver10@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Егор	\N	t	\N	0	\N	2026-11-30 12:56:06.668	2026-11-30 14:03:43.733	\N	\N	\N	\N	\N
27	driver11	driver11@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Сергей	\N	t	\N	0	\N	2026-11-30 12:56:06.711	2026-11-30 14:03:43.745	\N	\N	\N	\N	\N
28	driver12	driver12@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Роман	\N	t	\N	0	\N	2026-11-30 12:56:06.751	2026-11-30 14:03:43.757	\N	\N	\N	\N	\N
29	driver13	driver13@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Иван	\N	t	\N	0	\N	2026-11-30 12:56:06.796	2026-11-30 14:03:43.768	\N	\N	\N	\N	\N
30	driver14	driver14@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Михаил	\N	t	\N	0	\N	2026-11-30 12:56:06.859	2026-11-30 14:03:43.78	\N	\N	\N	\N	\N
31	driver15	driver15@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Никита	\N	t	\N	0	\N	2026-11-30 12:56:06.914	2026-11-30 14:03:43.792	\N	\N	\N	\N	\N
32	driver16	driver16@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:06.946	2026-11-30 14:03:43.804	\N	\N	\N	\N	\N
33	driver17	driver17@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:06.977	2026-11-30 14:03:43.817	\N	\N	\N	\N	\N
34	driver18	driver18@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Максим	\N	t	\N	0	\N	2026-11-30 12:56:06.998	2026-11-30 14:03:43.828	\N	\N	\N	\N	\N
35	driver19	driver19@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Павел	\N	t	\N	0	\N	2026-11-30 12:56:07.021	2026-11-30 14:03:43.841	\N	\N	\N	\N	\N
3	chief	chief@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Сергей	\N	t	2026-11-30 14:04:07.55	0	\N	2026-11-30 12:56:06.006	2026-11-30 14:04:07.552	\N	\N	\N	\N	\N
12	judge4	judge4@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Артём	\N	t	\N	0	\N	2026-11-30 12:56:06.285	2026-11-30 14:03:43.548	\N	\N	\N	\N	\N
7	organizer3	organizer3@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Никита	\N	t	\N	0	\N	2026-11-30 12:56:06.088	2026-11-30 14:03:43.476	\N	\N	\N	\N	\N
11	judge3	judge3@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Павел	\N	t	\N	0	\N	2026-11-30 12:56:06.246	2026-11-30 14:03:43.535	\N	\N	\N	\N	\N
42	driver26	driver26@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:07.135	2026-11-30 14:03:43.933	\N	\N	\N	\N	\N
43	driver27	driver27@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Никита	\N	t	\N	0	\N	2026-11-30 12:56:07.148	2026-11-30 14:03:43.949	\N	\N	\N	\N	\N
44	driver28	driver28@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:07.165	2026-11-30 14:03:43.961	\N	\N	\N	\N	\N
45	driver29	driver29@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:07.176	2026-11-30 14:03:43.974	\N	\N	\N	\N	\N
46	driver30	driver30@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Максим	\N	t	\N	0	\N	2026-11-30 12:56:07.187	2026-11-30 14:03:43.989	\N	\N	\N	\N	\N
47	driver31	driver31@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Павел	\N	t	\N	0	\N	2026-11-30 12:56:07.2	2026-11-30 14:03:44.004	\N	\N	\N	\N	\N
48	driver32	driver32@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Артём	\N	t	\N	0	\N	2026-11-30 12:56:07.213	2026-11-30 14:03:44.017	\N	\N	\N	\N	\N
49	driver33	driver33@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Алексей	\N	t	\N	0	\N	2026-11-30 12:56:07.228	2026-11-30 14:03:44.031	\N	\N	\N	\N	\N
50	driver34	driver34@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Егор	\N	t	\N	0	\N	2026-11-30 12:56:07.238	2026-11-30 14:03:44.054	\N	\N	\N	\N	\N
51	driver35	driver35@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Сергей	\N	t	\N	0	\N	2026-11-30 12:56:07.248	2026-11-30 14:03:44.083	\N	\N	\N	\N	\N
52	driver36	driver36@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Роман	\N	t	\N	0	\N	2026-11-30 12:56:07.261	2026-11-30 14:03:44.105	\N	\N	\N	\N	\N
53	driver37	driver37@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Иван	\N	t	\N	0	\N	2026-11-30 12:56:07.271	2026-11-30 14:03:44.124	\N	\N	\N	\N	\N
54	driver38	driver38@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:07.282	2026-11-30 14:03:44.14	\N	\N	\N	\N	\N
55	driver39	driver39@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Никита	\N	t	\N	0	\N	2026-11-30 12:56:07.293	2026-11-30 14:03:44.154	\N	\N	\N	\N	\N
56	driver40	driver40@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:07.306	2026-11-30 14:03:44.167	\N	\N	\N	\N	\N
57	driver41	driver41@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:07.317	2026-11-30 14:03:44.182	\N	\N	\N	\N	\N
58	driver42	driver42@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Максим	\N	t	\N	0	\N	2026-11-30 12:56:07.328	2026-11-30 14:03:44.2	\N	\N	\N	\N	\N
59	driver43	driver43@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Павел	\N	t	\N	0	\N	2026-11-30 12:56:07.339	2026-11-30 14:03:44.216	\N	\N	\N	\N	\N
60	driver44	driver44@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Артём	\N	t	\N	0	\N	2026-11-30 12:56:07.349	2026-11-30 14:03:44.23	\N	\N	\N	\N	\N
61	driver45	driver45@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Алексей	\N	t	\N	0	\N	2026-11-30 12:56:07.363	2026-11-30 14:03:44.242	\N	\N	\N	\N	\N
62	driver46	driver46@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Егор	\N	t	\N	0	\N	2026-11-30 12:56:07.383	2026-11-30 14:03:44.252	\N	\N	\N	\N	\N
63	driver47	driver47@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Сергей	\N	t	\N	0	\N	2026-11-30 12:56:07.4	2026-11-30 14:03:44.263	\N	\N	\N	\N	\N
64	driver48	driver48@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Роман	\N	t	\N	0	\N	2026-11-30 12:56:07.416	2026-11-30 14:03:44.273	\N	\N	\N	\N	\N
65	driver49	driver49@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Иван	\N	t	\N	0	\N	2026-11-30 12:56:07.431	2026-11-30 14:03:44.284	\N	\N	\N	\N	\N
66	driver50	driver50@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:07.451	2026-11-30 14:03:44.295	\N	\N	\N	\N	\N
67	driver51	driver51@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Никита	\N	t	\N	0	\N	2026-11-30 12:56:07.477	2026-11-30 14:03:44.305	\N	\N	\N	\N	\N
68	driver52	driver52@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:07.492	2026-11-30 14:03:44.315	\N	\N	\N	\N	\N
69	driver53	driver53@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:07.511	2026-11-30 14:03:44.325	\N	\N	\N	\N	\N
37	driver21	driver21@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Алексей	\N	t	\N	0	\N	2026-11-30 12:56:07.065	2026-11-30 14:03:43.863	\N	\N	\N	\N	\N
38	driver22	driver22@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Егор	\N	t	\N	0	\N	2026-11-30 12:56:07.079	2026-11-30 14:03:43.874	\N	\N	\N	\N	\N
39	driver23	driver23@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Сергей	\N	t	\N	0	\N	2026-11-30 12:56:07.093	2026-11-30 14:03:43.885	\N	\N	\N	\N	\N
40	driver24	driver24@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Роман	\N	t	\N	0	\N	2026-11-30 12:56:07.107	2026-11-30 14:03:43.902	\N	\N	\N	\N	\N
41	driver25	driver25@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Иван	\N	t	\N	0	\N	2026-11-30 12:56:07.119	2026-11-30 14:03:43.918	\N	\N	\N	\N	\N
77	driver61	driver61@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Иван	\N	t	\N	0	\N	2026-11-30 12:56:07.653	2026-11-30 14:03:44.425	\N	\N	\N	\N	\N
78	driver62	driver62@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Михаил	\N	t	\N	0	\N	2026-11-30 12:56:07.667	2026-11-30 14:03:44.437	\N	\N	\N	\N	\N
79	driver63	driver63@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Никита	\N	t	\N	0	\N	2026-11-30 12:56:07.679	2026-11-30 14:03:44.449	\N	\N	\N	\N	\N
80	driver64	driver64@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:07.692	2026-11-30 14:03:44.461	\N	\N	\N	\N	\N
81	driver65	driver65@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:07.711	2026-11-30 14:03:44.472	\N	\N	\N	\N	\N
82	driver66	driver66@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Максим	\N	t	\N	0	\N	2026-11-30 12:56:07.729	2026-11-30 14:03:44.484	\N	\N	\N	\N	\N
83	driver67	driver67@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Павел	\N	t	\N	0	\N	2026-11-30 12:56:07.742	2026-11-30 14:03:44.498	\N	\N	\N	\N	\N
84	driver68	driver68@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Артём	\N	t	\N	0	\N	2026-11-30 12:56:07.755	2026-11-30 14:03:44.517	\N	\N	\N	\N	\N
85	driver69	driver69@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Алексей	\N	t	\N	0	\N	2026-11-30 12:56:07.772	2026-11-30 14:03:44.533	\N	\N	\N	\N	\N
86	driver70	driver70@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Егор	\N	t	\N	0	\N	2026-11-30 12:56:07.791	2026-11-30 14:03:44.546	\N	\N	\N	\N	\N
87	driver71	driver71@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Сергей	\N	t	\N	0	\N	2026-11-30 12:56:07.805	2026-11-30 14:03:44.558	\N	\N	\N	\N	\N
88	driver72	driver72@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Роман	\N	t	\N	0	\N	2026-11-30 12:56:07.819	2026-11-30 14:03:44.57	\N	\N	\N	\N	\N
89	driver73	driver73@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Иван	\N	t	\N	0	\N	2026-11-30 12:56:07.841	2026-11-30 14:03:44.581	\N	\N	\N	\N	\N
90	driver74	driver74@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Михаил	\N	t	\N	0	\N	2026-11-30 12:56:07.858	2026-11-30 14:03:44.593	\N	\N	\N	\N	\N
91	driver75	driver75@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Никита	\N	t	\N	0	\N	2026-11-30 12:56:07.874	2026-11-30 14:03:44.606	\N	\N	\N	\N	\N
92	driver76	driver76@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:07.887	2026-11-30 14:03:44.619	\N	\N	\N	\N	\N
93	driver77	driver77@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:07.903	2026-11-30 14:03:44.63	\N	\N	\N	\N	\N
94	driver78	driver78@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Максим	\N	t	\N	0	\N	2026-11-30 12:56:07.918	2026-11-30 14:03:44.641	\N	\N	\N	\N	\N
95	driver79	driver79@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Павел	\N	t	\N	0	\N	2026-11-30 12:56:07.935	2026-11-30 14:03:44.652	\N	\N	\N	\N	\N
96	driver80	driver80@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Артём	\N	t	\N	0	\N	2026-11-30 12:56:07.951	2026-11-30 14:03:44.664	\N	\N	\N	\N	\N
97	driver81	driver81@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Алексей	\N	t	\N	0	\N	2026-11-30 12:56:07.966	2026-11-30 14:03:44.678	\N	\N	\N	\N	\N
98	driver82	driver82@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Егор	\N	t	\N	0	\N	2026-11-30 12:56:07.983	2026-11-30 14:03:44.689	\N	\N	\N	\N	\N
99	driver83	driver83@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Сергей	\N	t	\N	0	\N	2026-11-30 12:56:08	2026-11-30 14:03:44.7	\N	\N	\N	\N	\N
100	driver84	driver84@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Роман	\N	t	\N	0	\N	2026-11-30 12:56:08.014	2026-11-30 14:03:44.713	\N	\N	\N	\N	\N
101	driver85	driver85@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Иван	\N	t	\N	0	\N	2026-11-30 12:56:08.029	2026-11-30 14:03:44.724	\N	\N	\N	\N	\N
102	driver86	driver86@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:08.047	2026-11-30 14:03:44.735	\N	\N	\N	\N	\N
103	driver87	driver87@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Никита	\N	t	\N	0	\N	2026-11-30 12:56:08.062	2026-11-30 14:03:44.747	\N	\N	\N	\N	\N
104	driver88	driver88@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:08.075	2026-11-30 14:03:44.759	\N	\N	\N	\N	\N
72	driver56	driver56@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Артём	\N	t	\N	0	\N	2026-11-30 12:56:07.565	2026-11-30 14:03:44.362	\N	\N	\N	\N	\N
73	driver57	driver57@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Алексей	\N	t	\N	0	\N	2026-11-30 12:56:07.59	2026-11-30 14:03:44.378	\N	\N	\N	\N	\N
74	driver58	driver58@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Егор	\N	t	\N	0	\N	2026-11-30 12:56:07.604	2026-11-30 14:03:44.391	\N	\N	\N	\N	\N
75	driver59	driver59@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Сергей	\N	t	\N	0	\N	2026-11-30 12:56:07.618	2026-11-30 14:03:44.402	\N	\N	\N	\N	\N
76	driver60	driver60@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Роман	\N	t	\N	0	\N	2026-11-30 12:56:07.637	2026-11-30 14:03:44.413	\N	\N	\N	\N	\N
112	driver96	driver96@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Роман	\N	t	\N	0	\N	2026-11-30 12:56:08.198	2026-11-30 14:03:44.855	\N	\N	\N	\N	\N
113	driver97	driver97@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Иван	\N	t	\N	0	\N	2026-11-30 12:56:08.211	2026-11-30 14:03:44.877	\N	\N	\N	\N	\N
114	driver98	driver98@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Михаил	\N	t	\N	0	\N	2026-11-30 12:56:08.224	2026-11-30 14:03:44.893	\N	\N	\N	\N	\N
115	driver99	driver99@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Никита	\N	t	\N	0	\N	2026-11-30 12:56:08.238	2026-11-30 14:03:44.907	\N	\N	\N	\N	\N
116	driver100	driver100@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:08.25	2026-11-30 14:03:44.92	\N	\N	\N	\N	\N
117	driver101	driver101@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:08.264	2026-11-30 14:03:44.933	\N	\N	\N	\N	\N
118	driver102	driver102@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Максим	\N	t	\N	0	\N	2026-11-30 12:56:08.278	2026-11-30 14:03:44.946	\N	\N	\N	\N	\N
119	driver103	driver103@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Павел	\N	t	\N	0	\N	2026-11-30 12:56:08.292	2026-11-30 14:03:44.958	\N	\N	\N	\N	\N
120	driver104	driver104@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Артём	\N	t	\N	0	\N	2026-11-30 12:56:08.309	2026-11-30 14:03:44.968	\N	\N	\N	\N	\N
121	driver105	driver105@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Алексей	\N	t	\N	0	\N	2026-11-30 12:56:08.323	2026-11-30 14:03:44.979	\N	\N	\N	\N	\N
122	driver106	driver106@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Егор	\N	t	\N	0	\N	2026-11-30 12:56:08.337	2026-11-30 14:03:44.99	\N	\N	\N	\N	\N
123	driver107	driver107@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Сергей	\N	t	\N	0	\N	2026-11-30 12:56:08.35	2026-11-30 14:03:45	\N	\N	\N	\N	\N
125	driver109	driver109@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Иван	\N	t	\N	0	\N	2026-11-30 12:56:08.383	2026-11-30 14:03:45.027	\N	\N	\N	\N	\N
126	driver110	driver110@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:08.398	2026-11-30 14:03:45.039	\N	\N	\N	\N	\N
127	driver111	driver111@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Никита	\N	t	\N	0	\N	2026-11-30 12:56:08.416	2026-11-30 14:03:45.051	\N	\N	\N	\N	\N
128	driver112	driver112@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:08.432	2026-11-30 14:03:45.07	\N	\N	\N	\N	\N
129	driver113	driver113@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:08.453	2026-11-30 14:03:45.083	\N	\N	\N	\N	\N
130	driver114	driver114@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Максим	\N	t	\N	0	\N	2026-11-30 12:56:08.47	2026-11-30 14:03:45.094	\N	\N	\N	\N	\N
131	driver115	driver115@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Павел	\N	t	\N	0	\N	2026-11-30 12:56:08.486	2026-11-30 14:03:45.106	\N	\N	\N	\N	\N
132	driver116	driver116@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Артём	\N	t	\N	0	\N	2026-11-30 12:56:08.504	2026-11-30 14:03:45.118	\N	\N	\N	\N	\N
133	driver117	driver117@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Алексей	\N	t	\N	0	\N	2026-11-30 12:56:08.525	2026-11-30 14:03:45.129	\N	\N	\N	\N	\N
134	driver118	driver118@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Семёнов Егор	\N	t	\N	0	\N	2026-11-30 12:56:08.543	2026-11-30 14:03:45.139	\N	\N	\N	\N	\N
135	driver119	driver119@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Егоров Сергей	\N	t	\N	0	\N	2026-11-30 12:56:08.56	2026-11-30 14:03:45.151	\N	\N	\N	\N	\N
136	driver120	driver120@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Роман	\N	t	\N	0	\N	2026-11-30 12:56:08.578	2026-11-30 14:03:45.162	\N	\N	\N	\N	\N
137	driver121	driver121@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Иван	\N	t	\N	0	\N	2026-11-30 12:56:08.596	2026-11-30 14:03:45.172	\N	\N	\N	\N	\N
138	driver122	driver122@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Михаил	\N	t	\N	0	\N	2026-11-30 12:56:08.627	2026-11-30 14:03:45.181	\N	\N	\N	\N	\N
139	driver123	driver123@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Никита	\N	t	\N	0	\N	2026-11-30 12:56:08.657	2026-11-30 14:03:45.191	\N	\N	\N	\N	\N
140	driver124	driver124@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Дмитрий	\N	t	\N	0	\N	2026-11-30 12:56:08.672	2026-11-30 14:03:45.2	\N	\N	\N	\N	\N
107	driver91	driver91@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Павел	\N	t	\N	0	\N	2026-11-30 12:56:08.124	2026-11-30 14:03:44.793	\N	\N	\N	\N	\N
108	driver92	driver92@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Артём	\N	t	\N	0	\N	2026-11-30 12:56:08.138	2026-11-30 14:03:44.804	\N	\N	\N	\N	\N
109	driver93	driver93@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Алексей	\N	t	\N	0	\N	2026-11-30 12:56:08.151	2026-11-30 14:03:44.815	\N	\N	\N	\N	\N
110	driver94	driver94@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Егор	\N	t	\N	0	\N	2026-11-30 12:56:08.165	2026-11-30 14:03:44.829	\N	\N	\N	\N	\N
111	driver95	driver95@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Сергей	\N	t	\N	0	\N	2026-11-30 12:56:08.184	2026-11-30 14:03:44.842	\N	\N	\N	\N	\N
145	driver129	driver129@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Новиков Алексей	\N	t	\N	0	\N	2026-11-30 12:56:08.77	2026-11-30 14:03:45.251	\N	\N	\N	\N	\N
146	driver130	driver130@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Егор	\N	t	\N	0	\N	2026-11-30 12:56:08.791	2026-11-30 14:03:45.261	\N	\N	\N	\N	\N
147	driver131	driver131@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Морозов Сергей	\N	t	\N	0	\N	2026-11-30 12:56:08.811	2026-11-30 14:03:45.271	\N	\N	\N	\N	\N
36	driver20	driver20@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Артём	\N	t	\N	0	\N	2026-11-30 12:56:07.047	2026-11-30 14:03:43.852	\N	\N	\N	\N	\N
70	driver54	driver54@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Максим	\N	t	\N	0	\N	2026-11-30 12:56:07.531	2026-11-30 14:03:44.336	\N	\N	\N	\N	\N
71	driver55	driver55@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Павел	\N	t	\N	0	\N	2026-11-30 12:56:07.545	2026-11-30 14:03:44.346	\N	\N	\N	\N	\N
105	driver89	driver89@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Кузнецов Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:08.088	2026-11-30 14:03:44.771	\N	\N	\N	\N	\N
106	driver90	driver90@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Попов Максим	\N	t	\N	0	\N	2026-11-30 12:56:08.105	2026-11-30 14:03:44.783	\N	\N	\N	\N	\N
148	driver132	driver132@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Волков Роман	\N	t	\N	0	\N	2026-11-30 12:56:08.833	2026-11-30 14:03:45.281	\N	\N	\N	\N	\N
149	driver133	driver133@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Алексеев Иван	\N	t	\N	0	\N	2026-11-30 12:56:08.854	2026-11-30 14:03:45.291	\N	\N	\N	\N	\N
150	driver134	driver134@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Лебедев Михаил	\N	t	\N	0	\N	2026-11-30 12:56:08.872	2026-11-30 14:03:45.301	\N	\N	\N	\N	\N
17	driver1	driver1@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Павлов Иван	\N	t	2026-11-30 14:04:07.365	0	\N	2026-11-30 12:56:06.491	2026-11-30 14:04:07.369	\N	\N	\N	\N	\N
2	dba2	dba2@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Смирнов Егор	\N	t	2026-11-30 14:04:07.396	0	\N	2026-11-30 12:56:05.978	2026-11-30 14:04:07.398	\N	\N	\N	\N	\N
124	driver108	driver108@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Роман	\N	t	\N	0	\N	2026-11-30 12:56:08.366	2026-11-30 14:03:45.014	\N	\N	\N	\N	\N
141	driver125	driver125@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Васильев Кирилл	\N	t	\N	0	\N	2026-11-30 12:56:08.689	2026-11-30 14:03:45.21	\N	\N	\N	\N	\N
1	dba	dba@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Иванов Алексей	\N	t	2026-11-30 14:04:07.394	0	\N	2026-11-30 12:56:05.931	2026-11-30 14:04:07.396	\N	\N	\N	\N	\N
142	driver126	driver126@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Петров Максим	\N	t	\N	0	\N	2026-11-30 12:56:08.71	2026-11-30 14:03:45.22	\N	\N	\N	\N	\N
143	driver127	driver127@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Соколов Павел	\N	t	\N	0	\N	2026-11-30 12:56:08.732	2026-11-30 14:03:45.23	\N	\N	\N	\N	\N
10	judge2	judge2@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Фёдоров Максим	\N	t	2026-11-30 14:04:07.546	0	\N	2026-11-30 12:56:06.219	2026-11-30 14:04:07.548	\N	\N	\N	\N	\N
144	driver128	driver128@driftcontrol.local	$argon2id$v=19$m=65536,t=3,p=4$PRXI3yb1iOehJHZKMEJVzA$8s8rLr/pfAffWY1LpI8kIYTvuj59un/LhqpGxKDWmaA	Михайлов Артём	\N	t	\N	0	\N	2026-11-30 12:56:08.748	2026-11-30 14:03:45.24	\N	\N	\N	\N	\N
\.


--
-- Name: application_statuses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.application_statuses_id_seq', 6, true);


--
-- Name: applications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.applications_id_seq', 743, true);


--
-- Name: audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_log_id_seq', 482, true);


--
-- Name: car_classes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.car_classes_id_seq', 29, true);


--
-- Name: cars_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cars_id_seq', 134, true);


--
-- Name: championship_standings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.championship_standings_id_seq', 5425, true);


--
-- Name: championships_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.championships_id_seq', 2, true);


--
-- Name: coaches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.coaches_id_seq', 5, true);


--
-- Name: dba_backups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dba_backups_id_seq', 10, true);


--
-- Name: dba_maintenance_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dba_maintenance_jobs_id_seq', 8, true);


--
-- Name: dba_metrics_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dba_metrics_history_id_seq', 1, false);


--
-- Name: drivers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.drivers_id_seq', 932, true);


--
-- Name: emergency_access_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.emergency_access_requests_id_seq', 7, true);


--
-- Name: import_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.import_jobs_id_seq', 2, true);


--
-- Name: import_rows_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.import_rows_id_seq', 36, true);


--
-- Name: judge_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.judge_assignments_id_seq', 17, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permissions_id_seq', 45, true);


--
-- Name: qualification_scores_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.qualification_scores_id_seq', 714, true);


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.refresh_tokens_id_seq', 131, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 6, true);


--
-- Name: seasons_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seasons_id_seq', 2, true);


--
-- Name: stage_results_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stage_results_id_seq', 506, true);


--
-- Name: stages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stages_id_seq', 70, true);


--
-- Name: teams_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.teams_id_seq', 5, true);


--
-- Name: ticket_reservations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ticket_reservations_id_seq', 515, true);


--
-- Name: tracks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tracks_id_seq', 9, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 150, true);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: application_statuses application_statuses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_statuses
    ADD CONSTRAINT application_statuses_pkey PRIMARY KEY (id);


--
-- Name: applications applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_pkey PRIMARY KEY (id);


--
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- Name: car_classes car_classes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car_classes
    ADD CONSTRAINT car_classes_pkey PRIMARY KEY (id);


--
-- Name: cars cars_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cars
    ADD CONSTRAINT cars_pkey PRIMARY KEY (id);


--
-- Name: championship_standings championship_standings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championship_standings
    ADD CONSTRAINT championship_standings_pkey PRIMARY KEY (id);


--
-- Name: championships championships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championships
    ADD CONSTRAINT championships_pkey PRIMARY KEY (id);


--
-- Name: coaches coaches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coaches
    ADD CONSTRAINT coaches_pkey PRIMARY KEY (id);


--
-- Name: dba_backups dba_backups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dba_backups
    ADD CONSTRAINT dba_backups_pkey PRIMARY KEY (id);


--
-- Name: dba_maintenance_jobs dba_maintenance_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dba_maintenance_jobs
    ADD CONSTRAINT dba_maintenance_jobs_pkey PRIMARY KEY (id);


--
-- Name: dba_metrics_history dba_metrics_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dba_metrics_history
    ADD CONSTRAINT dba_metrics_history_pkey PRIMARY KEY (id);


--
-- Name: drivers drivers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_pkey PRIMARY KEY (id);


--
-- Name: emergency_access_requests emergency_access_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.emergency_access_requests
    ADD CONSTRAINT emergency_access_requests_pkey PRIMARY KEY (id);


--
-- Name: import_jobs import_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_jobs
    ADD CONSTRAINT import_jobs_pkey PRIMARY KEY (id);


--
-- Name: import_rows import_rows_job_row_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_rows
    ADD CONSTRAINT import_rows_job_row_uq UNIQUE (import_job_id, row_number);


--
-- Name: import_rows import_rows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_rows
    ADD CONSTRAINT import_rows_pkey PRIMARY KEY (id);


--
-- Name: judge_assignments judge_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judge_assignments
    ADD CONSTRAINT judge_assignments_pkey PRIMARY KEY (id);


--
-- Name: judge_assignments judge_assignments_stage_judge_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judge_assignments
    ADD CONSTRAINT judge_assignments_stage_judge_uq UNIQUE (stage_id, judge_user_id);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: qualification_scores qualification_scores_judge_uq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qualification_scores
    ADD CONSTRAINT qualification_scores_judge_uq UNIQUE (stage_id, application_id, judge_user_id);


--
-- Name: qualification_scores qualification_scores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qualification_scores
    ADD CONSTRAINT qualification_scores_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: seasons seasons_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.seasons
    ADD CONSTRAINT seasons_pkey PRIMARY KEY (id);


--
-- Name: stage_results stage_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stage_results
    ADD CONSTRAINT stage_results_pkey PRIMARY KEY (id);


--
-- Name: stages stages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stages
    ADD CONSTRAINT stages_pkey PRIMARY KEY (id);


--
-- Name: team_members team_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_pkey PRIMARY KEY (team_id, driver_id);


--
-- Name: teams teams_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_pkey PRIMARY KEY (id);


--
-- Name: ticket_reservations ticket_reservations_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_reservations
    ADD CONSTRAINT ticket_reservations_code_key UNIQUE (code);


--
-- Name: ticket_reservations ticket_reservations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_reservations
    ADD CONSTRAINT ticket_reservations_pkey PRIMARY KEY (id);


--
-- Name: tracks tracks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tracks
    ADD CONSTRAINT tracks_pkey PRIMARY KEY (id);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role_id);


--
-- Name: user_settings user_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT user_settings_pkey PRIMARY KEY (user_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: application_statuses_code_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX application_statuses_code_key ON public.application_statuses USING btree (code);


--
-- Name: applications_active_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX applications_active_number ON public.applications USING btree (stage_id, car_number) WHERE (archived_at IS NULL);


--
-- Name: applications_stage_id_driver_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX applications_stage_id_driver_id_key ON public.applications USING btree (stage_id, driver_id);


--
-- Name: applications_stage_id_status_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX applications_stage_id_status_id_idx ON public.applications USING btree (stage_id, status_id);


--
-- Name: audit_log_object_type_object_id_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_log_object_type_object_id_created_at_idx ON public.audit_log USING btree (object_type, object_id, created_at DESC);


--
-- Name: car_classes_code_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX car_classes_code_key ON public.car_classes USING btree (code);


--
-- Name: cars_vin_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX cars_vin_key ON public.cars USING btree (vin);


--
-- Name: championship_standings_championship_id_driver_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX championship_standings_championship_id_driver_id_key ON public.championship_standings USING btree (championship_id, driver_id);


--
-- Name: coaches_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX coaches_email_key ON public.coaches USING btree (email);


--
-- Name: dba_metrics_history_metric_recorded_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX dba_metrics_history_metric_recorded_at_idx ON public.dba_metrics_history USING btree (metric, recorded_at);


--
-- Name: drivers_license_no_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX drivers_license_no_key ON public.drivers USING btree (license_no);


--
-- Name: drivers_user_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX drivers_user_id_key ON public.drivers USING btree (user_id);


--
-- Name: import_rows_job_error_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX import_rows_job_error_idx ON public.import_rows USING btree (import_job_id, error);


--
-- Name: permissions_code_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX permissions_code_key ON public.permissions USING btree (code);


--
-- Name: qualification_scores_stage_application_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX qualification_scores_stage_application_idx ON public.qualification_scores USING btree (stage_id, application_id);


--
-- Name: refresh_tokens_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX refresh_tokens_user_id_idx ON public.refresh_tokens USING btree (user_id);


--
-- Name: roles_code_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX roles_code_key ON public.roles USING btree (code);


--
-- Name: stage_results_stage_id_application_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX stage_results_stage_id_application_id_key ON public.stage_results USING btree (stage_id, application_id);


--
-- Name: stages_championship_id_stage_no_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX stages_championship_id_stage_no_key ON public.stages USING btree (championship_id, stage_no);


--
-- Name: teams_coach_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX teams_coach_id_key ON public.teams USING btree (coach_id);


--
-- Name: ticket_reservations_phone_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ticket_reservations_phone_idx ON public.ticket_reservations USING btree (phone);


--
-- Name: ticket_reservations_stage_id_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ticket_reservations_stage_id_status_idx ON public.ticket_reservations USING btree (stage_id, status);


--
-- Name: ticket_reservations_user_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ticket_reservations_user_id_idx ON public.ticket_reservations USING btree (user_id);


--
-- Name: users_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_key ON public.users USING btree (email);


--
-- Name: users_login_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_login_key ON public.users USING btree (login);


--
-- Name: applications application_before_insert; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER application_before_insert BEFORE INSERT OR UPDATE OF stage_id, driver_id, car_id, archived_at ON public.applications FOR EACH ROW EXECUTE FUNCTION public.trg_application_before_insert();


--
-- Name: audit_log audit_log_immutable; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER audit_log_immutable BEFORE DELETE OR UPDATE ON public.audit_log FOR EACH ROW EXECUTE FUNCTION public.trg_audit_log_immutable();


--
-- Name: qualification_scores qualification_score_integrity; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER qualification_score_integrity BEFORE INSERT OR UPDATE OF stage_id, application_id, judge_user_id, score ON public.qualification_scores FOR EACH ROW EXECUTE FUNCTION public.check_qualification_score();


--
-- Name: stage_results result_stage_consistency; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER result_stage_consistency BEFORE INSERT OR UPDATE ON public.stage_results FOR EACH ROW EXECUTE FUNCTION public.trg_result_stage_consistency();


--
-- Name: stage_results stage_results_validate; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER stage_results_validate BEFORE INSERT OR UPDATE ON public.stage_results FOR EACH ROW EXECUTE FUNCTION public.trg_stage_results_validate();


--
-- Name: applications applications_car_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_car_id_fkey FOREIGN KEY (car_id) REFERENCES public.cars(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: applications applications_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: applications applications_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.stages(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: applications applications_status_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_status_id_fkey FOREIGN KEY (status_id) REFERENCES public.application_statuses(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: audit_log audit_log_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: cars cars_car_class_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cars
    ADD CONSTRAINT cars_car_class_id_fkey FOREIGN KEY (car_class_id) REFERENCES public.car_classes(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: cars cars_owner_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cars
    ADD CONSTRAINT cars_owner_driver_id_fkey FOREIGN KEY (owner_driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: championship_standings championship_standings_championship_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championship_standings
    ADD CONSTRAINT championship_standings_championship_id_fkey FOREIGN KEY (championship_id) REFERENCES public.championships(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: championship_standings championship_standings_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championship_standings
    ADD CONSTRAINT championship_standings_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: championships championships_season_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.championships
    ADD CONSTRAINT championships_season_id_fkey FOREIGN KEY (season_id) REFERENCES public.seasons(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: drivers drivers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: import_jobs import_jobs_owner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_jobs
    ADD CONSTRAINT import_jobs_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: import_rows import_rows_import_job_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.import_rows
    ADD CONSTRAINT import_rows_import_job_id_fkey FOREIGN KEY (import_job_id) REFERENCES public.import_jobs(id) ON DELETE CASCADE;


--
-- Name: judge_assignments judge_assignments_judge_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judge_assignments
    ADD CONSTRAINT judge_assignments_judge_user_id_fkey FOREIGN KEY (judge_user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: judge_assignments judge_assignments_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.judge_assignments
    ADD CONSTRAINT judge_assignments_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.stages(id) ON DELETE RESTRICT;


--
-- Name: qualification_scores qualification_scores_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qualification_scores
    ADD CONSTRAINT qualification_scores_application_id_fkey FOREIGN KEY (application_id) REFERENCES public.applications(id) ON DELETE RESTRICT;


--
-- Name: qualification_scores qualification_scores_judge_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qualification_scores
    ADD CONSTRAINT qualification_scores_judge_user_id_fkey FOREIGN KEY (judge_user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: qualification_scores qualification_scores_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.qualification_scores
    ADD CONSTRAINT qualification_scores_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.stages(id) ON DELETE RESTRICT;


--
-- Name: refresh_tokens refresh_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: stage_results stage_results_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stage_results
    ADD CONSTRAINT stage_results_application_id_fkey FOREIGN KEY (application_id) REFERENCES public.applications(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: stage_results stage_results_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stage_results
    ADD CONSTRAINT stage_results_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.stages(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: stages stages_championship_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stages
    ADD CONSTRAINT stages_championship_id_fkey FOREIGN KEY (championship_id) REFERENCES public.championships(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: stages stages_track_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stages
    ADD CONSTRAINT stages_track_id_fkey FOREIGN KEY (track_id) REFERENCES public.tracks(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: team_members team_members_driver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: team_members team_members_team_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_team_id_fkey FOREIGN KEY (team_id) REFERENCES public.teams(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: teams teams_coach_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_coach_id_fkey FOREIGN KEY (coach_id) REFERENCES public.coaches(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: ticket_reservations ticket_reservations_issued_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_reservations
    ADD CONSTRAINT ticket_reservations_issued_by_fkey FOREIGN KEY (issued_by) REFERENCES public.users(id);


--
-- Name: ticket_reservations ticket_reservations_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_reservations
    ADD CONSTRAINT ticket_reservations_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.stages(id);


--
-- Name: ticket_reservations ticket_reservations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket_reservations
    ADD CONSTRAINT ticket_reservations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_roles user_roles_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: user_settings user_settings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT user_settings_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: applications; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.applications ENABLE ROW LEVEL SECURITY;

--
-- Name: applications applications_backend; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY applications_backend ON public.applications TO dc_app_login USING (true) WITH CHECK (true);


--
-- Name: applications applications_backup_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY applications_backup_read ON public.applications FOR SELECT TO dc_backup USING (true);


--
-- Name: applications applications_role_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY applications_role_scope ON public.applications FOR SELECT TO dc_app_rw USING (((current_setting('app.roles'::text, true) ~ '(^|,)(ORGANIZER|CHIEF_ORGANIZER)(,|$)'::text) OR ((current_setting('app.roles'::text, true) ~ '(^|,)DRIVER(,|$)'::text) AND (driver_id = (NULLIF(current_setting('app.driver_id'::text, true), ''::text))::bigint)) OR ((current_setting('app.roles'::text, true) ~ '(^|,)JUDGE(,|$)'::text) AND (EXISTS ( SELECT
   FROM public.judge_assignments assignment
  WHERE ((assignment.stage_id = applications.stage_id) AND (assignment.judge_user_id = (NULLIF(current_setting('app.user_id'::text, true), ''::text))::bigint)))) AND (status_id IN ( SELECT application_statuses.id
   FROM public.application_statuses
  WHERE (application_statuses.code = 'APPROVED'::text))))));


--
-- Name: audit_log audit_api_append; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY audit_api_append ON public.audit_log FOR INSERT TO dc_app_rw WITH CHECK ((action !~~ 'dba.%'::text));


--
-- Name: audit_log audit_api_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY audit_api_read ON public.audit_log FOR SELECT TO dc_app_rw USING ((action !~~ 'dba.%'::text));


--
-- Name: audit_log audit_backup_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY audit_backup_read ON public.audit_log FOR SELECT TO dc_backup USING (true);


--
-- Name: audit_log audit_infrastructure_append; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY audit_infrastructure_append ON public.audit_log FOR INSERT TO dc_dba WITH CHECK ((action ~~ 'dba.%'::text));


--
-- Name: audit_log; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;

--
-- Name: qualification_scores; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.qualification_scores ENABLE ROW LEVEL SECURITY;

--
-- Name: qualification_scores qualification_scores_backend; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY qualification_scores_backend ON public.qualification_scores TO dc_app_login USING (true) WITH CHECK (true);


--
-- Name: qualification_scores qualification_scores_backup_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY qualification_scores_backup_read ON public.qualification_scores FOR SELECT TO dc_backup USING (true);


--
-- Name: qualification_scores qualification_scores_role_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY qualification_scores_role_scope ON public.qualification_scores FOR SELECT TO dc_app_rw USING (((current_setting('app.roles'::text, true) ~ '(^|,)CHIEF_ORGANIZER(,|$)'::text) OR ((current_setting('app.roles'::text, true) ~ '(^|,)JUDGE(,|$)'::text) AND (judge_user_id = (NULLIF(current_setting('app.user_id'::text, true), ''::text))::bigint) AND (EXISTS ( SELECT
   FROM public.judge_assignments assignment
  WHERE ((assignment.stage_id = qualification_scores.stage_id) AND (assignment.judge_user_id = qualification_scores.judge_user_id)))))));


--
-- Name: user_roles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

--
-- Name: user_roles user_roles_api_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_roles_api_read ON public.user_roles FOR SELECT TO dc_app_rw USING (true);


--
-- Name: user_roles user_roles_backup_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_roles_backup_read ON public.user_roles FOR SELECT TO dc_backup USING (true);


--
-- Name: user_roles user_roles_driver_registration; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_roles_driver_registration ON public.user_roles FOR INSERT TO dc_app_rw WITH CHECK ((role_id IN ( SELECT roles.id
   FROM public.roles
  WHERE (roles.code = ANY (ARRAY['DRIVER'::text, 'GUEST'::text])))));


--
-- PostgreSQL database dump complete
--

\unrestrict VFccvRUUaZTULCYAm2OOq4fFUulfPcMbCmR86HUZ9aEoqlKq1zjMJNbtuWyusK7

