# Неделя 3. Реализация базы данных

## 1. Выполненные работы

| Требование | Статус | Артефакт |
|------------|--------|----------|
| Созданы таблицы и связи | Выполнено | `packages/db/prisma/migrations/20250915000000_init/migration.sql` |
| Ограничения целостности | Выполнено | FK, UNIQUE, NOT NULL в миграции и Prisma schema |
| Тестовые данные | Выполнено | `packages/db/prisma/seed.ts` |
| Документация: структурная схема БД | Выполнено | [diagrams/Strukturnaya_shema_BD.md](../diagrams/Strukturnaya_shema_BD.md) |

## 2. Инструменты

- **ORM / миграции:** Prisma 5 (`schema.prisma`, `prisma migrate deploy`).
- **СУБД:** PostgreSQL 16 (Docker Compose `docker/docker-compose.yml`).
- **Наполнение:** `pnpm db:seed` — демо-пользователи, сезон, чемпионат, этапы, заявки, метрики АБД.

## 3. Ограничения целостности (примеры)

| Таблица | Ограничение | Назначение |
|---------|-------------|------------|
| applications | FK → stages, drivers, cars, application_statuses | Ссылочная целостность |
| applications | UNIQUE(stage_id, driver_id) | Одна заявка пилота на этап |
| stages | UNIQUE(championship_id, stage_no) | Номер этапа в чемпионате |
| user_roles | PK (user_id, role_id) | Связь M:M |
| cars | UNIQUE(vin) | Уникальность VIN |
| drivers | UNIQUE(license_no) | Уникальность лицензии |

Архивирование: поле `archived_at` вместо физического DELETE для ключевых реестров.

## 4. Тестовые данные (seed)

| Объект | Количество / состав |
|--------|---------------------|
| Пользователи | 101 активная демо-учётная запись: 2 DBA, главный организатор, 2 организатора, 5 судей, 91 пилот (пароль `password123`) |
| Роли | DBA, CHIEF_ORGANIZER, ORGANIZER, JUDGE, DRIVER, GUEST; гость работает без входа |
| Справочники | классы авто, статусы заявок |
| Соревнования | сезон, чемпионат, трасса, ≥1 этап |
| Заявки и результаты | демо-заявки, standings, stage_results |
| АБД | записи в `dba_metrics_history`, `dba_backups` |

Подробнее: [appendices/B_test_data.md](../appendices/B_test_data.md).

## 5. Команды развёртывания

```bash
pnpm docker:up
pnpm db:setup
# или по шагам: db:generate, db:migrate, db:seed
```

## 6. Результаты недели

- БД развёрнута и наполнена демо-данными.
- Структурная схема задокументирована.
- Готова основа для серверной логики (неделя 4).

## 7. Ссылки

- [Структурная схема БД](../diagrams/Strukturnaya_shema_BD.md)
- [Тестовые данные](../appendices/B_test_data.md)
