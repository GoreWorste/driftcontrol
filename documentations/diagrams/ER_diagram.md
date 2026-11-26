# ER-модели базы данных DriftControl

Модель подготовлена в двух уровнях: логическая отражает сущности и связи предметной области, физическая показывает таблицы PostgreSQL, их поля, типы и ключи.

## Логическая модель

![Логическая ER-модель](../../delivery/assets/er-logical.png)

Исходник: [ER_logical.mmd](ER_logical.mmd).

## Физическая модель

На диаграмме представлены все таблицы PostgreSQL, физические имена столбцов, типы данных, ключи и связи.

![Полная физическая ER-модель](../../delivery/assets/er-physical.png)

Полный исходник: [ER_physical.mmd](ER_physical.mmd); схема таблиц приложения: [schema.prisma](../../packages/db/prisma/schema.prisma).
