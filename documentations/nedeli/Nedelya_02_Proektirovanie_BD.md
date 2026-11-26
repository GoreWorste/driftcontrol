# Неделя 2. Проектирование базы данных

## 1. Выполненные работы

| Требование | Статус | Артефакт |
|------------|--------|----------|
| ER-диаграмма | Выполнено | [diagrams/ER_diagram.mmd](../diagrams/ER_diagram.mmd), [diagrams/ER_diagram.md](../diagrams/ER_diagram.md) |
| Сущности и связи 1:1, 1:M, M:M | Выполнено | §3 ниже, [pz/02_Specialnaya_chast_proektirovanie.md](../pz/02_Specialnaya_chast_proektirovanie.md) |
| Нормализация до 3НФ | Выполнено | §4, специальная часть ПЗ |
| Специальная часть ПЗ | Начата | [pz/02_Specialnaya_chast_proektirovanie.md](../pz/02_Specialnaya_chast_proektirovanie.md) |

## 2. Краткое описание модели

Логическая модель охватывает **доступ** (users, roles, permissions), **соревнования** (seasons → championships → stages), **участников** (drivers, cars, teams, coaches), состав команд через team_members, **заявки** (applications), **результаты** (stage_results, championship_standings), **аудит** и **служебные таблицы АБД** (dba_metrics_history, dba_backups, dba_maintenance_jobs).

Физическая реализация — схема `public` через Prisma; целевая декомпозиция по схемам `app`, `audit`, `dba`, `report` описана в `DriftControl_Администратор_БД.md`.

## 3. Типы связей (примеры)

| Связь | Тип | Реализация |
|-------|-----|------------|
| User — UserSettings | **1:1** | `user_settings.user_id` PK, FK → users |
| Team — Coach | **1:1** | обязательный `teams.coach_id` FK + UNIQUE; учебное допущение — у каждой команды один тренер |
| User — Driver | **1:0..1** | `drivers.user_id` UNIQUE |
| Championship — Stage | **1:M** | `stages.championship_id` |
| Stage — Application | **1:M** | `applications.stage_id` |
| Driver — Application | **1:M** | `applications.driver_id` |
| Role — Permission | **M:M** | `role_permissions` (составной PK) |
| User — Role | **M:M** | `user_roles` (составной PK) |
| Team — Driver | **M:M** | таблица-связка `team_members` (PK `(team_id, driver_id)`) и две связи 1:M |

Ограничения уникальности бизнес-уровня: `(championship_id, stage_no)`, `(stage_id, driver_id)`, `(championship_id, driver_id)` в зачёте.

## 4. Нормализация (3НФ)

**1НФ:** атомарные поля; повторяющиеся группы вынесены в отдельные таблицы (статусы заявок — справочник `application_statuses`, не текст в заявке).

**2НФ:** составные ключи только там, где нужно (`user_roles`, `role_permissions`); неключевые атрибуты зависят от всего ключа связи.

**3НФ:** нет транзитивных зависимостей — например, название чемпионата не дублируется в `applications`, а берётся через `stages → championships`; класс авто — через `cars.car_class_id → car_classes`.

Исключение по производительности: в представлениях (`v_applications_registry`) допускается денормализация **только для чтения**.

## 5. Результаты недели

- ER-диаграмма в формате Mermaid.
- Описание сущностей и кардинальностей.
- Обоснование 3НФ.
- Раздел специальной части ПЗ по проектированию.

## 6. Ссылки

- [Специальная часть — проектирование](../pz/02_Specialnaya_chast_proektirovanie.md)
- [Структурная схема](../diagrams/Strukturnaya_shema_BD.md)
- Исходная схема: `packages/db/prisma/schema.prisma`
