-- DriftControl: представления, функции, процедуры, триггеры (недели 4–5 КП)

CREATE SCHEMA IF NOT EXISTS dba;

CREATE OR REPLACE FUNCTION dba.mask_phone(phone TEXT) RETURNS TEXT AS $$
  SELECT CASE WHEN phone IS NULL THEN NULL
    ELSE regexp_replace(phone, '(\+7)(\d{3})(\d{3})(\d{2})(\d{2})', '\1***\5\4', 'g')
  END;
$$ LANGUAGE SQL IMMUTABLE;

CREATE OR REPLACE FUNCTION dba.mask_email(email TEXT) RETURNS TEXT AS $$
  SELECT CASE WHEN email IS NULL THEN NULL
    ELSE left(split_part(email, '@', 1), 1) || '***@' || split_part(email, '@', 2)
  END;
$$ LANGUAGE SQL IMMUTABLE;

-- === Представления (CRUD-реестры, отчёты) ===

CREATE OR REPLACE VIEW v_stages_active AS
SELECT
  s.id,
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
  (SELECT COUNT(*)::INT FROM applications a WHERE a.stage_id = s.id AND a.archived_at IS NULL) AS applications_count
FROM stages s
JOIN championships c ON c.id = s.championship_id
JOIN tracks t ON t.id = s.track_id
WHERE s.archived_at IS NULL AND c.archived_at IS NULL;

CREATE OR REPLACE VIEW v_applications_registry AS
SELECT
  a.id,
  a.stage_id,
  st.name AS stage_name,
  st.event_date,
  a.driver_id,
  d.first_name || ' ' || d.last_name AS driver_name,
  a.car_id,
  car.make || ' ' || car.model AS car_name,
  a.car_number,
  ast.code AS status_code,
  ast.name_ru AS status_name,
  a.submitted_at,
  a.created_at
FROM applications a
JOIN stages st ON st.id = a.stage_id
JOIN drivers d ON d.id = a.driver_id
JOIN cars car ON car.id = a.car_id
JOIN application_statuses ast ON ast.id = a.status_id
WHERE a.archived_at IS NULL;

CREATE OR REPLACE VIEW v_championship_leaderboard AS
SELECT
  cs.championship_id,
  ch.name AS championship_name,
  cs.driver_id,
  d.first_name || ' ' || d.last_name AS driver_name,
  cs.total_points,
  cs.stages_counted,
  cs.position,
  cs.updated_at
FROM championship_standings cs
JOIN championships ch ON ch.id = cs.championship_id
JOIN drivers d ON d.id = cs.driver_id
WHERE ch.archived_at IS NULL
ORDER BY cs.championship_id, cs.position NULLS LAST, cs.total_points DESC;

CREATE OR REPLACE VIEW v_users_directory_masked AS
SELECT
  u.id,
  u.login,
  dba.mask_email(u.email) AS email_masked,
  u.full_name,
  dba.mask_phone(u.phone) AS phone_masked,
  u.is_active,
  u.last_login_at,
  (SELECT string_agg(r.code, ', ' ORDER BY r.code)
   FROM user_roles ur
   JOIN roles r ON r.id = ur.role_id
   WHERE ur.user_id = u.id) AS roles
FROM users u
WHERE u.archived_at IS NULL;

-- === Функции ===

CREATE OR REPLACE FUNCTION fn_stage_registration_is_open(p_stage_id BIGINT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM stages s
    WHERE s.id = p_stage_id
      AND s.archived_at IS NULL
      AND s.status IN ('REGISTRATION_OPEN', 'DRAFT')
      AND NOW() >= s.registration_opens_at
      AND NOW() <= s.registration_closes_at
  );
$$;

CREATE OR REPLACE FUNCTION fn_count_active_applications(p_stage_id BIGINT)
RETURNS INTEGER
LANGUAGE sql
STABLE
AS $$
  SELECT COUNT(*)::INT
  FROM applications
  WHERE stage_id = p_stage_id AND archived_at IS NULL;
$$;

-- Подача заявки в одной транзакции (валидация + INSERT)
CREATE OR REPLACE FUNCTION sp_submit_application(
  p_stage_id BIGINT,
  p_driver_id BIGINT,
  p_car_id BIGINT,
  p_car_number INT,
  p_status_id BIGINT
)
RETURNS BIGINT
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

-- Смена статуса заявки с записью в аудит (упрощённо)
CREATE OR REPLACE FUNCTION sp_change_application_status(
  p_application_id BIGINT,
  p_new_status_id BIGINT,
  p_actor_id BIGINT,
  p_reason TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_before JSONB;
  v_after JSONB;
BEGIN
  SELECT to_jsonb(a) INTO v_before
  FROM applications a WHERE a.id = p_application_id AND a.archived_at IS NULL;

  IF v_before IS NULL THEN
    RAISE EXCEPTION 'APPLICATION_NOT_FOUND' USING ERRCODE = 'P0005';
  END IF;

  UPDATE applications
  SET status_id = p_new_status_id,
      decided_at = NOW(),
      decided_by = p_actor_id,
      updated_at = NOW()
  WHERE id = p_application_id;

  SELECT to_jsonb(a) INTO v_after FROM applications a WHERE a.id = p_application_id;

  INSERT INTO audit_log (actor_id, action, object_type, object_id, before, after, reason, created_at)
  VALUES (p_actor_id, 'application.status_change', 'application', p_application_id, v_before, v_after, p_reason, NOW());
END;
$$;

-- Пересчёт зачёта чемпионата по итогам этапов (транзакция)
CREATE OR REPLACE FUNCTION sp_refresh_championship_standings(p_championship_id BIGINT)
RETURNS VOID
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

-- === Триггеры ===

CREATE OR REPLACE FUNCTION trg_audit_log_immutable()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'AUDIT_LOG_IS_APPEND_ONLY' USING ERRCODE = 'P9001';
END;
$$;

DROP TRIGGER IF EXISTS audit_log_immutable ON audit_log;
CREATE TRIGGER audit_log_immutable
  BEFORE UPDATE OR DELETE ON audit_log
  FOR EACH ROW
  EXECUTE FUNCTION trg_audit_log_immutable();

CREATE OR REPLACE FUNCTION trg_application_before_insert()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.archived_at IS NOT NULL THEN
    RETURN NEW;
  END IF;
  IF NOT fn_stage_registration_is_open(NEW.stage_id) THEN
    RAISE EXCEPTION 'REGISTRATION_CLOSED' USING ERRCODE = 'P0001';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM cars
    WHERE id = NEW.car_id AND owner_driver_id = NEW.driver_id AND archived_at IS NULL
  ) THEN
    RAISE EXCEPTION 'CAR_NOT_OWNED_BY_DRIVER' USING ERRCODE = 'P0002';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS application_before_insert ON applications;
CREATE TRIGGER application_before_insert
  BEFORE INSERT ON applications
  FOR EACH ROW
  EXECUTE FUNCTION trg_application_before_insert();

CREATE OR REPLACE FUNCTION trg_stage_results_validate()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS stage_results_validate ON stage_results;
CREATE TRIGGER stage_results_validate
  BEFORE INSERT OR UPDATE ON stage_results
  FOR EACH ROW
  EXECUTE FUNCTION trg_stage_results_validate();
