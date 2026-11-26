ALTER TABLE applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE qualification_scores ENABLE ROW LEVEL SECURITY;

CREATE POLICY applications_role_scope ON applications
  TO PUBLIC
  USING (
    current_setting('app.roles', true) ~ '(^|,)(ORGANIZER|CHIEF_ORGANIZER|JUDGE)(,|$)'
    OR driver_id = NULLIF(current_setting('app.driver_id', true), '')::bigint
  )
  WITH CHECK (
    current_setting('app.roles', true) ~ '(^|,)(ORGANIZER|CHIEF_ORGANIZER|JUDGE)(,|$)'
    OR driver_id = NULLIF(current_setting('app.driver_id', true), '')::bigint
  );

CREATE POLICY qualification_scores_role_scope ON qualification_scores
  TO PUBLIC
  USING (
    current_setting('app.roles', true) ~ '(^|,)(ORGANIZER|CHIEF_ORGANIZER)(,|$)'
    OR judge_user_id = NULLIF(current_setting('app.user_id', true), '')::bigint
  )
  WITH CHECK (
    current_setting('app.roles', true) ~ '(^|,)(ORGANIZER|CHIEF_ORGANIZER)(,|$)'
    OR judge_user_id = NULLIF(current_setting('app.user_id', true), '')::bigint
  );
