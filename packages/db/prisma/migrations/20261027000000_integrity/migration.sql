-- Проверки работают и при прямом доступе SQL, и через API.
ALTER TABLE stages ADD CONSTRAINT stages_capacity_positive CHECK (participants_limit > 0);
ALTER TABLE stages ADD CONSTRAINT stages_registration_dates CHECK (registration_opens_at < registration_closes_at);
ALTER TABLE applications ADD CONSTRAINT applications_number_positive CHECK (car_number BETWEEN 1 AND 9999);
CREATE UNIQUE INDEX applications_active_number ON applications(stage_id, car_number) WHERE archived_at IS NULL;

CREATE OR REPLACE FUNCTION trg_application_before_insert() RETURNS trigger LANGUAGE plpgsql AS $$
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
DROP TRIGGER IF EXISTS application_before_insert ON applications;
CREATE TRIGGER application_before_insert BEFORE INSERT OR UPDATE OF stage_id, driver_id, car_id, archived_at
ON applications FOR EACH ROW EXECUTE FUNCTION trg_application_before_insert();

CREATE OR REPLACE FUNCTION trg_result_stage_consistency() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM applications WHERE id = NEW.application_id AND stage_id = NEW.stage_id) THEN
    RAISE EXCEPTION 'INVALID_RESULT_STAGE';
  END IF;
  IF NEW.final_place IS NOT NULL AND NEW.final_place < 1 THEN RAISE EXCEPTION 'INVALID_PLACE'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER result_stage_consistency BEFORE INSERT OR UPDATE ON stage_results
FOR EACH ROW EXECUTE FUNCTION trg_result_stage_consistency();

-- Блокировка заявки исключает одновременную обработку и отзыв.
CREATE OR REPLACE FUNCTION sp_change_application_status(p_application_id bigint, p_new_status_id bigint, p_actor_id bigint, p_reason text DEFAULT NULL)
RETURNS void LANGUAGE plpgsql AS $$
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

-- Настоящие процедуры PostgreSQL (CALL), отдельно от функций (SELECT).
CREATE PROCEDURE pr_submit_application(IN p_stage bigint, IN p_driver bigint, IN p_car bigint, IN p_number int, IN p_status bigint, INOUT p_id bigint DEFAULT NULL)
LANGUAGE plpgsql AS $$ BEGIN p_id := sp_submit_application(p_stage,p_driver,p_car,p_number,p_status); END $$;
CREATE PROCEDURE pr_change_application_status(IN p_id bigint, IN p_status bigint, IN p_actor bigint, IN p_reason text DEFAULT NULL)
LANGUAGE plpgsql AS $$ BEGIN PERFORM sp_change_application_status(p_id,p_status,p_actor,p_reason); END $$;
CREATE PROCEDURE pr_refresh_standings(IN p_championship bigint)
LANGUAGE plpgsql AS $$ BEGIN
  PERFORM id FROM championships WHERE id = p_championship FOR UPDATE;
  DELETE FROM championship_standings WHERE championship_id = p_championship;
  PERFORM sp_refresh_championship_standings(p_championship);
END $$;
