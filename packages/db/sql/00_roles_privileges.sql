-- Run once per database cluster using its bootstrap administrator.
-- Capability roles cannot authenticate. Provision distinct LOGINs externally.
BEGIN;

DO $roles$
DECLARE
  capability text;
  inherited record;
  capabilities text[] := ARRAY[
    'dc_app_rw', 'dc_app_ro', 'dc_analyst_ro', 'dc_reports', 'dc_migrator',
    'dc_dba', 'dc_backup', 'dc_auditor', 'dc_monitor', 'dc_breakglass'
  ];
BEGIN
  FOREACH capability IN ARRAY capabilities LOOP
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = capability) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', capability);
    END IF;
    EXECUTE format(
      'ALTER ROLE %I NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT',
      capability
    );
  END LOOP;

  -- Remove privileges inherited by old capability roles, including pg_monitor.
  -- In particular, pg_read_all_stats can expose other sessions' query text.
  FOR inherited IN
    SELECT DISTINCT parent.rolname AS parent, member.rolname AS member
      FROM pg_auth_members AS membership
      JOIN pg_roles AS parent ON parent.oid = membership.roleid
      JOIN pg_roles AS member ON member.oid = membership.member
     WHERE member.rolname = ANY (capabilities)
       AND NOT (member.rolname = 'dc_reports' AND parent.rolname = 'dc_analyst_ro')
  LOOP
    EXECUTE format('REVOKE %I FROM %I', inherited.parent, inherited.member);
  END LOOP;
END
$roles$;

-- Compatibility for earlier installations. It carries the same aggregate view
-- access as the analyst and is never bound to a new LOGIN.
GRANT dc_analyst_ro TO dc_reports;
REVOKE ADMIN OPTION FOR dc_analyst_ro FROM dc_reports;

COMMENT ON ROLE dc_app_rw IS 'Бизнес-операции серверного API, без DDL и изменения аудита';
COMMENT ON ROLE dc_analyst_ro IS 'Чтение агрегированного отчёта без доступа к строкам исходных таблиц';
COMMENT ON ROLE dc_reports IS 'Совместимость со старым названием отчётной роли dc_analyst_ro';
COMMENT ON ROLE dc_dba IS 'Инфраструктурные операции и технические данные без доступа к бизнес-строкам';
COMMENT ON ROLE dc_migrator IS 'Доверенный владелец схем и объектов проекта, учётная запись выделена для миграций';
COMMENT ON ROLE dc_backup IS 'Чтение данных для логического дампа, отдельная служебная учётная запись';
COMMENT ON ROLE dc_breakglass IS 'Резервная роль без штатных прав и членств, аварийные заявки обрабатываются отдельно';

COMMIT;
