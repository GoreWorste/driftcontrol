# Журнал выполнения работ (недели 1–5)

**Проект:** DriftControl  
**Акцент КП:** управление базой данных PostgreSQL (роль АБД)

| Неделя | Тема | Отчёт | Ключевые артефакты |
|--------|------|-------|-------------------|
| 1 | Постановка задачи | [nedeli/Nedelya_01_Postanovka.md](nedeli/Nedelya_01_Postanovka.md) | [pz/01_Obschaya_chast.md](pz/01_Obschaya_chast.md) |
| 2 | Проектирование БД | [nedeli/Nedelya_02_Proektirovanie_BD.md](nedeli/Nedelya_02_Proektirovanie_BD.md) | [diagrams/ER_diagram.md](diagrams/ER_diagram.md), [pz/02_Specialnaya_chast_proektirovanie.md](pz/02_Specialnaya_chast_proektirovanie.md) |
| 3 | Реализация БД | [nedeli/Nedelya_03_Realizaciya_BD.md](nedeli/Nedelya_03_Realizaciya_BD.md) | миграция `init`, [diagrams/Strukturnaya_shema_BD.md](diagrams/Strukturnaya_shema_BD.md), seed |
| 4 | Серверная логика (база) | [nedeli/Nedelya_04_Servernaya_logika.md](nedeli/Nedelya_04_Servernaya_logika.md) | VIEW, функции, [appendices/C_CRUD_API.md](appendices/C_CRUD_API.md) |
| 5 | Защита и расширенная логика | [nedeli/Nedelya_05_Zashita.md](nedeli/Nedelya_05_Zashita.md) | триггеры, транзакции, [pz/03_Mekhanizmy_zashity.md](pz/03_Mekhanizmy_zashity.md) |

## Сводка по требованиям учебного плана

- [x] Предметная область выбрана и обоснована  
- [x] Цели, задачи, входы/выходы  
- [x] ER-диаграмма, связи 1:1 / 1:M / M:M  
- [x] Нормализация до 3НФ  
- [x] Таблицы, FK, UNIQUE, seed  
- [x] CRUD (API + SQL)  
- [x] ≥4 представления  
- [x] ≥3 функции/процедуры и ≥3 триггера  
- [x] Транзакции и откат при ошибке  
- [x] Начата глава «Механизмы защиты»  

## Что сделать перед защитой

1. `pnpm db:migrate` — применить `20251019000000_server_logic`
2. Вставить ФИО и группу в отчёты недель
3. Экспортировать ER-диаграмму в PNG из Mermaid Live
4. При необходимости: `psql ... -f packages/db/sql/00_roles_privileges.sql`

## Единый каталог

Все материалы: папка **`documentations/`** в корне репозитория.
