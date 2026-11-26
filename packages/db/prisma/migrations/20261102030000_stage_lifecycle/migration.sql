-- Поля регистрации в учебной схеме хранят UTC-значения как timestamp without time zone.
-- Сравнение с now() напрямую неявно интерпретирует их в часовом поясе сессии.
-- Приводим текущее время к UTC wall-clock перед сравнением, чтобы PostgreSQL и API
-- одинаково трактовали открытие и закрытие окна регистрации.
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
      AND (NOW() AT TIME ZONE 'UTC') >= s.registration_opens_at
      AND (NOW() AT TIME ZONE 'UTC') <= s.registration_closes_at
  );
$$;
