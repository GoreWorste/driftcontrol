# Неделя 5. Расширенная серверная логика и защита

## 1. Выполненные работы

| Требование | Статус | Артефакт |
|------------|--------|----------|
| ≥3 процедур, функций, триггеров | Выполнено | §2 (итого >3 каждого типа) |
| Транзакции с откатом | Выполнено | §3 |
| Валидация на сервере | Выполнено | триггеры + Zod/NestJS + SQL |
| Глава «Механизмы защиты» | Начата | [pz/03_Mekhanizmy_zashity.md](../pz/03_Mekhanizmy_zashity.md) |

## 2. Перечень серверных объектов PostgreSQL

### Функции

| Имя | Назначение |
|-----|------------|
| `dba.mask_phone` | Маскирование телефона (роли АБД) |
| `dba.mask_email` | Маскирование email |
| `fn_stage_registration_is_open` | Проверка окна регистрации |
| `fn_count_active_applications` | Подсчёт заявок |
| `sp_submit_application` | Подача заявки |
| `sp_change_application_status` | Смена статуса + запись в audit_log |
| `sp_refresh_championship_standings` | Пересчёт зачёта |

### Триггеры

| Триггер | Событие | Назначение |
|---------|---------|------------|
| `audit_log_immutable` | BEFORE UPDATE/DELETE на audit_log | Append-only аудит |
| `application_before_insert` | BEFORE INSERT на applications | Регистрация и владелец авто |
| `stage_results_validate` | BEFORE INSERT/UPDATE на stage_results | Диапазон баллов |

## 3. Транзакции и откат

**Пример 1 — `sp_submit_application`:** при нарушении лимита участников или закрытой регистрации выполняется `RAISE EXCEPTION`, транзакция откатывается, строка в `applications` не появляется.

**Пример 2 — `sp_change_application_status`:** `UPDATE` заявки и `INSERT` в `audit_log` в одной функции; при ошибке откатывается всё.

**Пример 3 — пакетный сценарий (для отчёта):**

```sql
BEGIN;
  SELECT sp_submit_application(1, 1, 1, 99, 2);
  -- намеренно неверный car_id → исключение
ROLLBACK;
```

**Пример 4 — приложение:** `auth.service.ts` использует `prisma.$transaction` для связанных операций (регистрация пользователя + роль + driver).

## 4. Валидация данных

| Уровень | Механизм |
|---------|----------|
| SQL | UNIQUE, FK, триггеры на applications и stage_results |
| Хранимые функции | Проверка лимита, окна регистрации, владельца авто |
| API | Zod-схемы (`packages/shared`), Guards RBAC |
| Пароли | argon2id |

## 5. Механизмы защиты (начало ПЗ)

См. [pz/03_Mekhanizmy_zashity.md](../pz/03_Mekhanizmy_zashity.md): аутентификация, RBAC, роли PostgreSQL, аудит, маскирование ПДн.

## 6. Применение миграции

```bash
pnpm db:migrate
```

## 7. Ссылки

- SQL: `packages/db/prisma/migrations/20251019000000_server_logic/migration.sql`
- Роли СУБД: `packages/db/sql/00_roles_privileges.sql`
- [Механизмы защиты](../pz/03_Mekhanizmy_zashity.md)
