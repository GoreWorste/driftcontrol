# DriftControl — план реализации и мастер-промпт

Документ состоит из двух частей:

- **Часть A. Проектные решения** — стек, архитектура, схема БД, бэкенд, фронт, UI/UX, план работ.
- **Часть B. Промпты** — один «мастер-промпт» и набор пошаговых промптов для генерации кода.

---

# ЧАСТЬ A. ПРОЕКТНЫЕ РЕШЕНИЯ

## 1. Выбор стека и обоснование

| Слой | Технология | Почему именно так |
|---|---|---|
| БД | PostgreSQL 16 | Нужны транзакции, CHECK/EXCLUDE-ограничения, партиционирование аудита, оконные функции для рейтинга, `EXPLAIN` для защиты, JSONB для снимков «до/после» |
| Бэкенд | NestJS (TypeScript) | Модульность 1:1 с реестрами, встроенные Guards под RBAC, интерсепторы под аудит, авто-генерация OpenAPI |
| ORM/миграции | Prisma + сырой SQL для отчётов | Prisma даёт типобезопасность и миграции; тяжёлые агрегаты пишем руками, чтобы показать `EXPLAIN`-планы |
| Валидация | Zod (+ `nestjs-zod`) | Одни и те же схемы переиспользуются на фронте — «серверная валидация» не расходится с клиентской |
| Очереди | BullMQ + Redis | Импорт ≥10k строк и пересчёт рейтинга не должны жить в HTTP-запросе; нужен прогресс |
| Аутентификация | JWT access (15 мин) + refresh в httpOnly cookie, argon2id | Прямо требуется п.7 ТЗ |
| Фронт | React 18 + Vite + TypeScript | Быстрый дев-цикл, требование ТЗ по React |
| Данные на фронте | TanStack Query + TanStack Table | Серверная пагинация/сортировка/фильтры «из коробки», кэш и инвалидация |
| UI | Tailwind CSS + shadcn/ui + Radix | Полный контроль над брендбуком, доступность, тёмная тема через CSS-переменные |
| Формы | react-hook-form + zodResolver | Единая схема валидации с бэком |
| Графики | Recharts | Экспорт в PNG через `html-to-image` |
| PDF | Puppeteer на сервере (расписание) | Печать по HTML-шаблону = совпадает с вёрсткой UI |
| Тесты | Vitest + Supertest (API), Playwright (E2E), k6 (нагрузка) | Закрывает п.11 целиком |
| Инфра | Docker Compose, GitHub Actions | Требуется п.13 |

> Альтернатива, если команда сильнее в Python: FastAPI + SQLAlchemy 2.0 + Alembic + Pydantic + Celery. Вся схема БД и логика ниже переносятся один в один.

## 2. Архитектура системы

```
[React SPA] ──HTTPS──> [Nginx] ──> [NestJS API]
                                      │
                    ┌─────────────────┼──────────────────┐
                    │                 │                  │
             [PostgreSQL 16]    [Redis + BullMQ]    [S3/MinIO]
             данные, аудит      импорт, рейтинг,    фото тех.осмотра,
                                уведомления         экспорты, бэкапы
```

**Слои внутри API (для каждого модуля одинаково):**

```
module/
  ├── *.controller.ts   ← HTTP, DTO, Swagger, @Roles/@Permissions
  ├── *.service.ts      ← бизнес-правила, транзакции
  ├── *.repository.ts   ← Prisma / сырой SQL
  ├── dto/ + schemas/   ← Zod-схемы (шарятся с фронтом через пакет shared)
  └── *.spec.ts
```

**Ключевой принцип:** контроллер не содержит логики, сервис не знает про HTTP, любое изменение состояния идёт через `prisma.$transaction` и пишет в `audit_log` через общий `AuditService`.

**Монорепозиторий:**

```
driftcontrol/
  apps/api/        NestJS
  apps/web/        React
  packages/shared/ Zod-схемы, типы, константы статусов, коды ошибок
  packages/db/     Prisma schema + миграции + seed
  docker/          compose, nginx, backup-скрипты
  docs/            ПЗ, OpenAPI, ER-диаграмма, брендбук
```

## 3. Схема базы данных

### 3.1 Общие соглашения

- Все таблицы: `id BIGSERIAL PK` (или UUID v7, если нужна распределённость), `created_at`, `updated_at`, `created_by`, `updated_by`.
- Вместо удаления — архивирование: `archived_at TIMESTAMPTZ NULL`, `archived_by`, `archive_reason TEXT`. Все выборки идут через вьюхи `v_*_active` с `WHERE archived_at IS NULL`.
- Все временные метки — `TIMESTAMPTZ`, хранение в UTC, форматирование на фронте.
- Денежные/балльные величины — `NUMERIC(6,2)`, не `float`.
- Справочники — отдельные таблицы с `code VARCHAR UNIQUE` (машинный) + `name_ru` / `name_en`.

### 3.2 Реестры (32 таблицы)

**Блок 1. Доступ и служебное**

| Таблица | Ключевые поля | Ограничения |
|---|---|---|
| `users` | login, email, password_hash, full_name, phone, is_active, last_login_at | `UNIQUE(lower(login))`, `UNIQUE(lower(email))` |
| `roles` | code, name, is_system | `UNIQUE(code)` |
| `permissions` | code (`stage.create`), object, action | `UNIQUE(code)` |
| `role_permissions` | role_id, permission_id | PK составной |
| `user_roles` | user_id, role_id, granted_by, granted_at | PK составной |
| `user_settings` | user_id, theme, locale, date_format, page_size, default_filters JSONB | PK = user_id |
| `saved_filters` | user_id, registry_code, name, filter JSONB, is_shared | `UNIQUE(user_id, registry_code, name)` |
| `refresh_tokens` | user_id, token_hash, expires_at, revoked_at, ip, user_agent | индекс по user_id |
| `audit_log` | actor_id, action, object_type, object_id, before JSONB, after JSONB, reason, ip, user_agent, created_at | партиционирование по месяцам |
| `notifications` | user_id, type, payload JSONB, read_at | индекс `(user_id, read_at)` |
| `attachments` | owner_type, owner_id, storage_key, mime, size, uploaded_by | |

**Блок 2. Справочники**

`car_classes`, `application_statuses`, `run_types`, `rejection_reasons`, `inspection_results` — единая структура `(id, code, name_ru, name_en, sort_order, is_active)`.

**Блок 3. Чемпионаты и этапы**

| Таблица | Ключевые поля | Правила |
|---|---|---|
| `seasons` | year, name, starts_on, ends_on | `CHECK (ends_on > starts_on)` |
| `championships` | season_id, name, description, points_table JSONB, status | `points_table` = `{"1":100,"2":88,...}` |
| `tracks` | name, city, address, length_m, surface, lat, lon | |
| `stages` | championship_id, track_id, stage_no, name, event_date, registration_opens_at, registration_closes_at, participants_limit, status | `UNIQUE(championship_id, stage_no)`, `CHECK (registration_closes_at < event_date)`, `CHECK (participants_limit > 0)` |
| `judging_zones` | track_id, name, weight_trajectory, weight_angle, weight_style | сумма весов = 100, проверка триггером |

`stages.status`: `DRAFT → REGISTRATION_OPEN → REGISTRATION_CLOSED → IN_PROGRESS → COMPLETED → PUBLISHED`. Переходы — только через `stage_status_transitions` (таблица допустимых переходов), не свободным `UPDATE`.

**Блок 4. Участники и автомобили**

| Таблица | Ключевые поля | Правила |
|---|---|---|
| `teams` | name, city, founded_year, logo_key | `UNIQUE(lower(name))` |
| `drivers` | user_id, first_name, last_name, birth_date, license_no, city, experience_years, photo_key, is_profile_complete | `UNIQUE(user_id)`, `UNIQUE(license_no)` |
| `driver_nicknames` | driver_id, championship_id, nickname | **`UNIQUE(championship_id, lower(nickname))`** — прямое требование п.4 |
| `team_members` | team_id, driver_id, role, joined_at, left_at | частичный `UNIQUE(driver_id) WHERE left_at IS NULL` — пилот в одной команде одновременно |
| `cars` | owner_driver_id, make, model, year, vin, car_class_id, photo_key | `UNIQUE(vin)` |
| `car_specs` | car_id, engine, power_hp, torque_nm, drivetrain, weight_kg, tyres, suspension | PK = car_id |
| `car_history` | car_id, event_type, from_driver_id, to_driver_id, note, happened_at | лента событий авто |

**Блок 5. Заявки и допуски**

| Таблица | Ключевые поля | Правила |
|---|---|---|
| `applications` | stage_id, driver_id, car_id, car_number, status_id, submitted_at, decided_at, decided_by, rejection_reason_id, comment | **`UNIQUE(stage_id, driver_id)`**, **`UNIQUE(stage_id, car_number) WHERE status != 'REJECTED'`** — требование «уникальный номер в рамках этапа» |
| `application_status_history` | application_id, from_status, to_status, changed_by, reason, changed_at | иммутабельная |
| `tech_inspections` | application_id, inspector_id, started_at, finished_at, result_id, comment, photo_key, deadline_at, is_overdue | `CHECK (result_id IS NULL OR comment IS NOT NULL)`; `is_overdue` — generated column `finished_at > deadline_at OR (finished_at IS NULL AND now() > deadline_at)` |
| `admissions` | application_id, admitted_at, admitted_by, is_admitted, revoke_reason | допуск на этап |

Статусы заявки: `DRAFT → SUBMITTED → IN_REVIEW → APPROVED | REJECTED | NEEDS_CORRECTION`, при этом `NEEDS_CORRECTION → SUBMITTED` разрешён. Матрица переходов — в таблице `application_status_transitions`.

**Блок 6. Заезды и результаты**

| Таблица | Ключевые поля | Правила |
|---|---|---|
| `runs` | stage_id, run_type_id, round, order_no, scheduled_at, judging_zone_id, status | `UNIQUE(stage_id, run_type_id, round, order_no)` |
| `run_participants` | run_id, application_id, side (`LEAD`/`CHASE`/`SOLO`), attempt_no | **`CHECK`-триггер: в одном `run_id` не может быть двух записей с одним `application_id`** — правило «нельзя создать парный заезд с одним и тем же пилотом» |
| `judge_assignments` | run_id, judge_user_id, assigned_by, assigned_at | `UNIQUE(run_id, judge_user_id)` |
| `qualification_scores` | run_id, application_id, judge_user_id, trajectory, angle, style, total (generated), comment, is_published | `CHECK (trajectory BETWEEN 0 AND 100)` и т.д. для всех трёх; `UNIQUE(run_id, application_id, judge_user_id)` |
| `battle_scores` | run_id, judge_user_id, winner_application_id, votes JSONB, comment | `CHECK (winner_application_id IN (участники этого run)` — триггером |
| `score_revisions` | score_type, score_id, before JSONB, after JSONB, reason, changed_by, changed_at | обязательная причина при правке опубликованного |
| `stage_results` | stage_id, application_id, qualification_total, qualification_rank, final_place, points_awarded, calculated_at, is_final | `UNIQUE(stage_id, application_id)` |
| `championship_standings` | championship_id, driver_id, total_points, stages_counted, position, updated_at | `UNIQUE(championship_id, driver_id)` |
| `news` | championship_id NULL, stage_id NULL, title, body, cover_key, published_at, author_id | |

**Блок 7. Импорт**

| Таблица | Поля |
|---|---|
| `import_jobs` | id, type (`APPLICATIONS`/`SCHEDULE`/`RESULTS`), file_key, status, total_rows, valid_rows, error_rows, started_by, started_at, finished_at |
| `import_rows` | job_id, row_no, raw JSONB, parsed JSONB, status, error_code, error_message |

Импорт всегда двухфазный: **фаза 1 — парсинг и валидация в `import_rows` без записи в целевые таблицы, показ предпросмотра; фаза 2 — применение в одной транзакции, при любой ошибке `ROLLBACK`.**

### 3.3 Индексы (минимум под целевые цифры производительности)

```sql
CREATE INDEX idx_applications_stage_status ON applications(stage_id, status_id) WHERE archived_at IS NULL;
CREATE INDEX idx_applications_driver ON applications(driver_id, submitted_at DESC);
CREATE INDEX idx_runs_stage_sched ON runs(stage_id, scheduled_at);
CREATE INDEX idx_qscores_run ON qualification_scores(run_id, application_id);
CREATE INDEX idx_standings_champ_pos ON championship_standings(championship_id, position);
CREATE INDEX idx_audit_object ON audit_log(object_type, object_id, created_at DESC);
CREATE INDEX idx_drivers_search ON drivers USING gin (to_tsvector('russian', first_name || ' ' || last_name));
```

Для реестров на 100k+ записей: keyset-пагинация (`WHERE (sort_key, id) < (:last_key, :last_id)`) вместо `OFFSET`, `COUNT` — приблизительный через `reltuples` при отсутствии фильтров.

### 3.4 Целевые представления для отчётности

```sql
CREATE VIEW v_stage_results_full AS ...       -- результаты этапа + пилот + авто + команда
CREATE VIEW v_application_funnel AS ...        -- воронка статусов + время обработки
CREATE MATERIALIZED VIEW mv_judge_workload AS ... -- загрузка судей, REFRESH по расписанию
```

## 4. Бэкенд: что реализовать

### 4.1 RBAC

Права хранятся строками вида `object.action`: `stage.create`, `application.approve`, `score.edit_after_close`, `result.recalculate`, `audit.read`, `backup.restore`.

Матрица (фрагмент — в ПЗ развернуть полностью):

| Объект / Действие | АБД | Главный организатор | Организатор | Судья | Пилот | Гость |
|---|---|---|---|---|---|---|
| СУБД, роли, схема, миграции | ✔ | — | — | — | — | — |
| Бэкап, восстановление, мониторинг | ✔ | — | — | — | — | — |
| Справочники | — | ✔ | — | — | — | — |
| Этапы и расписание | — | Закрытие этапа | Создание, правка, публикация | назначенные | опубликованные | опубликованные |
| Заявки и допуск | — | чтение | обработка и решение | назначенные заявки | только свои | — |
| Оценки и результаты | — | фиксация и корректировка | — | только назначенные заезды | только свои результаты | опубликованные итоги |
| Отчёты | — | ✔ | — | — | — | — |
| Бизнес-аудит | — | чтение | — | — | — | — |

Реализация: `@RequirePermission('application.approve')` + глобальный `PermissionsGuard`. **Дополнительно — ownership-проверки внутри сервиса** (пилот видит только свои заявки, судья — только свои заезды): проверка на уровне запроса, а не после выборки.

### 4.2 Критичные сервисы

**`StageLifecycleService`**
```
openRegistration(stageId)      → проверка дат, публикация, уведомления
closeRegistration(stageId)     → блокировка подачи заявок
startStage(stageId)            → требует: все допущенные прошли тех.проверку
completeStage(stageId)         → требует: все заезды имеют оценки всех назначенных судей
publishResults(stageId)        → в транзакции: расчёт → stage_results → standings → freeze
```

**`ResultCalculationService.recalculate(stageId)`** — вся операция в одной транзакции с `SELECT ... FOR UPDATE` по `stage_results`:
1. Сумма квалификационных баллов = среднее по судьям, либо сумма — определить в ПЗ и зафиксировать в глоссарии.
2. Ранжирование оконной функцией: `RANK() OVER (PARTITION BY stage_id ORDER BY qualification_total DESC, tie_breaker)`.
3. Разрешение парных заездов по сетке (bracket) до финального места.
4. Начисление очков по `championships.points_table`.
5. Пересчёт `championship_standings`.
6. Запись в `audit_log` с `before`/`after`.

**`AuditInterceptor`** — перехватывает все мутирующие методы, пишет `before`/`after` в JSONB, маскирует ПДн (`phone`, `email`, `birth_date`, `license_no` → `+7***1234`).

**`ImportService`** — общий пайплайн: upload → parse (papaparse/exceljs) → row-level Zod-валидация → дедупликация по ключу → предпросмотр → apply в транзакции → отчёт об ошибках с номерами строк (экспорт в CSV).

### 4.3 REST API (контур)

```
POST   /auth/login  /auth/refresh  /auth/logout  /auth/me
GET    /championships                    ?season&status&page&size&sort
GET    /championships/:id/standings
CRUD   /stages                           POST /stages/:id/open-registration
                                         POST /stages/:id/close
                                         POST /stages/:id/publish
CRUD   /tracks /teams /drivers /cars
GET    /applications                     ?stage&driver&status&overdue
POST   /applications                     (пилот — от своего имени)
POST   /applications/:id/submit
POST   /applications/:id/decision        {decision, reasonId, comment}
POST   /applications/import              → importJobId
GET    /imports/:id/preview  /imports/:id/apply  /imports/:id/errors.csv
CRUD   /tech-inspections                 POST /tech-inspections/:id/finish
CRUD   /runs                             POST /runs/:id/judges
GET    /runs/my                          (судья: назначенные)
POST   /runs/:id/qualification-scores
POST   /runs/:id/battle-result
POST   /stages/:id/recalculate
GET    /reports/driver-rating  /reports/applications-stats
       /reports/judge-workload /reports/applications-inbox /reports/stage-results
       ?format=json|csv
GET    /audit                            ?objectType&objectId&actor&from&to
GET    /me/settings   PUT /me/settings
GET    /me/filters    POST /me/filters
```

Единый формат ошибки:
```json
{ "code": "APPLICATION_DEADLINE_PASSED",
  "message": "Регистрация на этап закрыта 12.05.2026 в 23:59",
  "details": { "stageId": 17, "closedAt": "2026-05-12T20:59:00Z" },
  "traceId": "..." }
```
Коды: `401 UNAUTHENTICATED`, `403 FORBIDDEN` (+ запись в аудит), `409 CONFLICT` для нарушений бизнес-правил, `422` для валидации.

## 5. Фронтенд

### 5.1 Карта маршрутов

```
/login
/                      дашборд по роли
/championships         /championships/:id
/stages                /stages/:id  (вкладки: Инфо | Заявки | Расписание | Судьи | Результаты | Аудит)
/tracks /teams /drivers /cars
/applications          /applications/:id
/tech-inspections
/runs                  /runs/:id/judge   ← экран судьи
/results /standings /news
/reports/*
/admin/users /admin/roles /admin/dictionaries /admin/audit /admin/backups /admin/imports
/me  /me/cars  /me/applications  /me/results  /me/settings
```

### 5.2 Переиспользуемый `<Registry />`

Один компонент закрывает все 13 реестров из п.5 ТЗ:

```tsx
<Registry
  code="applications"
  columns={applicationColumns}       // сортировка: multi-sort через shift+click
  filters={applicationFilters}       // быстрые чипы + расширенная панель
  savedFilters                       // сохранение на сервер
  bulkActions={[approve, reject, exportCsv]}  // с модалкой подтверждения
  rowActions={...}
  pagination="keyset"
  density={userSettings.density}
/>
```

Состояние фильтров — в URL (`?status=SUBMITTED&stage=17&sort=-submitted_at`), чтобы ссылки шарились.

### 5.3 Горячие клавиши (реализовать через `react-hotkeys-hook`)

| Клавиши | Действие | Область |
|---|---|---|
| `Ctrl+K` | командная палитра (переход + действия) | глобально |
| `?` | справка со списком хоткеев | глобально |
| `/` | фокус в поиск | реестры |
| `Ctrl+N` | создать сущность текущего реестра / новый этап | реестры |
| `Ctrl+E` | экспорт (расписание → PDF, реестр → CSV) | реестры |
| `A` | одобрить заявку | реестр заявок |
| `R` | отклонить заявку (откроет модалку причины) | реестр заявок |
| `S` | открыть форму оценки | судейство |
| `P` | выбрать победителя | парный заезд |
| `J` / `K` | следующая / предыдущая строка | реестры |
| `Esc` | закрыть модалку/панель | глобально |

### 5.4 Настройки пользователя

Хранятся в `user_settings` на сервере, подтягиваются при логине, применяются через контекст: тема (CSS-переменные на `<html data-theme>`), язык (i18next, RU/EN), формат даты (`DD.MM.YYYY` / `YYYY-MM-DD`), размер страницы (25/50/100), дефолтные фильтры на реестр.

## 6. UI/UX и брендбук

### 6.1 Брендбук DriftControl

**Палитра (5 тонов + семантика):**

| Токен | Light | Dark | Применение |
|---|---|---|---|
| `--brand` | `#E23E2C` | `#FF5A45` | акцент, основная кнопка, активный таб (цвет дыма/тормозных огней) |
| `--ink` | `#14161A` | `#F2F4F7` | текст |
| `--surface` | `#FFFFFF` | `#14161A` | фон карточек |
| `--muted` | `#6B7280` | `#9BA3AF` | вторичный текст, границы |
| `--asphalt` | `#F5F6F8` | `#1C1F24` | фон страницы |
| `--success / --warning / --danger` | `#12A150 / #E2A03F / #D92D20` | | статусы заявок |

Соответствие статусов цветам: `DRAFT` — muted, `SUBMITTED`/`IN_REVIEW` — warning, `APPROVED` — success, `REJECTED` — danger, `NEEDS_CORRECTION` — brand.

**Типографика:** заголовки — `Unbounded` (или `Druk`-подобный гротеск, отсылка к моторспорту), текст и таблицы — `Inter`, числа — `Inter` с `font-variant-numeric: tabular-nums` (обязательно для таблиц баллов).
Шкала: 32 / 24 / 20 / 16 / 14 / 12.

**Сетка и отступы:** 12 колонок, gutter 24px, база отступов 4px (4/8/12/16/24/32/48).
**Радиусы:** 4px — инпуты, 8px — кнопки/чипы, 12px — карточки, 16px — модалки.
**Иконки:** `lucide-react`, 20px в интерфейсе, 16px в таблицах.
**Логотип:** текстовая метка с угловым срезом (отсылка к углу заноса), favicon — монограмма `DC`.

### 6.2 Брейкпоинты (≥3, требование п.5)

| Название | Ширина | Поведение |
|---|---|---|
| `mobile` | < 640px | таблицы → карточки; нижняя навигация; фильтры в bottom-sheet; массовые операции скрыты |
| `tablet` | 640–1024px | сайдбар сворачивается в иконки; 2 колонки в формах |
| `desktop` | 1024–1440px | полный сайдбар, таблицы с горизонтальным скроллом закреплённой первой колонки |
| `wide` | > 1440px | боковая панель деталей рядом с таблицей (master-detail без перехода) |

### 6.3 Ключевые экраны

**Реестр заявок (рабочая лошадка организатора).** Слева фильтры-чипы (`Этап`, `Статус`, `Просрочено`, `Мой`), сверху строка поиска и кнопки массовых действий (активируются при выборе чекбоксов), таблица с колонками: № / Пилот / Команда / Авто / Номер / Статус (бейдж) / Тех.проверка (иконка-светофор) / Подана / Дедлайн (с обратным отсчётом красным при <24ч). Клик по строке → правая панель с полной карточкой и вкладкой «Журнал изменений».

**Экран судьи (мобайл-фёрст, судья стоит на трассе с планшетом).** Большая карточка текущего заезда: фото и номер пилота, три слайдера/степпера 0–100 (Траектория / Угол / Стиль) с крупными тач-зонами, поле комментария, кнопка «Сохранить и следующий». Для парного заезда — две карточки бок о бок и крупная кнопка «Победитель» на каждой. Автосохранение черновика в localStorage на случай обрыва связи, синхронизация при восстановлении.

**Дашборд этапа.** Воронка заявок (подано → на проверке → допущено → стартовало), таймлайн расписания, прогресс судейства (сколько заездов оценено из скольких), топ-5 квалификации.

**Мастер закрытия этапа.** Пошаговый визард с чеклистом блокеров: «3 заезда без оценок», «2 заявки в IN_REVIEW» — каждый пункт кликабелен и ведёт на проблемные записи. Кнопка «Опубликовать» неактивна, пока есть блокеры; публикация — с диалогом подтверждения и вводом комментария в аудит.

### 6.4 UX-принципы, специфичные для этого ТЗ

1. **Деструктивные и необратимые операции** (отклонение заявки, закрытие этапа, правка опубликованной оценки) → модалка с обязательным полем причины, причина уходит в аудит.
2. **Ошибки бизнес-правил показывать текстом правила**, не кодом: не «409 Conflict», а «Номер 77 уже занят пилотом Иванов на этом этапе».
3. **Импорт — всегда предпросмотр.** Таблица с подсветкой: зелёное — создастся, жёлтое — обновится (дубль), красное — ошибка с номером строки. Кнопка «Применить» показывает итог: «Будет создано 142, обновлено 7, пропущено 3».
4. **Пустые состояния с действием**, а не «Нет данных»: «Заявок на этап пока нет → Открыть регистрацию / Импортировать CSV».
5. **Оптимистичные обновления** только для безопасных действий (отметка уведомления прочитанным), для всего остального — явный лоадер и подтверждение от сервера.

## 7. Отчёты (п.8 ТЗ) — определения метрик

| Отчёт | Метрики | Визуализация |
|---|---|---|
| Рейтинг пилотов | очки на дату, динамика позиции по этапам, ТОП-10 | линейный график позиций + таблица |
| Статистика заявок | доля одобренных/отклонённых, **среднее время обработки = `avg(decided_at − submitted_at)`** по одобренным и отклонённым отдельно | воронка + столбчатая по этапам |
| Загрузка судей | назначено заездов, оценено, **среднее время оценивания = `avg(score.created_at − run.scheduled_at)`**, % просрочек | горизонтальные бары |
| Заявки в работе | по статусу, ответственному, оставшемуся времени до дедлайна | таблица с приоритетной сортировкой |
| Результаты этапа | баллы квалификации по судьям, итоговые очки | таблица + разброс оценок судей (box plot) |

Каждый отчёт: фильтры (период, чемпионат, этап), экспорт CSV, экспорт PNG графика.

## 8. Производительность — целевые цифры (обосновать на защите)

| Операция | Цель | Как достигается |
|---|---|---|
| Открытие реестра, 50/стр., 100k записей | p95 < 300 мс (API) | keyset-пагинация, покрывающие индексы, без `COUNT(*)` |
| Поиск по пилотам, 100k | p95 < 400 мс | GIN + `pg_trgm` |
| Импорт 10k заявок | < 60 с, прогресс каждые 500 строк | BullMQ, `COPY`/batch insert по 1000 |
| Пересчёт рейтинга, 500 пилотов × 10 этапов | < 5 с | один SQL с оконными функциями, не N+1 |
| Отчёт «Загрузка судей» | < 1 с | materialized view, refresh раз в 5 мин |

На защите показать `EXPLAIN (ANALYZE, BUFFERS)` до и после добавления индексов + результаты k6.

## 9. Бэкапы и восстановление (п.10)

- Ночной полный: `pg_dump -Fc` в 03:00, хранение 30 дней.
- Инкрементальные: WAL-архивирование каждые 15 мин (PITR), хранение 7 дней.
- Еженедельная автопроверка: восстановление дампа в тестовую БД + smoke-тест.
- В админке: список бэкапов, кнопка «Создать сейчас», выгрузка, журнал restore.
- Сценарий для защиты: удалить результаты этапа → показать в аудите кто/когда → восстановить PITR на момент до инцидента → сверить контрольные суммы.

## 10. План работ (12 недель, ориентир)

| Неделя | Результат |
|---|---|
| 1 | ER-диаграмма, матрица прав, макеты 5 ключевых экранов, брендбук |
| 2 | Каркас монорепо, Docker Compose, миграции, seed (демо-данные!) |
| 3 | Auth + RBAC + аудит + админка пользователей |
| 4 | Справочники, чемпионаты, этапы, трассы, команды |
| 5 | Пилоты, автомобили, ЛК пилота |
| 6 | Заявки: полный жизненный цикл + тех.проверки |
| 7 | Импорт CSV (заявки) с предпросмотром и транзакционным применением |
| 8 | Расписание, заезды, назначение судей |
| 9 | Судейство (квалификация + парные), экран судьи |
| 10 | Расчёт результатов, рейтинг, закрытие/публикация этапа |
| 11 | Отчёты, дашборды, экспорт PDF/CSV/PNG |
| 12 | Тесты (все 7 видов), нагрузка, restore-демо, ПЗ, README, CHANGELOG |

---

# ЧАСТЬ B. ПРОМПТЫ

## B0. Мастер-промпт (даёте один раз, в начале сессии)

```
Ты — ведущий разработчик информационной системы «DriftControl» (учёт дрифт-соревнований:
чемпионаты, этапы, пилоты, автомобили, заявки, судейство, результаты, рейтинг).

СТЕК (не отклоняйся без явного разрешения):
- Монорепо pnpm workspaces: apps/api (NestJS 10 + TypeScript strict), apps/web (React 18 + Vite + TS),
  packages/shared (Zod-схемы, типы, коды ошибок), packages/db (Prisma + миграции + seed).
- PostgreSQL 16, Prisma ORM, сырой SQL для отчётов и агрегатов.
- Redis + BullMQ для импортов и пересчёта рейтинга.
- Auth: JWT access 15 мин + refresh в httpOnly cookie, argon2id.
- Фронт: TanStack Query + TanStack Table, react-hook-form + zod, Tailwind + shadcn/ui, Recharts, i18next (RU/EN).
- Тесты: Vitest + Supertest (API), Playwright (E2E), k6 (нагрузка).
- Docker Compose, GitHub Actions.

ЖЁСТКИЕ ИНВАРИАНТЫ — нарушать нельзя:
1. Вся валидация и авторизация — на сервере. Клиентские проверки только дублируют серверные.
2. Права в виде строк object.action, проверка через Guard + ownership-проверка внутри сервиса
   (пилот — только свои заявки, судья — только назначенные заезды).
3. Любая мутация — внутри транзакции и с записью в audit_log (actor, object, before JSONB, after JSONB,
   reason, ip, user_agent). ПДн в аудите и экспортах маскируются.
4. Удаления нет — только архивирование (archived_at, archived_by, archive_reason).
5. Пакетные операции (импорт, пересчёт) атомарны: ошибка → полный откат + отчёт с номерами строк.
6. Переходы статусов — только через таблицу допустимых переходов, не свободным UPDATE.
7. Оценки: каждая в диапазоне 0..100, нельзя сохранить без run_id и application_id,
   судья правит только назначенные ему заезды, правка после закрытия этапа — только админ/организатор
   и только с указанием причины.
8. Уникальности: login, email, псевдоним пилота в рамках чемпионата,
   номер автомобиля в рамках этапа, один пилот — одна заявка на этап,
   в одном парном заезде не может быть одного и того же пилота дважды.
9. Нельзя: подать заявку после закрытия регистрации; допустить пилота без пройденной тех.проверки;
   отклонить заявку или проверку без причины; изменить завершённый этап без спец.права.
10. Реестры — серверная пагинация (keyset), многостолбцовая сортировка, фильтры в URL.

СТИЛЬ ОТВЕТА:
- Выдавай полные рабочие файлы с путями, а не фрагменты «...».
- К каждому модулю: миграция/схема → сервис с бизнес-правилами → контроллер с OpenAPI-декораторами →
  тесты → фронт-страница.
- Комментарии — на русском, идентификаторы — на английском.
- Если требование ТЗ противоречиво — явно скажи об этом и предложи решение, не выдумывай молча.

Отвечай «Готов» и жди задания на конкретный модуль.
```

## B1. Промпт на схему БД

```
Сгенерируй packages/db/prisma/schema.prisma для DriftControl со всеми 32 таблицами:
users, roles, permissions, role_permissions, user_roles, user_settings, saved_filters,
refresh_tokens, audit_log, notifications, attachments,
car_classes, application_statuses, run_types, rejection_reasons, inspection_results,
seasons, championships, tracks, stages, judging_zones,
teams, team_members, drivers, driver_nicknames, cars, car_specs, car_history,
applications, application_status_history, tech_inspections, admissions,
runs, run_participants, judge_assignments, qualification_scores, battle_scores,
score_revisions, stage_results, championship_standings, news, import_jobs, import_rows.

Требования:
- Во всех таблицах: id, created_at, updated_at, created_by, updated_by, archived_at, archived_by, archive_reason.
- Реализуй перечисленные в мастер-промпте уникальности, включая частичные индексы
  (номер авто уникален в рамках этапа только среди неотклонённых заявок).
- Добавь миграцию с сырым SQL для того, что Prisma не выражает:
  CHECK-ограничения на диапазон оценок 0..100, generated column tech_inspections.is_overdue,
  триггер запрета одного пилота дважды в одном заезде,
  триггер проверки, что победитель парного заезда — участник этого заезда,
  партиционирование audit_log по месяцам.
- Добавь индексы под целевые показатели: реестр заявок 100k записей, p95 < 300 мс.
- Отдельным файлом: seed.ts с демо-данными — 1 сезон, 1 чемпионат, 4 этапа, 3 трассы,
  60 пилотов, 60 автомобилей, 5 команд, ~200 заявок в разных статусах, расписание,
  оценки и посчитанные результаты по 2 завершённым этапам. Пустых экранов быть не должно.
```

## B2. Промпт на ядро (auth + RBAC + аудит)

```
Реализуй apps/api модули auth, users, roles, audit.
- argon2id, refresh-ротация с отзывом, блокировка после 5 неудачных попыток на 15 минут.
- Полный список permissions (object.action) для объектов: championship, stage, track, team, driver,
  car, application, tech_inspection, run, score, result, standing, news, report, audit, backup,
  user, role, dictionary, import. Действия: read, create, update, archive + специальные
  (application.approve, application.reject, stage.close, stage.publish, score.edit_after_close,
   result.recalculate, backup.restore).
- Роли приложения: DBA, CHIEF_ORGANIZER, ORGANIZER, JUDGE, DRIVER, GUEST — по матрице прав из варианта темы.
- PermissionsGuard + декоратор @RequirePermission. Запрещённый вызов → 403 + запись в audit_log.
- AuditInterceptor: before/after снимки в JSONB, маскирование phone/email/birth_date/license_no.
- Тесты: попытка эскалации прав, доступ к чужой заявке, доступ судьи к неназначенному заезду.
```

## B3. Промпт на заявки и тех.проверки

```
Реализуй модули applications и tech-inspections.
Машина состояний: DRAFT → SUBMITTED → IN_REVIEW → APPROVED | REJECTED | NEEDS_CORRECTION,
плюс NEEDS_CORRECTION → SUBMITTED. Переходы — через таблицу application_status_transitions,
каждый переход пишет строку в application_status_history.

Серверные проверки при submit:
- профиль пилота заполнен (is_profile_complete);
- автомобиль принадлежит пилоту и не архивирован;
- регистрация на этап открыта и дедлайн не истёк;
- лимит участников этапа не превышен (SELECT ... FOR UPDATE на stage, чтобы не было гонки);
- номер авто свободен на этом этапе;
- у пилота ещё нет заявки на этот этап.

Тех.проверка: назначение инспектора фиксирует started_at и deadline_at;
finish требует result и непустой comment, при NEEDS_CORRECTION — ещё и фото;
is_overdue считается на уровне БД; просрочки попадают в отчёт.
Допуск (admissions) выдаётся только при result = PASSED.

Фронт: реестр заявок с фильтрами (этап, статус, просрочено, мой), массовое одобрение/отклонение
с модалкой причины, хоткеи A и R, карточка заявки с вкладкой «Журнал изменений».
Тесты: гонка за последнее место в лимите, подача после дедлайна, дубль номера авто.
```

## B4. Промпт на судейство и расчёт результатов

```
Реализуй модули runs, scores, results.
- Создание расписания: квалификационные и парные заезды, order_no, назначение судей,
  запрет одного пилота дважды в парном заезде.
- Ввод оценок: trajectory/angle/style 0..100, total — generated column,
  один судья = одна оценка на (run, application). Судья видит и правит только свои заезды.
- Парный заезд: выбор победителя из участников заезда + комментарий.
- Правка опубликованной оценки: только с reason, запись в score_revisions + audit_log;
  после stage.status = COMPLETED — только с правом score.edit_after_close.
- ResultCalculationService.recalculate(stageId): одна транзакция,
  агрегация оценок → RANK() OVER (...) → сетка парных заездов → очки по championships.points_table
  → upsert stage_results → пересчёт championship_standings. Идемпотентно.
- StageLifecycleService.publish(stageId): блокеры — незавершённые заезды, заявки в IN_REVIEW,
  заезды без оценок всех назначенных судей. Возвращает список блокеров для визарда на фронте.
- Фронт: мобайл-фёрст экран судьи (крупные степперы 0..100, автосохранение черновика в localStorage,
  хоткеи S и P), визард закрытия этапа с кликабельным чеклистом блокеров.
```

## B5. Промпт на импорт/экспорт

```
Реализуй модуль imports для типов APPLICATIONS, SCHEDULE, RESULTS.
Двухфазная схема:
Фаза 1 (parse): загрузка файла → papaparse/exceljs → построчная Zod-валидация → запись в import_rows
  со статусом VALID | DUPLICATE | ERROR и человекочитаемым error_message с номером строки.
  Дедупликация: заявки — по (stage, driver); расписание — по (stage, run_type, round, order_no);
  результаты — по (stage, application).
Фаза 2 (apply): одна транзакция BullMQ-джобой, прогресс каждые 500 строк.
  Любая ошибка → полный ROLLBACK + отчёт. Частичного применения быть не может.
Экспорт: расписание → PDF (Puppeteer по HTML-шаблону в брендбуке), реестры → CSV с маскированием ПДн,
  графики отчётов → PNG.
Фронт: страница импорта с drag&drop, таблицей предпросмотра (зелёный/жёлтый/красный),
  итоговой строкой «создать N, обновить M, ошибок K», скачиванием отчёта об ошибках CSV.
```

## B6. Промпт на UI-kit и брендбук

```
Собери apps/web/src/shared/ui — дизайн-систему DriftControl.
Токены в CSS-переменных, тема переключается через <html data-theme="light|dark">:
--brand #E23E2C / #FF5A45, --ink #14161A / #F2F4F7, --surface #FFFFFF / #14161A,
--muted #6B7280 / #9BA3AF, --asphalt #F5F6F8 / #1C1F24,
--success #12A150, --warning #E2A03F, --danger #D92D20.
Шрифты: Unbounded (заголовки), Inter (текст, tabular-nums в таблицах). Шкала 32/24/20/16/14/12.
Радиусы 4/8/12/16. База отступов 4px. Иконки lucide-react.
Брейкпоинты: mobile <640 (таблицы → карточки, bottom-sheet фильтры), tablet 640–1024,
desktop 1024–1440, wide >1440 (master-detail рядом).

Компоненты: Button, Input, Select, DatePicker, Checkbox, Badge (статусы заявок в семантических цветах),
Table (multi-sort по shift+click, закреплённая первая колонка, keyset-пагинация),
FilterBar (чипы + расширенная панель + сохранённые фильтры), Modal, ConfirmDialog (с полем причины),
Drawer, Tabs, Toast, EmptyState (обязательно с CTA), Skeleton, CommandPalette (Ctrl+K),
HotkeysHelp (?), ScoreStepper (0..100, тач-зона ≥44px).
Плюс универсальный <Registry /> поверх TanStack Table, которым закрываются все 13 реестров ТЗ.
Отдай также docs/brandbook.md со скриншот-примерами компонентов.
```

## B7. Промпт на отчёты, тесты и эксплуатацию

```
1) Отчёты: реализуй 5 отчётов сырым SQL + эндпоинты с ?format=json|csv и страницы с Recharts:
   «Рейтинг пилотов» (динамика позиций), «Статистика заявок» (воронка, доли, avg(decided_at - submitted_at)),
   «Загрузка судей» (materialized view, refresh каждые 5 мин), «Заявки в работе», «Результаты этапа»
   (включая разброс оценок судей). У каждого — фильтры по периоду/чемпионату/этапу и экспорт CSV/PNG.
2) Тесты: unit на бизнес-правила (все 13 правил из раздела 4 ТЗ — по тесту на правило),
   интеграционный сквозной сценарий импорт заявок → тех.проверка → расписание → оценки → расчёт → отчёт,
   Playwright E2E на 5 юзабилити-сценариев, k6 на импорт 10k строк и реестр 100k записей,
   негативные тесты безопасности (SQL-инъекции, эскалация прав, чужие данные).
   Отдай также docs/test-plan.md и таблицу тест-кейсов «шаг → ожидание → факт».
3) Эксплуатация: docker-compose.yml (api, web, postgres, redis, minio, nginx),
   скрипты backup.sh (pg_dump -Fc, 03:00, хранение 30 дней) и restore.sh с PITR,
   GitHub Actions (lint → typecheck → test → build → миграции),
   README с командами запуска, CHANGELOG, экспорт OpenAPI в docs/openapi.yaml.
```

---

## Как этим пользоваться

1. Дайте модели **B0**, дождитесь «Готов».
2. Идите по **B1 → B7** строго по порядку — каждый следующий опирается на код предыдущего.
3. После каждого шага прогоняйте миграции и тесты, коммитьте отдельной веткой (`feat/applications`, `feat/judging`) — это же требование п.13 ТЗ про Git.
4. Части A.3 (схема БД), A.4.1 (матрица прав), A.6 (брендбук), A.7 (метрики отчётов), A.8 (цифры производительности) можно почти дословно переносить в пояснительную записку.

## Три вещи, которые чаще всего заваливают на защите

- **Пустая БД.** Сделайте богатый seed на шаге B1 в первую очередь — демонстрация «не пустого экрана» прямо прописана в DoD (п.14.3).
- **Клиентская валидация вместо серверной.** Проверьте каждое правило из п.4 ТЗ через curl/Postman в обход UI — именно это будут проверять.
- **Неатомарный импорт.** Заложите отдельный тест: файл, где ошибка в последней строке из 10 000. В БД после этого не должно появиться ни одной записи.
