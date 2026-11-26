-- Храним корректировку главного организатора отдельной записью автора,
-- допускаемой только после закрытия этапа и только с обязательной причиной.
CREATE OR REPLACE FUNCTION check_qualification_score() RETURNS trigger LANGUAGE plpgsql AS $$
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
