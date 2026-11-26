# DriftControl — документация курсового проекта

Папка содержит материалы по **неделям 1–10**, ER-схемы, итоговый текст ПЗ и матрицу требований. Этапные материалы недель 1–5 сохранены; актуальные ограничения и результаты отражены в итоговом документе.

- [Пояснительная записка Word](../delivery/Poyasnitelnaya_zapiska_DriftControl.docx)
- [Итоговый текст ПЗ](pz/04_Itogovaya_zapiska.md)
- [Матрица требований](requirements-matrix.md)
- [Запуск и сценарий защиты](../delivery/START_HERE.md)

**Предметная область:** информационная система учёта дрифт-соревнований с **центром на администрировании PostgreSQL** (роль АБД).

## Структура

| Путь | Содержание |
|------|------------|
| [nedeli/](nedeli/) | Отчёты по неделям 1–5 (что сделано, результаты, ссылки) |
| [pz/](pz/) | Главы ПЗ: общая часть, специальная часть, механизмы защиты |
| [diagrams/](diagrams/) | ER-диаграмма, структурная схема БД (Mermaid) |
| [appendices/](appendices/) | Листинги SQL, описание тестовых данных, CRUD API |

## Связь с кодом

| Артефакт | В репозитории |
|----------|----------------|
| Таблицы, связи, ограничения | `packages/db/prisma/schema.prisma`, миграция `20250915000000_init` |
| Представления, функции, триггеры | миграция `20251019000000_server_logic` |
| Роли СУБД, маскирование ПДн | `packages/db/sql/00_roles_privileges.sql` |
| Тестовые данные | `packages/db/prisma/seed-coursework.ts` (`pnpm db:seed`) |
| CRUD REST API | `apps/api/src/*` (NestJS + Prisma) |
| Панель АБД | `apps/web/src/pages/dba/*`, API `/dba/*` |

## Применение миграций и seed

```bash
pnpm db:generate
pnpm db:migrate
pnpm db:seed
```

Дополнительно (роли PostgreSQL, схемы `dba`/`audit`):

```bash
psql "%DATABASE_URL%" -f packages/db/sql/00_roles_privileges.sql
```

## Вариант темы КП

- `docs/DriftControl_Вариант_темы_КП.md`
- `DriftControl_Администратор_БД.md` — детальная роль АБД

## Сборка Word (опционально)

```bash
python scripts/build-kp-docx.py
```
