# Приложение Б. Тестовые данные (seed)

Источник: `packages/db/prisma/seed-coursework.ts`  
Команда: `pnpm db:seed`

## Б.1. Учётные записи

| Логин | Роль | Пароль | Назначение |
|-------|------|--------|------------|
| dba | DBA | password123 | Панель АБД |
| dba2 | DBA | password123 | Второй АБД для двухстороннего подтверждения break-glass |
| chief | CHIEF_ORGANIZER | password123 | Справочники, фиксация результатов, закрытие этапа |
| organizer / organizer2 | ORGANIZER | password123 | Этапы, заявки, допуски и расписание |
| judge / judge2–judge5 | JUDGE | password123 | Судейство назначенных заездов |
| driver1–driver91 | DRIVER | password123 | Профили и личные кабинеты пилотов |
| без входа | GUEST | — | Опубликованная публичная витрина |

Итого создаётся 101 активная демо-учётная запись: 2 DBA, 1 главный организатор, 2 организатора, 5 судей и 91 пилот. Гостевая витрина работает без входа. Роль аналитика в прикладном RBAC отсутствует.

## Б.2. Справочники

- Класс авто: `PRO` — «Профессионалы»
- Статусы заявок: DRAFT, SUBMITTED, IN_REVIEW, APPROVED, REJECTED, NEEDS_CORRECTION

## Б.3. Соревновательный контур

После seed создаются (как минимум):

- сезон и чемпионат;
- трасса и этап(ы) с окном регистрации;
- 91 пилот с профилем, автомобилем и командой;
- 5 команд, по одному тренеру на команду;
- демо-заявки, оценки судей, `stage_results` и `championship_standings`.

## Б.4. Данные АБД

- `dba_metrics_history` — метрики для графиков на `/dba/health`
- `dba_backups` — примеры резервных копий
- `dba_maintenance_jobs` — примеры заданий обслуживания

## Б.5. Проверка наполнения

```sql
SELECT 'users' AS t, COUNT(*) FROM users
UNION ALL SELECT 'stages', COUNT(*) FROM stages
UNION ALL SELECT 'applications', COUNT(*) FROM applications
UNION ALL SELECT 'dba_backups', COUNT(*) FROM dba_backups;
```
