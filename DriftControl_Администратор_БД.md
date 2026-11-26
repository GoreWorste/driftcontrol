# DriftControl — роль «Администратор базы данных»

> Этот документ заменяет раздел про «Администратора системы» из первого файла и становится ядром проекта.
> Остальные разделы (схема БД, заявки, судейство, отчёты) остаются в силе, но подчиняются описанным здесь ограничениям.

---

## 1. Главный тезис: суперпользователя нет

В исходном ТЗ «Администратор системы» мог всё: пользователи, справочники, **корректировка результатов**, закрытие этапа, бэкапы. Это классическая ошибка проектирования — одна учётка, компрометация которой означает и потерю данных, и незаметную подмену итогов чемпионата.

Мы разносим эти полномочия на два независимых контура:

| Контур | Кто | Что может | Чего НЕ может |
|---|---|---|---|
| **Бизнес-контур** | Главный организатор | Пользователи приложения, роли приложения, справочники, корректировка результатов, закрытие этапа | Читать напрямую БД, менять схему, делать/восстанавливать бэкапы, чистить аудит |
| **Инфраструктурный контур** | **Администратор БД (АБД)** | Роли и привилегии в СУБД, схема и миграции, бэкап/restore, мониторинг, обслуживание, партиции, репликация | Изменять строки в бизнес-таблицах (`stage_results`, `qualification_scores`, `applications`...), удалять записи аудита, выдавать себе бизнес-права |

**Формулировка для защиты:** «АБД отвечает за то, чтобы данные были живы, быстры и защищены. За то, *какие* это данные, отвечает организатор. Ни один из них в одиночку не может незаметно подменить результаты соревнования.»

Технически это не декларация, а ограничение в самой СУБД — см. §3.

### 1.1 Как закрыть аварийные ситуации без суперпользователя

Потребность «иногда всё-таки надо влезть руками» закрывается не постоянными правами, а процедурой **break-glass**:

1. Существует роль `dc_breakglass` с расширенными правами, у которой `NOLOGIN` в обычном режиме.
2. Активация: организатор создаёт заявку на аварийный доступ в приложении (`emergency_access_requests`) с причиной и сроком; АБД её подтверждает — **нужны оба**.
3. Приложение/скрипт выполняет `ALTER ROLE dc_breakglass LOGIN` и выдаёт одноразовый пароль, срок жизни — 60 минут, `VALID UNTIL` жёстко проставлен.
4. На время сессии `pgaudit` пишет **все** команды этой роли, включая `SELECT`.
5. По истечении срока `pg_cron` автоматически делает `NOLOGIN` и шлёт отчёт: кто, когда, зачем, какие запросы выполнил.
6. Каждая активация — отдельный пункт в отчёте по безопасности.

Это ровно то, что в ТЗ названо «аварийные операции», но в безопасном исполнении.

---

## 2. Архитектура доступа: схемы и роли PostgreSQL

### 2.1 Схемы

| Схема | Содержимое | Смысл |
|---|---|---|
| `app` | Бизнес-таблицы: чемпионаты, этапы, пилоты, заявки, заезды, оценки, результаты | Основные данные |
| `ref` | Справочники: классы авто, статусы, типы заездов, причины отклонения | Редко меняются, отдельные права |
| `audit` | `audit_log` (партиционированная), `ddl_log`, `login_log`, `score_revisions` | Только вставка, никакого UPDATE/DELETE |
| `report` | Вьюхи для служебного сервиса отчётности, **с маскированием ПДн** | Отдельная техническая роль PostgreSQL; роли приложения не добавляет |
| `staging` | `import_jobs`, `import_rows`, временные таблицы импорта | Изолирует «грязные» данные от боевых |
| `archive` | Отсоединённые партиции аудита, архивные копии | Хранение по регламенту |
| `dba` | Служебные функции, вьюхи мониторинга, таблицы регламентов обслуживания | Рабочее пространство АБД |

Разделение на схемы — не косметика: оно позволяет выдавать права пачками (`GRANT USAGE ON SCHEMA report TO dc_reports`) и делает матрицу привилегий обозримой.

### 2.2 Групповые роли (NOLOGIN) и пользователи (LOGIN)

```sql
-- Групповые роли — носители привилегий, входить под ними нельзя
CREATE ROLE dc_app_rw      NOLOGIN;  -- рабочая роль backend-приложения
CREATE ROLE dc_app_ro      NOLOGIN;  -- read-only реплика для отчётов
CREATE ROLE dc_reports    NOLOGIN;  -- технический сервис отчётности: только схема report
CREATE ROLE dc_migrator    NOLOGIN;  -- владелец объектов, единственный, кто делает DDL
CREATE ROLE dc_backup      NOLOGIN;  -- pg_dump / pg_basebackup
CREATE ROLE dc_auditor     NOLOGIN;  -- чтение audit.*, ничего больше
CREATE ROLE dc_monitor     NOLOGIN;  -- pg_monitor + pg_stat_statements
CREATE ROLE dc_dba         NOLOGIN;  -- администратор БД (без прав на DML бизнес-таблиц!)
CREATE ROLE dc_breakglass  NOLOGIN;  -- аварийный доступ, включается процедурой

-- Учётные записи
CREATE ROLE app_service   LOGIN PASSWORD :'app_pwd'   IN ROLE dc_app_rw   CONNECTION LIMIT 60;
CREATE ROLE report_service LOGIN PASSWORD :'rep_pwd'  IN ROLE dc_reports CONNECTION LIMIT 10;
CREATE ROLE migrator      LOGIN PASSWORD :'mig_pwd'   IN ROLE dc_migrator CONNECTION LIMIT 2;
CREATE ROLE backup_agent  LOGIN PASSWORD :'bak_pwd'   IN ROLE dc_backup   CONNECTION LIMIT 3;
CREATE ROLE dba_ivanov    LOGIN PASSWORD :'dba_pwd'   IN ROLE dc_dba, dc_monitor, dc_auditor;
```

**Ключевая деталь:** владелец всех объектов — `dc_migrator`, а не `dc_dba` и не `app_service`. Приложение физически не может выполнить `DROP TABLE` или `ALTER TABLE`, даже если через него проведут SQL-инъекцию.

### 2.3 Базовая выдача привилегий

```sql
-- Отзываем всё лишнее по умолчанию
REVOKE ALL ON DATABASE driftcontrol FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT CONNECT ON DATABASE driftcontrol TO dc_app_rw, dc_app_ro, dc_reports,
                                          dc_migrator, dc_backup, dc_auditor, dc_monitor, dc_dba;

-- Приложение: DML по бизнес-данным, но без DDL
GRANT USAGE ON SCHEMA app, ref, staging TO dc_app_rw;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA app TO dc_app_rw;
GRANT SELECT ON ALL TABLES IN SCHEMA ref TO dc_app_rw;
GRANT ALL ON ALL TABLES IN SCHEMA staging TO dc_app_rw;
-- DELETE не выдаём вообще: в системе принято архивирование, а не удаление
REVOKE DELETE ON ALL TABLES IN SCHEMA app FROM dc_app_rw;

-- Аудит: приложение может только вставлять
GRANT USAGE ON SCHEMA audit TO dc_app_rw;
GRANT INSERT ON audit.audit_log TO dc_app_rw;
REVOKE UPDATE, DELETE, TRUNCATE ON audit.audit_log FROM dc_app_rw, dc_dba, dc_migrator;

-- Сервис отчётности: только витрины с маскированием
GRANT USAGE ON SCHEMA report TO dc_reports;
GRANT SELECT ON ALL TABLES IN SCHEMA report TO dc_reports;

-- АБД: полный доступ к метаданным и обслуживанию, но НЕ к строкам бизнес-таблиц
GRANT USAGE ON SCHEMA app, ref, audit, report, staging, archive, dba TO dc_dba;
GRANT SELECT ON ALL TABLES IN SCHEMA audit TO dc_dba;
GRANT ALL ON ALL TABLES IN SCHEMA dba TO dc_dba;
GRANT pg_monitor, pg_read_all_stats, pg_signal_backend TO dc_dba;
-- намеренно НЕ выдаём: SELECT/INSERT/UPDATE на app.*

-- Права на будущие объекты
ALTER DEFAULT PRIVILEGES FOR ROLE dc_migrator IN SCHEMA app
  GRANT SELECT, INSERT, UPDATE ON TABLES TO dc_app_rw;
ALTER DEFAULT PRIVILEGES FOR ROLE dc_migrator IN SCHEMA report
  GRANT SELECT ON TABLES TO dc_reports;
```

Строка `-- намеренно НЕ выдаём` — самая важная в проекте. Именно её нужно уметь объяснить.

### 2.4 Колоночные права и маскирование ПДн

```sql
-- Сервис отчётности работает только с представлениями без исходных персональных данных
CREATE OR REPLACE VIEW report.v_drivers AS
SELECT d.id,
       d.first_name,
       d.last_name,
       dba.mask_phone(d.phone)      AS phone,
       dba.mask_email(u.email)      AS email,
       date_part('year', d.birth_date)::int AS birth_year,  -- вместо полной даты
       'LIC-***' || right(d.license_no, 3) AS license_no,
       d.city, d.experience_years
FROM app.drivers d JOIN app.users u ON u.id = d.user_id
WHERE d.archived_at IS NULL;

ALTER VIEW report.v_drivers SET (security_barrier = true);
```

Функции `dba.mask_phone`, `dba.mask_email` помечаются `IMMUTABLE` и используются также в аудите и экспортах. Требование ТЗ «маскирование ПДн в журналах/экспортах» закрывается на уровне СУБД, а не на уровне надежды на разработчика фронта.

### 2.5 Row-Level Security как второй рубеж

Приложение уже проверяет, что пилот видит только свои заявки. RLS дублирует это в СУБД — на случай бага в приложении или SQL-инъекции:

```sql
ALTER TABLE app.applications ENABLE ROW LEVEL SECURITY;

CREATE POLICY p_applications_driver_own ON app.applications
  FOR SELECT TO dc_app_rw
  USING (
    current_setting('app.role', true) <> 'DRIVER'
    OR driver_id = current_setting('app.driver_id', true)::bigint
  );

CREATE POLICY p_scores_judge_assigned ON app.qualification_scores
  FOR ALL TO dc_app_rw
  USING (
    current_setting('app.role', true) <> 'JUDGE'
    OR EXISTS (SELECT 1 FROM app.judge_assignments ja
               WHERE ja.run_id = qualification_scores.run_id
                 AND ja.judge_user_id = current_setting('app.user_id', true)::bigint)
  );
```

Приложение перед каждым запросом выставляет контекст:
```sql
SELECT set_config('app.user_id', $1, true),
       set_config('app.role', $2, true),
       set_config('app.driver_id', $3, true);
```
`true` в третьем параметре = действует только внутри транзакции, не протекает между запросами в пуле соединений. **Это тонкое место при использовании pgbouncer — обязательно разобрать в ПЗ.**

---

## 3. Защита аудита от самого АБД

Журнал аудита бесполезен, если его может отредактировать тот, кто чаще всего под подозрением. Меры:

```sql
-- 1. Только вставка, никому никакого UPDATE/DELETE
REVOKE UPDATE, DELETE, TRUNCATE ON audit.audit_log FROM PUBLIC, dc_app_rw, dc_dba, dc_migrator;

-- 2. Триггер-страж: блокирует изменение даже при ошибке в правах
CREATE OR REPLACE FUNCTION audit.fn_append_only() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'audit.audit_log — журнал только для добавления (%)', TG_OP;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_append_only
  BEFORE UPDATE OR DELETE OR TRUNCATE ON audit.audit_log
  FOR EACH STATEMENT EXECUTE FUNCTION audit.fn_append_only();

-- 3. Цепочка хешей: подмена строки задним числом ломает цепь
ALTER TABLE audit.audit_log ADD COLUMN prev_hash bytea, ADD COLUMN row_hash bytea;
-- row_hash = sha256(prev_hash || actor_id || action || object || before || after || created_at)
```

Ежесуточная задача `dba.verify_audit_chain()` проверяет целостность цепочки и поднимает алерт при расхождении. На защите это демонстрируется так: вручную меняем строку через break-glass → проверка падает → показываем отчёт.

Отдельно — аудит DDL через `pgaudit` (`pgaudit.log = 'ddl, role'`), чтобы любые `CREATE/ALTER/DROP/GRANT` самого АБД тоже попадали в журнал, который уходит в отдельный лог-приёмник вне этой БД.

---

## 4. Функциональные блоки АБД (это и есть «вся логика роли»)

### 4.1 Управление ролями и привилегиями

**Что делает:** заводит роли СУБД, выдаёт/отзывает привилегии, ведёт реестр «кто к чему имеет доступ», проводит регулярную ревизию (access review раз в квартал).

**Инструмент — вьюха эффективных прав, а не догадки:**

```sql
CREATE OR REPLACE VIEW dba.v_effective_privileges AS
SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee NOT IN ('postgres','PUBLIC')
ORDER BY grantee, table_schema, table_name;

CREATE OR REPLACE VIEW dba.v_role_members AS
SELECT r.rolname AS role, m.rolname AS member, am.admin_option
FROM pg_auth_members am
JOIN pg_roles r ON r.oid = am.roleid
JOIN pg_roles m ON m.oid = am.member;
```

**Контрольные проверки (запускать в CI):**
- ни у одной прикладной роли нет `SUPERUSER`, `CREATEROLE`, `BYPASSRLS`;
- `dc_app_rw` не имеет `DELETE` на `app.*`;
- `dc_dba` не имеет `SELECT` на `app.applications`, `app.qualification_scores`, `app.stage_results`;
- `PUBLIC` не имеет прав ни на одной схеме.

Эти четыре проверки — готовые тест-кейсы для раздела «Безопасность» в п.11 ТЗ.

### 4.2 Резервное копирование и восстановление

**Регламент:**

| Тип | Расписание | Инструмент | Хранение | Куда |
|---|---|---|---|---|
| Полный физический | ежедневно 03:00 | `pg_basebackup -Ft -z` | 30 дней | отдельный том + off-site |
| WAL (непрерывный) | постоянно, `archive_timeout=300s` | `archive_command` → MinIO | 14 дней | объектное хранилище |
| Логический дамп | ежедневно 04:30 | `pg_dump -Fc --schema=app,ref,audit` | 30 дней | для точечного восстановления таблиц |
| Дамп только схемы | при каждой миграции | `pg_dump -s` | бессрочно, в git | сравнение версий схемы |

**Проверка восстановления — обязательна и автоматизирована.** Раз в неделю `pg_cron` поднимает копию в отдельный контейнер, восстанавливает последний бэкап и прогоняет smoke-тест:
```sql
SELECT count(*) FROM app.stage_results;                -- не ноль
SELECT dba.verify_audit_chain();                       -- цепочка цела
SELECT max(created_at) FROM audit.audit_log;           -- свежесть
```
Результат пишется в `dba.restore_drills` — таблицу учений. **Бэкап, который никогда не восстанавливали, бэкапом не является** — это тезис для защиты.

**PITR-сценарий для демонстрации инцидента (п.10 ТЗ):**
```bash
# 1. Инцидент: организатор ошибочно пересчитал результаты этапа в 14:32
# 2. Находим точку в аудите
psql -c "SELECT created_at, actor_id, action FROM audit.audit_log
         WHERE object_type='stage' AND object_id=17 ORDER BY created_at DESC LIMIT 5;"
# 3. Восстанавливаем во ВРЕМЕННЫЙ инстанс на момент до инцидента
restore_command = 'cp /wal/%f %p'
recovery_target_time = '2026-05-14 14:31:00+03'
recovery_target_action = 'promote'
# 4. Выгружаем только пострадавшие таблицы и переносим в боевую БД в одной транзакции
pg_dump -t app.stage_results -t app.championship_standings --data-only ...
# 5. Фиксируем в audit.audit_log запись о восстановлении с ссылкой на инцидент
```
Принципиальный момент: **восстанавливаем не всю БД целиком**, иначе потеряем данные, созданные после инцидента. Точечный перенос таблиц — правильный ответ, и его ждут на защите.

### 4.3 Мониторинг и производительность

Набор вьюх в схеме `dba`, которые выводятся в панель АБД:

```sql
-- Топ тяжёлых запросов
CREATE VIEW dba.v_slow_queries AS
SELECT round(total_exec_time)::bigint AS total_ms,
       calls,
       round(mean_exec_time)::numeric(10,2) AS mean_ms,
       round(100*shared_blks_hit/nullif(shared_blks_hit+shared_blks_read,0),1) AS hit_pct,
       left(query, 200) AS query
FROM pg_stat_statements
ORDER BY total_exec_time DESC LIMIT 50;

-- Неиспользуемые индексы (кандидаты на удаление)
CREATE VIEW dba.v_unused_indexes AS
SELECT schemaname, relname, indexrelname, idx_scan,
       pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE idx_scan < 50 AND schemaname IN ('app','audit','ref')
ORDER BY pg_relation_size(indexrelid) DESC;

-- Раздутие таблиц
CREATE VIEW dba.v_table_bloat AS
SELECT relname, n_live_tup, n_dead_tup,
       round(100.0*n_dead_tup/nullif(n_live_tup+n_dead_tup,0),1) AS dead_pct,
       last_autovacuum, last_autoanalyze
FROM pg_stat_user_tables
WHERE n_dead_tup > 10000
ORDER BY dead_pct DESC;

-- Блокировки
CREATE VIEW dba.v_blocking AS
SELECT bl.pid AS blocked_pid, ba.usename AS blocked_user, left(ba.query,120) AS blocked_query,
       kl.pid AS blocking_pid, ka.usename AS blocking_user, left(ka.query,120) AS blocking_query,
       now() - ba.query_start AS waiting_for
FROM pg_locks bl
JOIN pg_stat_activity ba ON ba.pid = bl.pid
JOIN pg_locks kl ON kl.transactionid = bl.transactionid AND kl.pid <> bl.pid
JOIN pg_stat_activity ka ON ka.pid = kl.pid
WHERE NOT bl.granted;
```

**Пороговые значения (алерты):** cache hit ratio < 95 %, лаг реплики > 30 с, `dead_pct` > 20 %, свободного места на томе < 20 %, соединений > 80 % от `max_connections`, есть транзакция в `idle in transaction` дольше 5 мин, `verify_audit_chain()` вернула ошибку.

**Тюнинг под нагрузку из ТЗ (100k+ записей, импорт 10k строк):**
```
shared_buffers = 25% RAM
effective_cache_size = 65% RAM
work_mem = 32MB              # осторожно: умножается на число соединений и сортировок
maintenance_work_mem = 512MB # ускоряет CREATE INDEX и VACUUM
random_page_cost = 1.1       # SSD
max_wal_size = 4GB           # чтобы импорт не вызывал постоянные чекпоинты
checkpoint_completion_target = 0.9
default_statistics_target = 200  # для таблиц с перекошенным распределением (заявки по этапам)
```
Каждое значение в ПЗ должно сопровождаться замером «до/после» — это и есть доказательная часть п.10.

**Лимиты по ролям — ограничение длительности отчётных запросов:**
```sql
ALTER ROLE dc_reports SET statement_timeout = '30s';
ALTER ROLE dc_app_rw     SET statement_timeout = '15s';
ALTER ROLE dc_app_rw     SET idle_in_transaction_session_timeout = '60s';
ALTER ROLE dc_migrator   SET lock_timeout = '5s';   -- миграция не вешает боевую систему
```

### 4.4 Обслуживание и партиционирование

`audit.audit_log` растёт быстрее всего — он партиционируется по месяцам:

```sql
CREATE TABLE audit.audit_log (
  id bigserial, actor_id bigint, action text, object_type text, object_id bigint,
  before jsonb, after jsonb, reason text, ip inet, user_agent text,
  created_at timestamptz NOT NULL DEFAULT now(),
  prev_hash bytea, row_hash bytea
) PARTITION BY RANGE (created_at);

-- Автосоздание партиции на следующий месяц
CREATE OR REPLACE FUNCTION dba.ensure_audit_partition(p_month date DEFAULT date_trunc('month', now() + interval '1 month')::date)
RETURNS void AS $$
DECLARE part_name text := 'audit_log_' || to_char(p_month,'YYYY_MM');
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = part_name) THEN
    EXECUTE format('CREATE TABLE audit.%I PARTITION OF audit.audit_log FOR VALUES FROM (%L) TO (%L)',
                   part_name, p_month, p_month + interval '1 month');
    EXECUTE format('GRANT INSERT ON audit.%I TO dc_app_rw', part_name);
  END IF;
END $$ LANGUAGE plpgsql;
```

**Расписание `pg_cron`:**

| Задание | Расписание | Действие |
|---|---|---|
| `ensure_audit_partition` | 1-го числа 00:10 | создать партицию на следующий месяц |
| `archive_old_partitions` | 1-го числа 01:00 | партиции старше 12 мес → `DETACH` → дамп в `archive` → удалить |
| `refresh_materialized` | каждые 5 мин | `REFRESH MATERIALIZED VIEW CONCURRENTLY report.mv_judge_workload` |
| `verify_audit_chain` | ежедневно 05:00 | проверка цепочки хешей |
| `collect_db_metrics` | каждые 5 мин | снимок метрик в `dba.metrics_history` для графиков |
| `vacuum_analyze_hot` | ежедневно 04:00 | `VACUUM (ANALYZE)` по таблицам из `v_table_bloat` |
| `reindex_weekly` | воскресенье 02:00 | `REINDEX INDEX CONCURRENTLY` по фрагментированным индексам |
| `restore_drill` | воскресенье 06:00 | учебное восстановление + smoke-тест |

Все задания логируются в `dba.maintenance_jobs` (старт, финиш, статус, сообщение) и видны в панели АБД.

### 4.5 Миграции и управление изменениями схемы

Правила, которые АБД обязан обеспечивать:

1. DDL выполняет **только** роль `migrator`, только через версионированные миграции в git. Ручные `ALTER TABLE` в консоли запрещены и ловятся `pgaudit`.
2. Каждая миграция имеет откат (`down`) и проверяется на копии боевой БД перед применением.
3. Индексы создаются `CREATE INDEX CONCURRENTLY` (вне транзакции), чтобы не блокировать реестр заявок.
4. `ALTER TABLE ... ADD COLUMN NOT NULL DEFAULT` — безопасно с PG 11+, но `ADD CONSTRAINT` делается в два шага: `NOT VALID`, затем `VALIDATE CONSTRAINT`.
5. `lock_timeout = 5s` — если миграция не может взять блокировку, она падает, а не вешает соревнование в день этапа.
6. Окно миграций: не в дни этапов. Таблица `dba.change_windows` + проверка в CI.
7. После каждой миграции — `pg_dump -s` в git для diff-а версий схемы.

### 4.6 Подключения, сеть, шифрование

```
# pg_hba.conf — никаких trust и никакого md5
hostssl driftcontrol app_service      10.0.1.0/24  scram-sha-256
hostssl driftcontrol report_service   10.0.2.0/24  scram-sha-256
hostssl driftcontrol dba_ivanov       10.0.9.5/32  scram-sha-256
hostssl replication  repl_user        10.0.1.20/32 scram-sha-256
host    all          all              0.0.0.0/0    reject
```

- `password_encryption = scram-sha-256`, `ssl = on`, сертификаты обновляются по регламенту.
- Пароли сервисных ролей — в секрет-хранилище, ротация раз в 90 дней, скрипт ротации у АБД.
- PgBouncer в режиме `transaction` перед API; **важно:** при `transaction`-пуле нельзя полагаться на сессионные `SET`, поэтому контекст RLS выставляется через `set_config(..., true)` внутри транзакции (см. §2.5).
- `max_connections = 200`, лимиты по ролям (`CONNECTION LIMIT`) — чтобы отчёты тяжёлые отчёты не заняли пул приложения.

### 4.7 Репликация и доступность

- Одна синхронная standby-реплика (`synchronous_commit = on`, `synchronous_standby_names`) — защита от потери подтверждённых транзакций при отказе основного узла.
- Отдельная асинхронная реплика для отчётов: `report_service` ходит только туда, тяжёлые отчётные запросы не мешают приёму заявок в день этапа.
- Мониторинг лага: `pg_stat_replication.replay_lag`, алерт > 30 с.
- Процедура failover описана как runbook с проверенным временем переключения (целевой RTO).

**Целевые показатели, которые нужно назвать и обосновать:**

| Показатель | Значение | Чем обеспечивается |
|---|---|---|
| RPO (допустимая потеря данных) | 0 для подтверждённых транзакций, ≤ 5 мин при полной потере узла | синхронная реплика + WAL-архив каждые 5 мин |
| RTO (время восстановления) | ≤ 15 мин при отказе узла, ≤ 60 мин при восстановлении из бэкапа | горячая реплика, отработанный runbook |
| Глубина PITR | 14 дней | retention WAL |
| Хранение аудита | 12 мес «горячих» + 3 года в архиве | партиционирование + detach |

### 4.8 Реакция на инциденты (runbook)

Каждый пункт — готовая страница в приложении к ПЗ:

| Инцидент | Диагностика | Действие |
|---|---|---|
| Реестр заявок «тормозит» | `dba.v_slow_queries`, `EXPLAIN (ANALYZE, BUFFERS)` | добавить/поправить индекс `CONCURRENTLY`, проверить `ANALYZE` |
| Зависла блокировка в день этапа | `dba.v_blocking` | `pg_cancel_backend()`, при отказе `pg_terminate_backend()`, разбор причины |
| Кончается место на диске | `pg_database_size`, размер `pg_wal` | проверить, не встал ли `archive_command`, почистить архив по retention |
| Таблица раздулась | `dba.v_table_bloat` | `VACUUM (ANALYZE)`, при сильном раздутии `pg_repack` |
| Ошибочное массовое изменение данных | `audit.audit_log` → найти `before`-снимок | точечный откат по снимкам аудита или PITR во временный инстанс |
| Подозрение на утечку ПДн | `audit.audit_log`, `login_log`, логи `pgaudit` | отзыв прав, ротация паролей, отчёт по доступам |
| Цепочка аудита не сходится | `dba.verify_audit_chain()` | заморозить, снять образ, расследование, отчёт руководству |

---

## 5. Интерфейс АБД (раздел `/dba` в приложении)

АБД получает не «админку со всеми кнопками», а **панель наблюдения и обслуживания**. Произвольного SQL из UI нет — только заранее описанные операции, каждая с подтверждением и записью в аудит.

| Экран | Содержимое |
|---|---|
| **Здоровье БД** | Размер БД и топ-10 таблиц, cache hit ratio, активные соединения по ролям, лаг реплики, статус autovacuum, графики за 24 ч / 7 дн (из `dba.metrics_history`), светофор по всем порогам |
| **Резервные копии** | Список копий (тип, время, размер, контрольная сумма, статус проверки), кнопка «Создать сейчас», журнал учений восстановления, визард PITR с выбором точки времени и обязательным полем «Причина» |
| **Обслуживание** | Список заданий `pg_cron` с последним результатом, ручной запуск `VACUUM`/`ANALYZE`/`REINDEX` по выбранной таблице (с предупреждением о блокировках), управление партициями аудита |
| **Производительность** | Медленные запросы (`pg_stat_statements`) с кнопкой «Показать план» (`EXPLAIN` без `ANALYZE` на боевой), неиспользуемые индексы, раздутие таблиц, блокировки в реальном времени |
| **Сессии** | Активные подключения: роль, IP, длительность, запрос; кнопки Cancel / Terminate с обязательной причиной |
| **Роли и привилегии** | Дерево ролей и членств, матрица эффективных прав (`dba.v_effective_privileges`), результаты автопроверок безопасности (4 проверки из §4.1), журнал `GRANT`/`REVOKE` |
| **Аудит и DDL** | Просмотр `audit.audit_log` с фильтрами (без возможности редактирования — UI это явно показывает), журнал DDL, результат последней проверки цепочки хешей, экспорт CSV с маскированием |
| **Аварийный доступ** | Заявки break-glass: создание, подтверждение вторым лицом, активные сессии с обратным отсчётом, полный журнал команд по завершении |
| **Схема и миграции** | Текущая версия схемы, история миграций, diff схемы между версиями, окна изменений |

**UX-акценты для этой панели:**
- Светофорная индикация вместо голых цифр: АБД должен за 3 секунды понять, всё ли в порядке.
- Любая потенциально блокирующая операция (`REINDEX`, `VACUUM FULL`, terminate) — модалка с оценкой воздействия: «Таблица будет заблокирована ориентировочно на 40 с. Сейчас идёт этап "Москва, 5 этап". Продолжить?»
- Панель доступна и с планшета (АБД дежурит в день этапа), критичные кнопки — не мельче 44 px.
- Тёмная тема по умолчанию: мониторинговые экраны смотрят подолгу.

---

## 6. Обновлённая матрица ролей

| Объект / Действие | АБД | Главный организатор | Организатор | Судья | Пилот | Гость |
|---|---|---|---|---|---|---|
| Роли/привилегии СУБД, схема, миграции | ✔ | — | — | — | — | — |
| Справочники | — | ✔ | — | — | — | — |
| Этапы и расписание | — | закрытие | создание, изменение, публикация | назначенные | опубликованные | опубликованные |
| Заявки и допуск | — | чтение | решения о допуске | назначенные заявки | только свои | — |
| Оценки | — | корректировка с причиной | — | только назначенные заезды | только свои итоги | опубликованные |
| Фиксация и пересчёт результатов | — | ✔ | — | — | — | опубликованные итоги |
| Просмотр бизнес-данных | **нет бизнес-строк** | по полномочиям | по полномочиям | только назначенные | только свои данные | только публикации |
| Аудит: чтение | технический | бизнес | — | — | — | — |
| Аудит: изменение или удаление | **невозможно** | — | — | — | — | — |
| Бэкап/restore, мониторинг, обслуживание | ✔ | — | — | — | — | — |
| Break-glass | запрос и согласование | согласование | — | — | — | — |

Прикладной системы ролей ровно шесть, отдельной роли аналитика нет. Роль `dc_reports` является технической PostgreSQL-ролью служебного сервиса отчётности, а не ролью пользователя сайта.

Две ячейки, которые нужно уметь защитить на вопрос комиссии:
1. «АБД не видит бизнес-данные» — да, он видит структуру, размеры, планы запросов и агрегаты, но не значения оценок конкретного пилота. Если нужно — через break-glass с протоколом.
2. «Аудит не может изменить никто» — включая АБД, потому что права отозваны, триггер блокирует, а цепочка хешей выявляет подмену на уровне файлов.

---

## 7. Что демонстрировать на защите

1. Попытка `app_service` выполнить `DROP TABLE app.applications` → отказ по правам.
2. Попытка `dc_dba` прочитать `app.qualification_scores` → отказ (разделение обязанностей).
3. Попытка `dc_app_rw` выполнить `DELETE FROM audit.audit_log` → отказ на двух уровнях.
4. Пилот через API пытается получить чужую заявку → блокируется и приложением, и RLS (второе показать, временно отключив первое).
5. Служба отчётности выполняет `SELECT` из `report.v_drivers` → телефоны и email маскированы.
6. Медленный запрос → `EXPLAIN` → добавление индекса `CONCURRENTLY` → повторный замер (показать цифры).
7. Инцидент: удаление результатов этапа → поиск в аудите → PITR во временный инстанс → точечное восстановление двух таблиц → сверка.
8. Подмена строки аудита через break-glass → `verify_audit_chain()` падает → отчёт.
9. Импорт 10k заявок с ошибкой в последней строке → полный откат, в БД ноль новых записей.
10. Отключение основного узла → переключение на реплику → замер фактического RTO.

---

## 8. Промпт для генерации (добавляется к мастер-промпту B0)

```
ВАЖНОЕ УТОЧНЕНИЕ РОЛЕВОЙ МОДЕЛИ DriftControl.
Роли «Администратор системы» / суперпользователя в системе НЕТ. Вместо неё:
- «Главный организатор» — бизнес-контур: пользователи приложения, роли приложения, справочники,
  корректировка результатов, закрытие этапа. Прямого доступа к СУБД не имеет.
- «Администратор базы данных (АБД)» — инфраструктурный контур: роли и привилегии СУБД, схема,
  миграции, бэкап/restore, мониторинг, обслуживание, партиционирование, репликация.
  АБД НЕ ИМЕЕТ прав SELECT/INSERT/UPDATE/DELETE на бизнес-таблицы схемы app и не может изменять аудит.

Реализуй следующее:

1) СХЕМЫ: app (бизнес), ref (справочники), audit (журналы, append-only),
   report (витрины с маскированием ПДн), staging (импорт), archive (отсоединённые партиции),
   dba (служебные функции и вьюхи мониторинга).

2) РОЛИ СУБД (групповые NOLOGIN + пользователи LOGIN):
   dc_app_rw, dc_app_ro, dc_reports, dc_migrator, dc_backup, dc_auditor, dc_monitor,
   dc_dba, dc_breakglass. Владелец всех объектов — dc_migrator, приложение DDL выполнять не может.
   REVOKE ALL FROM PUBLIC. dc_app_rw без DELETE на app.* (только архивирование).
   ALTER DEFAULT PRIVILEGES для будущих объектов.
   Лимиты по ролям: statement_timeout, idle_in_transaction_session_timeout, CONNECTION LIMIT, lock_timeout.

3) ЗАЩИТА АУДИТА: REVOKE UPDATE/DELETE/TRUNCATE у всех включая dc_dba; BEFORE-триггер append-only;
   цепочка хешей prev_hash/row_hash; функция dba.verify_audit_chain();
   партиционирование audit.audit_log по месяцам с автосозданием партиций;
   pgaudit для DDL и ролевых операций.

4) RLS как второй рубеж на app.applications, app.qualification_scores, app.cars:
   политики по current_setting('app.role'/'app.user_id'/'app.driver_id', true);
   приложение выставляет контекст через set_config(..., true) внутри транзакции (совместимо с pgbouncer).

5) МАСКИРОВАНИЕ: функции dba.mask_phone/mask_email/mask_license (IMMUTABLE),
   вьюхи схемы report с security_barrier, используются в аудите, экспортах и отчётах службы отчётности.

6) МОНИТОРИНГ: вьюхи dba.v_slow_queries, v_unused_indexes, v_table_bloat, v_blocking,
   v_effective_privileges, v_role_members, v_replication_lag;
   таблица dba.metrics_history + задание сбора метрик каждые 5 минут.

7) ОБСЛУЖИВАНИЕ через pg_cron: создание партиций, архивация старых, REFRESH MATERIALIZED
   CONCURRENTLY, verify_audit_chain, vacuum/analyze, reindex concurrently, еженедельные
   учения восстановления с записью в dba.restore_drills и dba.maintenance_jobs.

8) BREAK-GLASS: таблица emergency_access_requests (инициатор, подтверждающий, причина, срок);
   активация требует двух разных лиц; ALTER ROLE dc_breakglass LOGIN VALID UNTIL now()+1h;
   полный pgaudit-лог всех команд; автоматический NOLOGIN по истечении срока; отчёт.

9) БЭКАПЫ: скрипты pg_basebackup + WAL-архивирование (archive_command в MinIO),
   pg_dump -Fc, pg_dump -s в git при каждой миграции; retention 30/14 дней;
   скрипт PITR restore.sh с recovery_target_time и точечным переносом отдельных таблиц
   (НЕ восстановление всей БД поверх боевой); smoke-тест после восстановления.

10) ПАНЕЛЬ АБД apps/web/src/pages/dba/*: экраны «Здоровье БД», «Резервные копии»,
    «Обслуживание», «Производительность», «Сессии», «Роли и привилегии», «Аудит и DDL»,
    «Аварийный доступ», «Схема и миграции». Произвольного SQL из UI нет — только
    предопределённые операции с подтверждением, оценкой воздействия и записью в аудит.
    Тёмная тема по умолчанию, адаптив до планшета, светофорная индикация порогов.

11) ТЕСТЫ БЕЗОПАСНОСТИ (обязательны, каждый — отдельный тест-кейс):
    app_service не может DROP/ALTER; dc_dba не может SELECT из app.qualification_scores;
    никто не может UPDATE/DELETE в audit.audit_log; PUBLIC не имеет прав;
    ни одна прикладная роль не имеет SUPERUSER/CREATEROLE/BYPASSRLS;
    пилот не получает чужую заявку при отключённой проверке в приложении (срабатывает RLS);
    служба отчётности получает только маскированные ПДн; подмена строки аудита ломает verify_audit_chain().

Начни с SQL-файла ролей и привилегий (00_roles_privileges.sql) с комментариями,
объясняющими каждое решение, затем перейди к защите аудита.
```

---

## 9. Что поправить в пояснительной записке

- В разделе «Роли и ответственность» — заменить «Администратор системы» на две роли, добавить обоснование разделения обязанностей со ссылкой на принцип наименьших привилегий.
- Добавить подраздел «Физическая модель доступа»: схемы, роли СУБД, матрица привилегий, `pg_hba.conf`.
- Добавить подраздел «Регламент резервного копирования и восстановления» с RPO/RTO и журналом учений.
- Добавить подраздел «Регламент обслуживания БД» с таблицей заданий `pg_cron`.
- Добавить «Runbook по инцидентам» в приложения.
- В разделе тестирования — вынести проверки привилегий и RLS в отдельный тест-пакет «Безопасность СУБД».
- В глоссарий: принцип наименьших привилегий, разделение обязанностей, break-glass, PITR, RPO/RTO, append-only журнал.
