# Приложение А. Листинги SQL (серверная логика)

Полный файл миграции:

`packages/db/prisma/migrations/20251019000000_server_logic/migration.sql`

Роли и схемы СУБД (дополнительно):

`packages/db/sql/00_roles_privileges.sql`

---

## А.1. Представление реестра заявок

```sql
CREATE OR REPLACE VIEW v_applications_registry AS
SELECT
  a.id,
  a.stage_id,
  st.name AS stage_name,
  d.first_name || ' ' || d.last_name AS driver_name,
  a.car_number,
  ast.code AS status_code
FROM applications a
JOIN stages st ON st.id = a.stage_id
JOIN drivers d ON d.id = a.driver_id
JOIN application_statuses ast ON ast.id = a.status_id
WHERE a.archived_at IS NULL;
```

## А.2. Функция подачи заявки (транзакция)

```sql
CREATE OR REPLACE FUNCTION sp_submit_application(
  p_stage_id BIGINT,
  p_driver_id BIGINT,
  p_car_id BIGINT,
  p_car_number INT,
  p_status_id BIGINT
) RETURNS BIGINT
LANGUAGE plpgsql
AS $$
-- см. полный листинг в migration.sql
$$;
```

## А.3. Триггер неизменяемого аудита

```sql
CREATE OR REPLACE FUNCTION trg_audit_log_immutable()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'AUDIT_LOG_IS_APPEND_ONLY' USING ERRCODE = 'P9001';
END;
$$;

CREATE TRIGGER audit_log_immutable
  BEFORE UPDATE OR DELETE ON audit_log
  FOR EACH ROW
  EXECUTE FUNCTION trg_audit_log_immutable();
```

## А.4. Примеры вызова

```sql
-- Реестр этапов
SELECT id, name, applications_count FROM v_stages_active;

-- Подача заявки (при открытой регистрации и валидных id)
SELECT sp_submit_application(1, 1, 1, 42, 2);

-- Пересчёт зачёта
SELECT sp_refresh_championship_standings(1);
```
