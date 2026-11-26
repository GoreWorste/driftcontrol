# Приложение В. CRUD и REST API

Базовый URL (dev): `http://localhost:3001`  
Через фронт: `http://localhost:5173/api/...`

## В.1. Аутентификация

| Метод | Путь | Описание |
|-------|------|----------|
| POST | /auth/register | Регистрация (пилот) |
| POST | /auth/login | Вход, JWT |
| GET | /auth/me | Текущий пользователь |
| POST | /auth/logout | Выход |

## В.2. Реестры (Read)

| Метод | Путь | CRUD |
|-------|------|------|
| GET | /championships | List championships |
| GET | /championships/:id/standings | Read standings |
| GET | /stages | List stages |
| GET | /stages/:id | Read stage + stats |
| GET | /applications | List applications |
| GET | /teams | Teams, 1:1 coaches and M:N members (business staff) |
| GET | /dictionaries | Car classes and application statuses (chief organizer) |
| POST/PATCH | /dictionaries/car-classes | Create, rename or disable a car class (chief organizer) |
| GET | /audit | List audit (по правам) |

## В.3. Личный кабинет /me

| Метод | Путь | Операция |
|-------|------|----------|
| GET | /me/cabinet | Сводка по роли |
| GET/PATCH | /me/profile | Read/Update профиль |
| PUT | /me/settings | Update настройки |
| PATCH | /me/driver | Update данные пилота |
| GET | /me/cars | Read автомобили |
| GET | /me/applications | Read заявки |
| GET | /me/results | Read результаты |

## В.4. Дашборд и АБД

| Метод | Путь | Роль |
|-------|------|------|
| GET | /dashboard/stats | Авторизованный |
| GET | /dba/health | DBA |
| GET/POST | /dba/backups | DBA |
| GET | /dba/maintenance | DBA |
| GET | /dba/performance | DBA |
| GET | /dba/privileges | DBA |
| GET/POST | /dba/emergency | DBA |

## В.5. Соответствие «CRUD → таблицы»

| API | Таблицы Prisma |
|-----|----------------|
| auth.register | users, user_roles, drivers, user_settings |
| championships | championships, stages, championship_standings |
| applications | applications + join drivers, stages |
| me.profile | users, drivers |
| audit | audit_log |

Реализация: `apps/api/src/**/*.service.ts`.
