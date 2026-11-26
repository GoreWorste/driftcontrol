CREATE TABLE judge_assignments (
  id BIGSERIAL PRIMARY KEY,
  stage_id BIGINT NOT NULL REFERENCES stages(id) ON DELETE RESTRICT,
  judge_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT judge_assignments_stage_judge_uq UNIQUE (stage_id, judge_user_id)
);

CREATE TABLE qualification_scores (
  id BIGSERIAL PRIMARY KEY,
  stage_id BIGINT NOT NULL REFERENCES stages(id) ON DELETE RESTRICT,
  application_id BIGINT NOT NULL REFERENCES applications(id) ON DELETE RESTRICT,
  judge_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  score NUMERIC(5,2) NOT NULL CHECK (score >= 0 AND score <= 100),
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT qualification_scores_judge_uq UNIQUE (stage_id, application_id, judge_user_id)
);

CREATE INDEX qualification_scores_stage_application_idx ON qualification_scores(stage_id, application_id);

CREATE OR REPLACE FUNCTION check_qualification_score() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM applications a
      JOIN application_statuses s ON s.id = a.status_id
      JOIN judge_assignments ja ON ja.stage_id = NEW.stage_id AND ja.judge_user_id = NEW.judge_user_id
    WHERE a.id = NEW.application_id AND a.stage_id = NEW.stage_id
      AND a.archived_at IS NULL AND s.code = 'APPROVED'
  ) THEN
    RAISE EXCEPTION 'SCORE_REQUIRES_ASSIGNED_JUDGE_AND_APPROVED_APPLICATION';
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$;

CREATE TRIGGER qualification_score_integrity
BEFORE INSERT OR UPDATE OF stage_id, application_id, judge_user_id, score
ON qualification_scores FOR EACH ROW EXECUTE FUNCTION check_qualification_score();

-- Демо-назначение: судья получает доступ только к одному активному этапу.
INSERT INTO judge_assignments(stage_id, judge_user_id)
SELECT s.id, u.id FROM stages s CROSS JOIN users u
WHERE s.stage_no = 1 AND u.login = 'judge'
ON CONFLICT (stage_id, judge_user_id) DO NOTHING;
