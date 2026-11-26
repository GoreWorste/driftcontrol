# Неделя 4. Серверная логика: базовые функции

## 1. Выполненные работы

| Требование | Статус | Артефакт |
|------------|--------|----------|
| CRUD-операции | Выполнено | NestJS API + Prisma (см. §2) |
| Представления (VIEW) | Выполнено | миграция `20251019000000_server_logic` |
| Хранимые процедуры / функции (первые) | Выполнено | `sp_submit_application`, др. |
| Листинги в приложениях ПЗ | Выполнено | [appendices/A_listings_sql.md](../appendices/A_listings_sql.md), [appendices/C_CRUD_API.md](../appendices/C_CRUD_API.md) |

## 2. CRUD на уровне приложения (REST + Prisma)

Серверная логика реализована в **NestJS** с транзакциями Prisma; для отчётов и регламентных операций — **SQL-представления и функции** в PostgreSQL.

| Реестр | Create | Read | Update | Delete/архив | Модуль API |
|--------|--------|------|--------|--------------|------------|
| Пользователи / auth | register | login, me | profile PATCH | logout (revoke token) | `auth`, `me` |
| Чемпионаты | — | GET list, standings | — | — | `championships` |
| Этапы | — | GET list, GET :id | — | — | `stages` |
| Заявки | — | GET list | — | — | `applications` |
| Профиль пилота | register (driver) | me/* | PATCH driver, cars | — | `me` |
| Аудит | auto | GET /audit | — | запрещено | `audit` |
| АБД | POST backup | health, backups… | — | — | `dba` |

**Примечание для защиты:** CRUD «в лоб» для всех 30+ таблиц не выведен в UI — реализованы **ключевые реестры** и **личные кабинеты**; остальное описано в ПЗ как этап развития. Создание заявки на уровне БД — `sp_submit_application`.

## 3. Представления (чтение без дублирования логики в коде)

| Представление | Назначение |
|---------------|------------|
| `v_stages_active` | Активные этапы с числом заявок |
| `v_applications_registry` | Реестр заявок для отчётов |
| `v_championship_leaderboard` | Зачёт с именами пилотов |
| `v_users_directory_masked` | Справочник пользователей с маскированием ПДн |

Пример запроса:

```sql
SELECT * FROM v_applications_registry WHERE stage_id = 1 ORDER BY car_number;
```

## 4. Первые хранимые функции

- `fn_stage_registration_is_open(stage_id)` — открыта ли регистрация.
- `fn_count_active_applications(stage_id)` — число заявок на этап.
- `sp_submit_application(...)` — вставка заявки с проверками в **одной транзакции**.

## 5. Результаты недели

- Базовый CRUD доступен через API.
- Представления и функции применены миграцией.
- Листинги включены в приложения документации.

## 6. Ссылки

- [Листинги SQL](../appendices/A_listings_sql.md)
- [CRUD API](../appendices/C_CRUD_API.md)
- Код: `apps/api/src/`
