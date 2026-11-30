"""Схемы и графики для пояснительной записки DriftControl (matplotlib, без внешних сервисов)."""
import json
import subprocess
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Ellipse, FancyArrowPatch

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "delivery" / "assets"
OUT.mkdir(parents=True, exist_ok=True)
plt.rcParams["font.family"] = "Arial"

BLUE, GREEN, ORANGE, GREY, RED, PURPLE = "#dbe8f6", "#dff2e1", "#fde9d4", "#eeeeee", "#f9dcdc", "#ebe1f5"


SCALE = 0.62  # схема уменьшается до ширины страницы ~15.5 см, поэтому холст меньше координатной сетки


def canvas(w, h, title=None):
    fig, ax = plt.subplots(figsize=(w * SCALE, h * SCALE))
    ax.set_xlim(0, w * 10)
    ax.set_ylim(0, h * 10)
    ax.axis("off")
    if title:
        ax.set_title(title, fontsize=14, fontweight="bold", pad=8)
    return fig, ax


def box(ax, x, y, w, h, title, lines=(), color=BLUE, title_size=9.5, size=8, edge="#33475b"):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.4,rounding_size=1.2",
                                fc=color, ec=edge, lw=1.3))
    if lines:
        ax.text(x + w / 2, y + h - 2.2, title, ha="center", va="top", fontsize=title_size, fontweight="bold")
        ax.text(x + w / 2, y + h - 6.2, "\n".join(lines), ha="center", va="top", fontsize=size, linespacing=1.35)
    else:
        ax.text(x + w / 2, y + h / 2, title, ha="center", va="center", fontsize=title_size, fontweight="bold", wrap=True)
    return (x, y, w, h)


def anchor(b, side):
    x, y, w, h = b
    return {"l": (x, y + h / 2), "r": (x + w, y + h / 2), "t": (x + w / 2, y + h), "b": (x + w / 2, y)}[side]


def arrow(ax, p1, p2, label=None, both=False, style="-", color="#33475b", rad=0.0, lpos=0.5, loff=(0, 1.4)):
    ax.add_patch(FancyArrowPatch(p1, p2, arrowstyle="<|-|>" if both else "-|>", mutation_scale=13,
                                 lw=1.2, color=color, linestyle=style, connectionstyle=f"arc3,rad={rad}"))
    if label:
        mx, my = p1[0] + (p2[0] - p1[0]) * lpos + loff[0], p1[1] + (p2[1] - p1[1]) * lpos + loff[1]
        ax.text(mx, my, label, ha="center", va="bottom", fontsize=8, color="#1f2d3a",
                bbox=dict(fc="white", ec="none", pad=0.6))


def save(fig, name):
    fig.tight_layout()
    fig.savefig(OUT / f"{name}.png", dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    print("ok", name)


def architecture():
    fig, ax = canvas(14, 8.4, "Архитектура программного комплекса DriftControl")
    web = box(ax, 1, 58, 36, 20, "Веб-клиент (React, Vite)", ["SPA, :5173", "Формы, кабинеты ролей", "Графики Recharts", "Скрытие кнопок — только UX"], GREEN)
    api = box(ax, 50, 52, 36, 30, "Ядро API (NestJS 10), :3001", ["JWT (15 мин), Argon2id-пароли", "JwtAuthGuard → PermissionsGuard", "Zod/DTO-валидация, фильтр ошибок", "Модули: auth, stages, applications,", "judging, imports, dba, audit, me", "Prisma ORM (логин dc_app_login)"], BLUE)
    rep = box(ax, 100, 58, 38, 20, "Сервис отчётов, :3002", ["Отдельный процесс Node.js", "Служебный Bearer-токен", "только агрегат-представление", "логин dc_analyst_login"], ORANGE)
    pg = box(ax, 50, 10, 36, 30, "PostgreSQL 17 (Docker), :5434", ["31 таблица, 5 представлений", "13 функций и процедур, 5 триггеров", "RLS: applications, scores", "audit_log только на добавление", "роли dc_app_rw, dc_dba, dc_migrator,", "dc_analyst_ro, dc_backup"], PURPLE)
    bk = box(ax, 1, 14, 36, 22, "Резервное копирование", ["pg_dump -Fc + SHA-256", "restore-test в отдельную БД", "логин dc_backup_login", "планировщик backup-scheduler"], GREY)
    adm = box(ax, 100, 14, 38, 22, "Adminer (Docker), :8080", ["Администрирование и просмотр", "схемы для АБД", "только localhost"], GREY)
    arrow(ax, anchor(web, "r"), anchor(api, "l"), "JSON + JWT", both=True)
    arrow(ax, anchor(api, "r"), anchor(rep, "l"), "/summary\n+ токен", both=True)
    arrow(ax, anchor(api, "b"), anchor(pg, "t"), "SQL (Prisma), транзакции", both=True, loff=(13, 0))
    arrow(ax, anchor(rep, "b"), (86, 34), "READ ONLY", rad=-0.2)
    arrow(ax, anchor(bk, "r"), (50, 22), "pg_dump / pg_restore", both=True)
    arrow(ax, anchor(adm, "l"), (86, 22), "SQL", both=True)
    save(fig, "diag_architecture")


def idef0():
    fig, ax = canvas(13, 7, "Контекстная диаграмма IDEF0 (A-0): «Организовать дрифт-соревнование»")
    a0 = box(ax, 42, 22, 46, 26, "A-0\nВести учёт соревнований\nи защищённую БД DriftControl", color=BLUE, title_size=12)
    for i, t in enumerate(["Заявки пилотов (форма, CSV)", "Сведения о пилотах и авто", "Оценки судей", "Справочники трасс и классов"]):
        y = 44 - i * 6
        arrow(ax, (4, y), (42, y)); ax.text(5, y + 0.8, t, fontsize=8.5)
    for i, t in enumerate(["Расписание этапов", "Решения по допуску", "Результаты и зачёт", "Отчёты и аудит", "Резервные копии"]):
        y = 45 - i * 5.4
        arrow(ax, (88, y), (128, y)); ax.text(90, y + 0.8, t, fontsize=8.5)
    for i, t in enumerate(["Регламент\nчемпионата", "Ролевая\nмодель RBAC", "ФЗ-152, политика\nпаролей"]):
        x = 50 + i * 15
        arrow(ax, (x, 64), (x, 48)); ax.text(x, 65, t, fontsize=8.5, ha="center")
    for i, t in enumerate(["Организаторы,\nсудьи, АБД", "NestJS + React", "PostgreSQL 17,\nDocker"]):
        x = 50 + i * 15
        arrow(ax, (x, 7), (x, 22)); ax.text(x, 6, t, fontsize=8.5, ha="center", va="top")
    ax.text(16, 50, "Вход", fontsize=10, fontweight="bold"); ax.text(104, 50, "Выход", fontsize=10, fontweight="bold")
    ax.text(103, 64, "Управление", fontsize=10, fontweight="bold"); ax.text(103, 6, "Механизмы", fontsize=10, fontweight="bold")
    save(fig, "diag_idef0")


def dfd():
    fig, ax = canvas(14, 8, "Диаграмма потоков данных (DFD, уровень 1)")
    ext = dict(color=GREEN)
    pilot = box(ax, 2, 60, 22, 10, "Пилот", **ext); org = box(ax, 2, 34, 22, 10, "Организатор", **ext)
    judge = box(ax, 2, 8, 22, 10, "Судья", **ext); chief = box(ax, 114, 60, 25, 10, "Главный\nорганизатор", **ext)
    guest = box(ax, 114, 34, 25, 10, "Гость", **ext); dba = box(ax, 114, 8, 25, 10, "Администратор\nБД", **ext)
    p1 = box(ax, 36, 60, 26, 12, "1. Регистрация\nи подача заявки", color=BLUE)
    p2 = box(ax, 36, 34, 26, 12, "2. Рассмотрение\nзаявок, допуск", color=BLUE)
    p3 = box(ax, 36, 8, 26, 12, "3. Судейство\nквалификации", color=BLUE)
    p4 = box(ax, 78, 60, 26, 12, "4. Закрытие этапа,\nпубликация итогов", color=BLUE)
    p5 = box(ax, 78, 34, 26, 12, "5. Публичная\nвитрина", color=BLUE)
    p6 = box(ax, 76, 8, 30, 12, "6. Администри-\nрование СУБД", color=BLUE)
    d1 = box(ax, 64, 47, 12, 6, "D1 Заявки", color=ORANGE, title_size=8.5)
    d2 = box(ax, 64, 23, 12, 6, "D2 Оценки", color=ORANGE, title_size=8.5)
    arrow(ax, anchor(pilot, "r"), anchor(p1, "l"), "заявка", loff=(0, 2))
    arrow(ax, anchor(org, "r"), anchor(p2, "l"), "решение", loff=(0, 2))
    arrow(ax, anchor(judge, "r"), anchor(p3, "l"), "балл", loff=(0, 2))
    arrow(ax, anchor(p1, "b"), anchor(d1, "l")); arrow(ax, anchor(d1, "l"), anchor(p2, "t"))
    arrow(ax, anchor(p3, "r"), anchor(d2, "l")); arrow(ax, anchor(d2, "r"), anchor(p4, "b"), rad=0.2)
    arrow(ax, anchor(chief, "l"), anchor(p4, "r"), "закрыть", loff=(0, 2))
    arrow(ax, anchor(p4, "b"), anchor(p5, "t"), "итоги")
    arrow(ax, anchor(p5, "r"), anchor(guest, "l"), "итоги", loff=(0, 2))
    arrow(ax, anchor(dba, "l"), anchor(p6, "r"), "бэкап", loff=(0, 2))
    save(fig, "diag_dfd")


def usecase():
    fig, ax = canvas(14, 10, "Диаграмма вариантов использования (Use Case)")
    ax.add_patch(FancyBboxPatch((28, 2), 84, 94, boxstyle="round,pad=0.2", fc="#fbfcfe", ec="#33475b"))
    ax.text(70, 93, "Система DriftControl", ha="center", fontsize=11, fontweight="bold")
    def actor(x, y, name):
        ax.add_patch(plt.Circle((x, y + 6), 1.8, fc="white", ec="black"))
        ax.plot([x, x], [y + 4.2, y], c="black"); ax.plot([x - 2.5, x + 2.5], [y + 3, y + 3], c="black")
        ax.plot([x, x - 2], [y, y - 3], c="black"); ax.plot([x, x + 2], [y, y - 3], c="black")
        ax.text(x, y - 5.5, name, ha="center", fontsize=9, fontweight="bold")
        return (x, y + 2)
    def uc(x, y, t):
        ax.add_patch(Ellipse((x, y), 32, 6.6, fc=BLUE, ec="#33475b")); ax.text(x, y, t, ha="center", va="center", fontsize=7.4)
        return (x, y)
    left = {"Гость": actor(10, 80, "Гость"), "Пилот": actor(10, 50, "Пилот"), "Судья": actor(10, 18, "Судья")}
    right = {"АБД": actor(130, 80, "Администратор БД"), "Главный": actor(130, 50, "Главный организатор"), "Орг": actor(130, 18, "Организатор")}
    ucs = {
        "pub": uc(52, 86, "Смотреть опубликованное"), "prof": uc(52, 74, "Вести профиль и автомобили"),
        "app": uc(52, 63, "Подать / отозвать заявку"), "res": uc(52, 52, "Смотреть свои результаты"),
        "score": uc(52, 30, "Оценить назначенный заезд"), "login": uc(52, 41, "Войти (JWT, Argon2id)"),
        "dbah": uc(88, 86, "Мониторинг, бэкап, restore"), "priv": uc(88, 75, "Роли и привилегии СУБД"),
        "dict": uc(88, 63, "Вести справочники"), "close": uc(88, 52, "Закрыть этап, итоги"),
        "stage": uc(88, 30, "Создать этап, расписание"), "adm": uc(88, 19, "Рассмотреть заявки, допуск"),
        "imp": uc(88, 8, "Импорт заявок из CSV"), "break": uc(88, 41, "Break-glass (2 АБД)"),
    }
    for a, keys in [("Гость", ["pub"]), ("Пилот", ["prof", "app", "res", "login"]), ("Судья", ["score", "login"])]:
        for k in keys: ax.plot([left[a][0] + 3, ucs[k][0] - 15], [left[a][1], ucs[k][1]], c="#555", lw=0.8)
    for a, keys in [("АБД", ["dbah", "priv", "break"]), ("Главный", ["dict", "close"]), ("Орг", ["stage", "adm", "imp"])]:
        for k in keys: ax.plot([right[a][0] - 3, ucs[k][0] + 15], [right[a][1], ucs[k][1]], c="#555", lw=0.8)
    save(fig, "diag_usecase")


def structural():
    fig, ax = canvas(14, 9, "Структурная схема базы данных (группы таблиц)")
    groups = [
        (2, 50, "Контур доступа", ["users", "roles, permissions", "user_roles, role_permissions", "user_settings", "refresh_tokens"], GREEN),
        (36, 50, "Соревнования", ["seasons", "championships", "tracks", "stages", "championship_standings"], BLUE),
        (70, 50, "Участники", ["drivers", "cars, car_classes", "teams, coaches", "team_members (M:N)"], ORANGE),
        (104, 50, "Заявки и судейство", ["applications", "application_statuses", "judge_assignments", "qualification_scores", "stage_results"], PURPLE),
        (2, 6, "Импорт", ["import_jobs", "import_rows"], GREY),
        (36, 6, "Аудит и безопасность", ["audit_log (append-only)", "emergency_access_requests"], RED),
        (70, 6, "Администрирование", ["dba_backups", "dba_maintenance_jobs", "dba_metrics_history", "_prisma_migrations"], GREY),
        (104, 6, "Представления", ["v_stages_active", "v_applications_registry", "v_application_status_summary", "v_championship_leaderboard", "v_users_directory_masked"], "#fff7cc"),
    ]
    boxes = [box(ax, x, y, 32, 36, t, l, c, size=7.8) for x, y, t, l, c in groups]
    arrow(ax, anchor(boxes[0], "r"), anchor(boxes[1], "l"), "user_id")
    arrow(ax, anchor(boxes[1], "r"), anchor(boxes[2], "l"), "stage_id")
    arrow(ax, anchor(boxes[2], "r"), anchor(boxes[3], "l"), "driver_id, car_id")
    arrow(ax, anchor(boxes[3], "b"), anchor(boxes[7], "t"), "SELECT")
    arrow(ax, anchor(boxes[0], "b"), anchor(boxes[4], "t"), "created_by")
    arrow(ax, (30, 50), anchor(boxes[5], "t"), "actor_id")
    save(fig, "diag_structural")


def functional():
    fig, ax = canvas(14, 8, "Функциональная схема DriftControl")
    root = box(ax, 50, 66, 40, 10, "DriftControl", color=BLUE, title_size=12)
    mods = [
        ("Аутентификация", ["вход/выход", "регистрация пилота", "блокировка (5 попыток)"]),
        ("Соревнования", ["этапы и статусы", "расписание", "назначение судей"]),
        ("Заявки", ["CRUD заявок", "допуск/отклонение", "CSV-импорт 10 000"]),
        ("Судейство", ["оценка 0–100", "пересчёт рейтинга", "ревизия главным"]),
        ("Аналитика", ["дашборд", "отчётный сервис", "экспорт графиков"]),
        ("Админ. СУБД", ["бэкап/restore", "VACUUM/ANALYZE", "аудит, break-glass"]),
    ]
    for i, (t, l) in enumerate(mods):
        b = box(ax, 2 + i * 23, 14, 21, 34, t, l, [GREEN, ORANGE, PURPLE, RED, "#fff7cc", GREY][i], size=8)
        arrow(ax, anchor(root, "b"), anchor(b, "t"))
    save(fig, "diag_functional")


def classes():
    fig, ax = canvas(14, 9, "Диаграмма классов серверной части (основные классы)")
    def cls(x, y, name, attrs, methods, color=BLUE):
        h = 6 + 3.2 * (len(attrs) + len(methods))
        ax.add_patch(plt.Rectangle((x, y), 32, h, fc="white", ec="#33475b", lw=1.2))
        ax.add_patch(plt.Rectangle((x, y + h - 5), 32, 5, fc=color, ec="#33475b", lw=1.2))
        ax.text(x + 16, y + h - 2.5, name, ha="center", va="center", fontsize=9, fontweight="bold")
        yy = y + h - 7.5
        for a in attrs: ax.text(x + 1.2, yy, a, fontsize=7.6, va="center"); yy -= 3.2
        ax.plot([x, x + 32], [yy + 1.6, yy + 1.6], c="#33475b", lw=0.8)
        for m in methods: ax.text(x + 1.2, yy - 0.2, m, fontsize=7.6, va="center"); yy -= 3.2
        return (x, y, 32, h)
    guard = cls(2, 66, "PermissionsGuard", ["- reflector: Reflector", "- prisma: PrismaService"], ["+ canActivate(ctx): Promise<bool>"], RED)
    jwt = cls(2, 34, "JwtAuthGuard", ["- jwt: JwtService", "- prisma: PrismaService"], ["+ canActivate(ctx): Promise<bool>"], RED)
    auth = cls(2, 4, "AuthService", ["- prisma", "- jwt", "- audit"], ["+ login(login, password, ip)", "+ register(dto)", "+ me(userId)", "+ logout(userId)"], GREEN)
    ctrl = cls(52, 64, "ApplicationsController", ["- service: ApplicationsService"], ["+ findAll(query, user)", "+ create(dto, user)", "+ update(id, dto)", "+ changeStatus(id, dto)"])
    svc = cls(52, 28, "ApplicationsService", ["- prisma: PrismaService", "- audit: AuditService"], ["+ findAll(scope, page)", "+ create(dto)", "+ update(id, dto)", "+ archive(id)", "+ changeStatus(id, code)", "- ownEditable(id, user)"])
    prisma = cls(52, 2, "PrismaService", ["extends PrismaClient"], ["+ onModuleInit()", "+ $transaction(fn)"], PURPLE)
    judg = cls(104, 64, "JudgingService", ["- prisma", "- audit"], ["+ assignments(user)", "+ saveScore(input)", "+ rebuildStandings(id)"])
    dba = cls(104, 28, "DbaService", ["- connection (dc_dba_login)"], ["+ getHealth()", "+ createBackup()", "+ runMaintenance(op)", "+ getPrivileges()", "+ decideEmergencyRequest()"])
    audit = cls(104, 4, "AuditService", ["- prisma"], ["+ log(actor, action, data)", "- maskPii(data)", "+ findMany(query)"], ORANGE)
    arrow(ax, anchor(ctrl, "b"), anchor(svc, "t"), "uses")
    arrow(ax, anchor(svc, "b"), anchor(prisma, "t"), "uses")
    arrow(ax, anchor(guard, "r"), anchor(ctrl, "l"), "защищает", style="--")
    arrow(ax, anchor(jwt, "r"), (52, 70), "", style="--")
    arrow(ax, (84, 40), (104, 14), "audit", style="--")
    arrow(ax, anchor(judg, "b"), anchor(dba, "t"), "", style=":")
    save(fig, "diag_classes")


def microservices():
    fig, ax = canvas(14, 7, "Схема взаимодействия микросервисов (получение отчёта)")
    xs = {"Браузер": 10, "Ядро API :3001": 48, "Сервис отчётов :3002": 88, "PostgreSQL": 126}
    for n, x in xs.items():
        box(ax, x - 12, 58, 24, 8, n, color=[GREEN, BLUE, ORANGE, PURPLE][list(xs).index(n)], title_size=9.5)
        ax.plot([x, x], [6, 58], ls="--", c="#888", lw=0.9)
    steps = [("Браузер", "Ядро API :3001", "GET /me/reports  (Bearer JWT)"), ("Ядро API :3001", "Ядро API :3001", "проверка report.read"),
             ("Ядро API :3001", "Сервис отчётов :3002", "GET /summary (служебный токен, timeout 3 c)"),
             ("Сервис отчётов :3002", "PostgreSQL", "SELECT v_application_status_summary"),
             ("PostgreSQL", "Сервис отчётов :3002", "агрегаты без ПДн"), ("Сервис отчётов :3002", "Ядро API :3001", "200 JSON"),
             ("Ядро API :3001", "Браузер", "200 JSON | 503 «отчёты недоступны»")]
    y = 52
    for a, b, t in steps:
        if a == b:
            ax.annotate("", xy=(xs[a] + 0.5, y - 3), xytext=(xs[a] + 0.5, y), arrowprops=dict(arrowstyle="-|>", connectionstyle="bar,fraction=-0.6", color="#33475b"))
            ax.text(xs[a] + 7, y - 1.5, t, fontsize=8, va="center")
        else:
            arrow(ax, (xs[a], y), (xs[b], y), t, style="-" if xs[b] > xs[a] else "--")
        y -= 6.8
    save(fig, "diag_microservices")


def rbac_levels():
    fig, ax = canvas(14, 7, "Уровни разграничения доступа (RBAC)")
    lv = [("Уровень 1. Интерфейс", ["меню и маршруты по правам", "PermittedRoute → редирект", "только удобство, не защита"], GREEN),
          ("Уровень 2. Сервер API", ["JWT 15 мин, Argon2id", "JwtAuthGuard, PermissionsGuard", "@RequirePermission на методах", "проверка владения (пилот, судья)", "права перечитываются из БД"], BLUE),
          ("Уровень 3. СУБД", ["отдельные логины: app, dba,", "migrator, analyst, backup", "GRANT по минимуму, RLS", "аудит append-only (триггер)", "АБД без SELECT бизнес-строк"], PURPLE)]
    for i, (t, l, c) in enumerate(lv):
        b = box(ax, 4 + i * 46, 14, 42, 44, t, l, c, size=9)
        if i: arrow(ax, (4 + i * 46 - 4, 36), (4 + i * 46, 36))
    ax.text(70, 5, "Запрос проходит все три уровня; обход интерфейса (curl, Postman) останавливается на уровнях 2 и 3.", ha="center", fontsize=9.5, style="italic")
    save(fig, "diag_rbac_levels")


def testing():
    fig, ax = canvas(14, 6.5, "Схема тестирования")
    stages = [("Unit-тесты", ["8 тестов", "пагинация, права,", "отключённый JWT"]),
              ("SQL-интеграция", ["функции, процедуры,", "триггеры, откат", "RLS, роли СУБД"]),
              ("API-интеграция", ["31 сценарий", "RBAC 401/403", "CRUD + аудит"]),
              ("Нагрузка", ["2000 запросов", "8 потоков", "p95 ≈ 23 мс"]),
              ("Сбои", ["отказ отчётов → 503", "отказ БД → 503"]),
              ("Импорт 10 000", ["предпросмотр", "применение", "ошибки строк"])]
    for i, (t, l) in enumerate(stages):
        b = box(ax, 2 + i * 23, 20, 21, 24, t, l, [GREEN, PURPLE, BLUE, ORANGE, RED, GREY][i], size=7.6)
        if i: arrow(ax, (2 + i * 23 - 3, 32), (2 + i * 23, 32))
    ax.text(70, 8, "CI: миграции и роли → 150 пользователей → сборка → unit → integration → RBAC → нагрузка → сбои", ha="center", fontsize=9.5)
    save(fig, "diag_testing")


def ui_scheme():
    fig, ax = canvas(14, 8.5, "Схема пользовательского интерфейса (навигация по ролям)")
    login = box(ax, 56, 72, 28, 9, "Вход / Регистрация", color=GREY)
    pub = box(ax, 2, 72, 36, 9, "Публичная витрина (Гость)", color=GREEN)
    roles = [("Пилот", ["Дашборд", "Профиль, авто", "Мои заявки", "Мои результаты"]),
             ("Судья", ["Дашборд", "Назначенные этапы", "Судейская панель"]),
             ("Организатор", ["Этапы, расписание", "Заявки, допуск", "Импорт CSV", "Команды"]),
             ("Главный организатор", ["Справочники", "Закрытие этапа", "Отчёты", "Журнал аудита"]),
             ("Администратор БД", ["Здоровье БД", "Бэкапы", "Обслуживание", "Привилегии", "Break-glass"])]
    for i, (t, l) in enumerate(roles):
        b = box(ax, 2 + i * 27.5, 18, 26, 34, t, l, [ORANGE, RED, BLUE, PURPLE, GREY][i], title_size=8.6, size=8)
        arrow(ax, anchor(login, "b"), anchor(b, "t"))
    arrow(ax, anchor(pub, "r"), anchor(login, "l"), "Войти")
    save(fig, "diag_ui")


def backup_flow():
    fig, ax = canvas(14, 5, "Процесс резервного копирования и проверки восстановления")
    steps = [("Расписание /\nкнопка АБД", GREY), ("pg_dump -Fc\n(dc_backup_login)", BLUE), ("SHA-256,\nжурнал копий", ORANGE),
             ("pg_restore в\nвременную БД", PURPLE), ("Сверка числа\nстрок и таблиц", GREEN), ("Удаление\nвременной БД", GREY)]
    for i, (t, c) in enumerate(steps):
        box(ax, 2 + i * 23, 16, 20, 18, t, color=c, title_size=9)
        if i: arrow(ax, (2 + i * 23 - 3, 25), (2 + i * 23, 25))
    save(fig, "diag_backup")


def psql(sql):
    out = subprocess.run(["docker", "exec", "driftcontrol-db", "psql", "-U", "driftcontrol", "-d", "driftcontrol", "-At", "-F", "|", "-c", sql],
                         capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return [line.split("|") for line in out.strip().splitlines() if line]


def charts():
    status = psql("select s.name_ru, count(*) from applications a join application_statuses s on s.id=a.status_id where a.archived_at is null group by 1 order by 2 desc")
    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.bar([r[0] for r in status], [int(r[1]) for r in status], color=["#e8a33d", "#e46b4f", "#3a8bd6", "#2fa36b", "#999", "#a06cd5"][:len(status)])
    ax.set_title("Распределение заявок по статусам", fontweight="bold"); ax.set_ylabel("Количество заявок")
    for i, r in enumerate(status): ax.text(i, int(r[1]) + 3, r[1], ha="center")
    save(fig, "chart_status")

    top = psql("select d.last_name || ' ' || left(d.first_name,1) || '.', cs.total_points from championship_standings cs join drivers d on d.id=cs.driver_id join championships c on c.id=cs.championship_id where c.name='DriftControl Demo Cup' order by cs.total_points desc, d.id limit 10")
    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.barh([r[0] for r in top][::-1], [float(r[1]) for r in top][::-1], color="#3a8bd6")
    ax.set_title("Топ-10 пилотов зачёта DriftControl Demo Cup", fontweight="bold"); ax.set_xlabel("Очки")
    save(fig, "chart_top")

    roles = psql("select r.name, count(*) from user_roles ur join roles r on r.id=ur.role_id group by 1 order by 2 desc")
    fig, ax = plt.subplots(figsize=(7.5, 4.5))
    wedges, _ = ax.pie([int(r[1]) for r in roles], startangle=90, colors=["#3a8bd6", "#2fa36b", "#e8a33d", "#e46b4f", "#a06cd5"],
                       wedgeprops=dict(edgecolor="white"))
    ax.legend(wedges, [f"{r[0]} — {r[1]} ({int(r[1]) / 1.5:.1f}%)" for r in roles], loc="center left", bbox_to_anchor=(1, 0.5), fontsize=11)
    ax.set_title("150 тестовых пользователей по ролям", fontweight="bold")
    save(fig, "chart_roles")

    load = json.loads((ROOT / "delivery" / "load-results.json").read_text(encoding="utf-8"))
    fig, ax = plt.subplots(figsize=(7.5, 4))
    names = ["p50", "p95", "max"]
    vals = [load["p50ms"], load["p95ms"], load["maxMs"]]
    ax.bar(names, vals, color=["#2fa36b", "#e8a33d", "#e46b4f"])
    for i, v in enumerate(vals): ax.text(i, v + 0.5, f"{v:.1f} мс", ha="center")
    ax.set_title(f"Время ответа GET /stages: {load['requests']} запросов, {load['rps']:.0f} запр./с, ошибок {load['failed']}", fontsize=10, fontweight="bold")
    ax.set_ylabel("мс")
    save(fig, "chart_load")


if __name__ == "__main__":
    for fn in (architecture, idef0, dfd, usecase, structural, functional, classes, microservices, rbac_levels, testing, ui_scheme, backup_flow, charts):
        fn()
