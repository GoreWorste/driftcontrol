-- DriftControl: роли и привилегии PostgreSQL
-- Суперпользователя «Администратор системы» нет — разделение на бизнес и инфраструктуру

-- Групповые роли (NOLOGIN) — носители привилегий
DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_app_rw') THEN
    CREATE ROLE dc_app_rw NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_app_ro') THEN
    CREATE ROLE dc_app_ro NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_reports') THEN
    CREATE ROLE dc_reports NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_migrator') THEN
    CREATE ROLE dc_migrator NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_backup') THEN
    CREATE ROLE dc_backup NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_auditor') THEN
    CREATE ROLE dc_auditor NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_monitor') THEN
    CREATE ROLE dc_monitor NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_dba') THEN
    CREATE ROLE dc_dba NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dc_breakglass') THEN
    CREATE ROLE dc_breakglass NOLOGIN;
  END IF;
END $$;

-- Схемы (для полной реализации; Prisma использует public)
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS ref;
CREATE SCHEMA IF NOT EXISTS audit;
CREATE SCHEMA IF NOT EXISTS report;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS archive;
CREATE SCHEMA IF NOT EXISTS dba;

-- Отзываем лишние права у PUBLIC
REVOKE ALL ON DATABASE driftcontrol FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM PUBLIC;

-- АБД: мониторинг и служебные схемы, но НЕ бизнес-данные
GRANT USAGE ON SCHEMA dba, audit TO dc_dba;
GRANT pg_monitor TO dc_dba;

-- Ключевое ограничение: dc_dba НЕ получает SELECT на бизнес-таблицы
-- (в production таблицы будут в схеме app, здесь — public через Prisma)

-- Функции маскирования ПДн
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

COMMENT ON ROLE dc_dba IS 'Администратор БД — инфраструктура, без доступа к бизнес-строкам';
COMMENT ON ROLE dc_breakglass IS 'Аварийный доступ — NOLOGIN по умолчанию, активация через break-glass';
