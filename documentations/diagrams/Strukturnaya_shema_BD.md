# Структурная схема базы данных DriftControl

Документ соответствует требованию недели 3: **описание физической структуры** таблиц PostgreSQL (схема `public`, Prisma).

## 1. Группы таблиц

```mermaid
flowchart TB
  subgraph access [Доступ и служебное]
    users
    roles
    permissions
    user_roles
    role_permissions
    user_settings
    refresh_tokens
    audit_log
    emergency_access_requests
  end

  subgraph ref [Справочники]
    car_classes
    application_statuses
  end

  subgraph sport [Соревнования]
    seasons
    championships
    tracks
    stages
  end

  subgraph people [Участники]
    teams
    drivers
    team_members
    cars
  end

  subgraph apps [Заявки и результаты]
    applications
    stage_results
    championship_standings
  end

  subgraph dba [АБД]
    dba_metrics_history
    dba_maintenance_jobs
    dba_backups
  end

  championships --> stages
  stages --> applications
  drivers --> applications
  applications --> stage_results
```

## 2. Таблицы (краткий паспорт)

| Таблица | PK | Основные FK | Примечание |
|---------|----|-------------|------------|
| users | id | — | login, email UNIQUE |
| roles | id | — | code UNIQUE |
| permissions | id | — | code UNIQUE |
| user_roles | user_id, role_id | users, roles | M:M |
| role_permissions | role_id, permission_id | roles, permissions | M:M |
| seasons | id | — | год, даты сезона |
| championships | id | season_id | points_table JSON |
| tracks | id | — | трасса |
| stages | id | championship_id, track_id | лимит участников, статус |
| drivers | id | user_id? | license_no UNIQUE |
| cars | id | owner_driver_id, car_class_id | vin UNIQUE |
| applications | id | stage_id, driver_id, car_id, status_id | UNIQUE(stage_id, driver_id) |
| stage_results | id | stage_id, application_id | баллы, место |
| championship_standings | id | championship_id, driver_id | зачёт |
| audit_log | id | actor_id? | JSON before/after |
| dba_backups | id | — | метаданные бэкапов |
| dba_metrics_history | id | — | метрики мониторинга |
| dba_maintenance_jobs | id | — | VACUUM, REINDEX и т.д. |

## 3. Представления и серверные объекты (недели 4–5)

После миграции `20251019000000_server_logic`:

| Объект | Тип |
|--------|-----|
| v_stages_active | VIEW |
| v_applications_registry | VIEW |
| v_championship_leaderboard | VIEW |
| v_users_directory_masked | VIEW |
| fn_stage_registration_is_open | FUNCTION |
| fn_count_active_applications | FUNCTION |
| sp_submit_application | FUNCTION |
| sp_change_application_status | FUNCTION |
| sp_refresh_championship_standings | FUNCTION |
| audit_log_immutable | TRIGGER |
| application_before_insert | TRIGGER |
| stage_results_validate | TRIGGER |

Полный листинг: `packages/db/prisma/migrations/20251019000000_server_logic/migration.sql`, [appendices/A_listings_sql.md](../appendices/A_listings_sql.md).

## 4. Источник правды

- `packages/db/prisma/schema.prisma`
- `packages/db/prisma/migrations/*/migration.sql`
