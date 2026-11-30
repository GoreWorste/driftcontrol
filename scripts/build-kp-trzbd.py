"""Сборка курсового проекта (МДК 11.01 ТРЗБД): титульный лист + бланк задания + ПЗ -> один PDF.

Запуск: python scripts/build-kp-trzbd.py   (нужны Word, Docker с driftcontrol-db, результаты тестов в delivery/)
"""
import json
import re
import shutil
import subprocess
from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Mm, Pt, RGBColor
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DOWNLOADS = ROOT.parent
OUT = ROOT / "delivery" / "kp"
OUT.mkdir(parents=True, exist_ok=True)
SOURCE = ROOT / "documentations" / "pz" / "05_PZ_KP_TRZBD.md"

STUDENT_DATIVE = "Романову Ивану Сергеевичу"
STUDENT_SHORT = "И.С. Романов"
GROUP = "П-2-23"
YEAR = "2026"
TOPIC = "Разработка программного комплекса учёта дрифт-соревнований «DriftControl» с защищённой базой данных"
DATES = {  # этапы бланка задания: старая дата -> новая
    "01.11.2023": "22.09.2026", "15.11.2023": "13.10.2026", "22.11.2023": "20.10.2026",
    "29.11.2023": "03.11.2026", "06.12.2023": "17.11.2026", "13.12.2023": "24.11.2026",
    "20.12.2023": "01.12.2026",
}
TEXT_WIDTH_CM = 15.5
FONT = "Times New Roman"
MONO = "Courier New"


# ---------------------------------------------------------------- helpers

def set_run_font(run, size=None, bold=None, italic=None, name=FONT):
    run.font.name = name
    rpr = run._element.get_or_add_rPr()
    fonts = rpr.find(qn("w:rFonts"))
    if fonts is None:
        fonts = OxmlElement("w:rFonts")
        rpr.append(fonts)
    for attr in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        fonts.set(qn(attr), name)
    if size:
        run.font.size = Pt(size)
    if bold is not None:
        run.font.bold = bold
    if italic is not None:
        run.font.italic = italic
    run.font.color.rgb = RGBColor(0, 0, 0)


def style_font(style, size, bold=False, name=FONT):
    style.font.name = name
    style.font.size = Pt(size)
    style.font.bold = bold
    style.font.italic = False
    style.font.color.rgb = RGBColor(0, 0, 0)
    rpr = style.element.get_or_add_rPr()
    fonts = rpr.find(qn("w:rFonts"))
    if fonts is None:
        fonts = OxmlElement("w:rFonts")
        rpr.append(fonts)
    for attr in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        fonts.set(qn(attr), name)
    for attr in ("w:asciiTheme", "w:hAnsiTheme", "w:eastAsiaTheme", "w:cstheme"):
        fonts.attrib.pop(qn(attr), None)


def add_field(paragraph, instruction, size=12):
    run = paragraph.add_run()
    set_run_font(run, size)
    begin = OxmlElement("w:fldChar"); begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText"); instr.set(qn("xml:space"), "preserve"); instr.text = instruction
    sep = OxmlElement("w:fldChar"); sep.set(qn("w:fldCharType"), "separate")
    text = OxmlElement("w:t"); text.text = "1"
    end = OxmlElement("w:fldChar"); end.set(qn("w:fldCharType"), "end")
    for el in (begin, instr, sep, text, end):
        run._element.append(el)


def psql(sql):
    out = subprocess.run(["docker", "exec", "driftcontrol-db", "psql", "-U", "driftcontrol", "-d", "driftcontrol",
                          "-At", "-F", "|", "-c", sql], capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return [line.split("|") for line in out.strip().splitlines() if line]


def load_json(name):
    return json.loads((ROOT / "delivery" / name).read_text(encoding="utf-8-sig"))


# ---------------------------------------------------------------- data for generated tables

PERM_TEXT = {
    "account.read_own": ("Учётная запись", "Просмотр своей"), "account.update_own": ("Учётная запись", "Изменение своей"),
    "dashboard.read": ("Дашборд", "Просмотр"), "access_matrix.read": ("Матрица доступа", "Просмотр"),
    "public_results.read": ("Публичные итоги", "Просмотр опубликованного"), "championship.read": ("Чемпионат", "Просмотр"),
    "stage.read": ("Этап", "Просмотр всех"), "stage.read_assigned": ("Этап", "Просмотр назначенных"),
    "stage.read_available": ("Этап", "Просмотр открытых для заявки"), "stage.create": ("Этап", "Создание"),
    "stage.update": ("Этап", "Изменение, открытие/закрытие регистрации"), "stage.close": ("Этап", "Закрытие (фиксация итогов)"),
    "stage.publish": ("Этап", "Публикация расписания"), "judge.assign": ("Назначение судьи", "Создание"),
    "application.read": ("Заявка", "Просмотр реестра"), "application.read_assigned": ("Заявка", "Просмотр на назначенных этапах"),
    "application.read_own": ("Заявка", "Просмотр своих"), "application.create": ("Заявка", "Подача своей"),
    "application.update_own": ("Заявка", "Изменение своей"), "application.withdraw_own": ("Заявка", "Отзыв своей"),
    "application.approve": ("Заявка", "Допуск"), "application.reject": ("Заявка", "Отклонение"),
    "driver.update_own": ("Профиль пилота", "Изменение своего"), "car.read_own": ("Автомобиль", "Просмотр своих"),
    "car.write_own": ("Автомобиль", "Изменение своих"), "team.read": ("Команда, тренер", "Просмотр"),
    "import.manage": ("Импорт CSV", "Предпросмотр и применение"), "score.edit_assigned": ("Оценка", "Выставление по назначенным заездам"),
    "score.edit_after_close": ("Оценка", "Исправление после закрытия с причиной"), "result.read_own": ("Результат", "Просмотр своих"),
    "result.publish": ("Результат", "Фиксация и публикация"), "report.read": ("Отчёт", "Просмотр"),
    "dictionary.manage": ("Справочник", "Ведение"), "audit.read": ("Журнал аудита", "Просмотр"),
    "ticket.manage": ("Бронь билетов", "Касса: просмотр, выдача, отмена, возврат"),
    "ticket.book_own": ("Свои билеты", "Бронь и возврат из аккаунта"),
    "dba.health.read": ("СУБД: мониторинг", "Просмотр"), "dba.backup.manage": ("СУБД: резервные копии", "Создание, просмотр"),
    "dba.maintenance.manage": ("СУБД: обслуживание", "VACUUM/ANALYZE"), "dba.performance.read": ("СУБД: производительность", "Просмотр"),
    "dba.sessions.manage": ("СУБД: сеансы", "Управление"), "dba.privileges.read": ("СУБД: роли и привилегии", "Просмотр"),
    "dba.audit.read": ("Журнал аудита", "Техническая проекция"), "dba.breakglass.manage": ("СУБД: аварийный доступ", "Заявка, согласование"),
    "dba.migrations.read": ("СУБД: миграции, схема", "Просмотр"),
}
ROLE_COLS = [("DBA", "АБД"), ("CHIEF_ORGANIZER", "Гл. орг."), ("ORGANIZER", "Орг."), ("JUDGE", "Судья"), ("DRIVER", "Пилот"), ("GUEST", "Гость")]

EXPECTED = {
    "API и PostgreSQL доступны": "GET /health → 200, SELECT 1 выполняется",
    "Гостевая витрина показывает только опубликованное расписание и итоги без входа": "GET /public без токена → 200, нет неопубликованных итогов",
    "Гость бронирует, ищет и возвращает билет; касса выдаёт билет и оформляет возврат": "Бронь без JWT → 401, АБД → 403; неверный телефон/кол-во/этап → 400; сверх остатка → 409; бронь из аккаунта guest → 201 с кодом, видна в GET /tickets/my; чужой аккаунт не отменяет (404); владелец отменяет неоплаченную → CANCELLED; касса выдаёт 200, оплаченный билет владелец не отменяет (409), возврат в кассе → RETURNED; аудит",
    "Без JWT доступ запрещён": "Защищённый маршрут без токена → 401",
    "Некорректный JSON DTO отклоняется": "Неверные типы полей → 400",
    "Неизвестная учётная запись не получает JWT": "Вход с неверными данными → 401",
    "Попытка SQL-инъекции в логин не обходит проверку и не повреждает данные": "Логин ' OR '1'='1' -- → 401, таблица users цела",
    "Вход бизнес- и инфраструктурных ролей": "Все роли получают JWT",
    "Пилот не может создавать копии": "POST /dba/backups от пилота → 403",
    "DBA не читает бизнес-реестр": "GET /applications от АБД → 403",
    "Некорректная пагинация возвращает 400": "pageSize вне 1–100 → 400",
    "Пилот видит только собственные заявки": "Все строки ответа принадлежат пилоту",
    "Глобальный поиск ограничивает заявки областью доступа пилота": "Поиск не возвращает чужие заявки",
    "CSV-импорт закрыт для пилота": "POST /imports/preview от пилота → 403",
    "Отчётный сервис вызывается через ядро для главного организатора": "Сводка получена через ядро → 200",
    "Рейтинг и загрузка судей доступны главному организатору": "Статистика → 200 с данными",
    "Отчётный сервис требует служебный токен": "Прямой запрос к /summary без токена → 401",
    "Организатор создаёт этап через API и открывает регистрацию": "201, статус REGISTRATION_OPEN",
    "Организатор публикует расписание без результатов": "Расписание видно гостю, итогов нет",
    "Открытый этап проходит проверку периода регистрации": "fn_stage_registration_is_open = true",
    "CRUD заявки и запись аудита": "Создание, изменение, архивирование; записи в audit_log",
    "Чужой автомобиль отклоняется без частичной записи": "Ошибка, нет ни заявки, ни аудита",
    "Две параллельные заявки не превышают лимит": "При лимите 1 принята одна заявка",
    "Обработка заявки организатором и запрет пилоту": "Организатор → 200, пилот → 403",
    "Судья видит назначенный этап, сохраняет балл и запускает пересчёт": "Свой этап → 200, чужой → 404/403",
    "Завершение этапа проверяет оценки и публикует итоговый рейтинг": "Без оценок → отказ; с оценками → места и очки",
    "SQL функции, процедуры, триггеры и откат": "CALL выполняется, аудит неизменяем, ROLLBACK полный",
    "Отдельная учётная запись отчётов читает только агрегированное представление": "Агрегат читается, users → permission denied",
    "Инфраструктурный SQL-логин работает с метаданными без прав на бизнес-строки и изменения аудита": "Метаданные читаются, applications → permission denied",
    "Сервисный логин API отделён от мигратора, RLS в контекстном режиме ограничивает заявки пилота": "Нет DDL у API, RLS оставляет только свои строки",
    "Аварийная заявка требует подтверждения второго АБД и истекает через час": "Самоподтверждение → 403, второй АБД → ACTIVE, затем EXPIRED",
    "Реальная резервная копия через API": "201, файл .dump, размер и SHA-256",
}


def counts():
    unit = load_json("unit-results.json")["results"]
    integ = load_json("integration-results.json")["results"]
    ok = lambda rows: sum(1 for r in rows if r["status"] == "PASS")
    return {"unit": f"{ok(unit)} из {len(unit)}", "integration": f"{ok(integ)} из {len(integ)}"}


def permission_matrix():
    src = (ROOT / "packages/shared/src/permissions.ts").read_text(encoding="utf-8")
    account = re.findall(r"'([\w.]+)'", re.search(r"const accountPermissions[^=]*=\s*\[(.*?)\]", src, re.S).group(1))
    block = re.search(r"ROLE_PERMISSIONS[^=]*=\s*\{(.*?)\n\};", src, re.S).group(1)
    grants = {}
    for role, body in re.findall(r"(\w+):\s*\[(.*?)\]", block, re.S):
        perms = re.findall(r"'([\w.]+)'", body)
        if "...accountPermissions" in body:
            perms += account
        grants[role] = set(perms)
    order = list(dict.fromkeys(re.findall(r"^\s*'([\w.]+)':", src, re.M)))
    header = ["Объект", "Действие (разрешение)"] + [label for _, label in ROLE_COLS]
    rows = []
    for code in order:
        obj, act = PERM_TEXT.get(code, (code.split(".")[0], code))
        rows.append([obj, f"{act} ({code})"] + ["+" if code in grants.get(r, ()) else "" for r, _ in ROLE_COLS])
    return header, rows


def pg_matrix():
    roles = ["dc_app_rw", "dc_dba", "dc_migrator", "dc_analyst_ro", "dc_backup"]
    tables = ["users", "applications", "qualification_scores", "stage_results", "audit_log", "dba_backups",
              "dba_maintenance_jobs", "v_application_status_summary", "_prisma_migrations"]
    cells = {}
    for role in roles:
        for t in tables:
            privs = [abbr for priv, abbr in (("SELECT", "S"), ("INSERT", "I"), ("UPDATE", "U"), ("DELETE", "D"))
                     if psql(f"select has_table_privilege('{role}', 'public.{t}', '{priv}')")[0][0] == "t"]
            cells[(role, t)] = ",".join(privs) or "—"
    return ["Объект"] + roles, [[t] + [cells[(r, t)] for r in roles] for t in tables]


def http_matrix():
    data = load_json("rbac-matrix.json")
    roles = list(data["matrix"].keys())
    return ["Метод"] + roles, [[ep] + [str(data["matrix"][r][ep]) for r in roles] for ep in data["endpoints"]]


def tests_table(kind):
    if kind == "unit":
        rows = load_json("unit-results.json")["results"]
        return ["№", "Тест", "Результат", "Время, мс"], [[str(i + 1), r["name"], r["status"], f"{r['ms']:.2f}"] for i, r in enumerate(rows)]
    if kind == "integration":
        rows = load_json("integration-results.json")["results"]
        return ["№", "Тест-кейс", "Ожидаемый результат", "Факт", "мс"], [
            [str(i + 1), r["name"], EXPECTED.get(r["name"], "Сценарий выполняется без ошибок"), r["status"], str(r.get("ms", ""))]
            for i, r in enumerate(rows)]
    if kind == "resilience":
        rows = load_json("resilience-results.json")["results"]
        return ["№", "Сценарий отказа", "Результат"], [[str(i + 1), r["name"], r["status"]] for i, r in enumerate(rows)]
    if kind == "import":
        rows = load_json("import-10k-results.json")["results"]
        out = []
        for r in rows:
            details = ", ".join(f"{k}={v}" for k, v in r.items() if k not in ("name", "milliseconds"))
            out.append([r["name"], str(r["milliseconds"]), details])
        return ["Шаг", "Время, мс", "Показатели"], out
    if kind == "load":
        r = load_json("load-results.json")
        return ["Параметр", "Значение"], [
            ["Дата", r["date"][:19].replace("T", " ")], ["Метод", r["endpoint"]], ["Запросов", str(r["requests"])],
            ["Параллельных клиентов", str(r["concurrency"])], ["Ошибок", str(r["failed"])],
            ["Длительность, с", f"{r['seconds']:.2f}"], ["Пропускная способность, запр./с", f"{r['rps']:.1f}"],
            ["p50, мс", f"{r['p50ms']:.2f}"], ["p95, мс", f"{r['p95ms']:.2f}"], ["Максимум, мс", f"{r['maxMs']:.2f}"],
            ["Набор данных", r["dataset"]]]
    if kind == "restore":
        r = load_json("restore-results.json")
        b, t = r["backup"], r["restoreTest"]
        return ["Параметр", "Значение"], [
            ["Файл копии", b["file"]], ["Формат и логин", b["format"]], ["Размер, байт", str(b["sizeBytes"])],
            ["SHA-256", b["sha256"]], ["Команда проверки", t["command"]], ["Логин восстановления", t["login"]],
            ["Проверочная БД", t["database"]], ["Пользователей после восстановления", str(t["users"])],
            ["Заявок после восстановления", str(t["applications"])], ["Итог", t["status"]]]
    raise ValueError(kind)


# ---------------------------------------------------------------- explanatory note builder

class Note:
    def __init__(self):
        self.doc = Document()
        self.fig = self.tab = self.lst = 0
        self.appendix = None
        self.subs = counts()
        self._setup()

    def _setup(self):
        d = self.doc
        s = d.sections[0]
        s.page_width, s.page_height = Mm(210), Mm(297)
        s.left_margin, s.right_margin, s.top_margin, s.bottom_margin = Mm(35), Mm(20), Mm(25), Mm(20)
        s.footer_distance = Mm(10)
        pg = OxmlElement("w:pgNumType"); pg.set(qn("w:start"), "2")
        s._sectPr.append(pg)
        normal = d.styles["Normal"]
        style_font(normal, 14)
        pf = normal.paragraph_format
        pf.first_line_indent, pf.line_spacing, pf.space_after, pf.space_before = Cm(1.25), 1.5, Pt(0), Pt(0)
        pf.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        pf.widow_control = True
        for name, center in (("Heading 1", True), ("Heading 2", False), ("Heading 3", False), ("Heading 4", False)):
            st = d.styles[name]
            style_font(st, 14, bold=True)
            f = st.paragraph_format
            f.alignment = WD_ALIGN_PARAGRAPH.CENTER if center else WD_ALIGN_PARAGRAPH.JUSTIFY
            f.first_line_indent = Cm(0) if center else Cm(1.25)
            f.line_spacing = 1.5
            f.space_before = Pt(0 if center else 12)
            f.space_after = Pt(12 if center else 6)
            f.keep_with_next = True
            f.page_break_before = center
        footer = s.footer.paragraphs[0]
        footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
        footer.paragraph_format.first_line_indent = Cm(0)
        add_field(footer, "PAGE", 12)

    # basic blocks
    def para(self, text="", align=None, indent=True, size=None, bold=None, keep=False, spacing=None):
        p = self.doc.add_paragraph()
        if align is not None:
            p.alignment = align
        if not indent:
            p.paragraph_format.first_line_indent = Cm(0)
        if spacing:
            p.paragraph_format.line_spacing = spacing
        if keep:
            p.paragraph_format.keep_with_next = True
        size = size or (12 if self.appendix else None)
        if self.appendix and spacing is None:
            p.paragraph_format.line_spacing = 1.15
        self.inline(p, text, size, bold)
        return p

    def inline(self, p, text, size=None, bold=None):
        for key, value in self.subs.items():
            text = text.replace("{{" + key + "}}", value)
        for i, chunk in enumerate(re.split(r"(\*\*.+?\*\*|`[^`]+`)", text)):
            if not chunk:
                continue
            if chunk.startswith("**"):
                set_run_font(p.add_run(chunk[2:-2]), size, True)
            elif chunk.startswith("`"):
                set_run_font(p.add_run(chunk[1:-1]), (size or 14) - 2, bold, name=MONO)
            else:
                set_run_font(p.add_run(chunk), size, bold)

    def heading(self, text, level):
        p = self.doc.add_heading("", level)
        set_run_font(p.add_run(text), 14, True)
        return p

    def appendix_heading(self, letter, title):
        self.appendix = letter
        self.fig = self.tab = self.lst = 0
        p = self.doc.add_heading("", 1)
        p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        set_run_font(p.add_run(f"ПРИЛОЖЕНИЕ {letter}. {title}"), 14, True)

    def number(self, kind):
        setattr(self, kind, getattr(self, kind) + 1)
        n = getattr(self, kind)
        return f"{self.appendix}.{n}" if self.appendix else str(n)

    def caption_above(self, label, title):
        p = self.para(f"{label} {self.number({'Таблица': 'tab', 'Листинг': 'lst'}[label])} – {title}",
                      align=WD_ALIGN_PARAGRAPH.LEFT, indent=False, keep=True, size=14 if not self.appendix else 12)
        p.paragraph_format.space_before = Pt(6)

    def table(self, header, rows, caption=None, size=12, widths=None):
        if caption:
            self.caption_above("Таблица", caption)
        t = self.doc.add_table(rows=1, cols=len(header))
        t.style = "Table Grid"
        t.alignment = WD_TABLE_ALIGNMENT.CENTER
        tblpr = t._tbl.tblPr
        w = OxmlElement("w:tblW"); w.set(qn("w:type"), "pct"); w.set(qn("w:w"), "5000")
        for old in tblpr.findall(qn("w:tblW")):
            tblpr.remove(old)
        tblpr.append(w)
        def fill(cells, values, bold=False):
            for col, (cell, value) in enumerate(zip(cells, values)):
                cell.text = ""
                p = cell.paragraphs[0]
                p.paragraph_format.first_line_indent = Cm(0)
                p.paragraph_format.line_spacing = 1.0
                short = col > 0 and len(value) <= 6
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER if bold or short else WD_ALIGN_PARAGRAPH.LEFT
                self.inline(p, value, size, bold)
        fill(t.rows[0].cells, header, True)
        trpr = t.rows[0]._tr.get_or_add_trPr()
        hdr = OxmlElement("w:tblHeader"); hdr.set(qn("w:val"), "true"); trpr.append(hdr)
        for row in rows:
            fill(t.add_row().cells, row)
        if not widths:
            # Column width follows the longest content, words are never split below ~6 characters.
            char_cm = size * 0.021
            mins, weights = [], []
            for c in range(len(header)):
                cells = [r[c] for r in [header] + rows if c < len(r)]
                word = max((len(w) for v in cells for w in v.split()), default=1)
                mins.append(max(0.9, (word + 1.5) * char_cm))
                weights.append(min(max(len(v) for v in cells), 70))
            if sum(mins) > TEXT_WIDTH_CM:
                mins = [m * TEXT_WIDTH_CM / sum(mins) for m in mins]
            extra = TEXT_WIDTH_CM - sum(mins)
            widths = [m + extra * w / sum(weights) for m, w in zip(mins, weights)]
        layout = OxmlElement("w:tblLayout"); layout.set(qn("w:type"), "fixed"); tblpr.append(layout)
        grid = t._tbl.tblGrid
        for gc, wcm in zip(grid.findall(qn("w:gridCol")), widths):
            gc.set(qn("w:w"), str(int(Cm(wcm).twips)))
        for row in t.rows:
            for cell, wcm in zip(row.cells, widths):
                cell.width = Cm(wcm)
        self.doc.add_paragraph().paragraph_format.first_line_indent = Cm(0)

    def figure(self, path, title, rotate=False):
        src = ROOT / path
        img = Image.open(src)
        if rotate:
            img = img.rotate(90, expand=True)
            src = OUT / f"rot_{Path(path).name}"
            img.save(src)
        w, h = img.size
        max_w, max_h = TEXT_WIDTH_CM, 22.0 if rotate else 19.0
        width = min(max_w, max_h * w / h)
        p = self.doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.first_line_indent = Cm(0)
        p.paragraph_format.keep_with_next = True
        p.paragraph_format.space_before = Pt(6)
        p.add_run().add_picture(str(src), width=Cm(width))
        c = self.para(f"Рисунок {self.number('fig')} – {title}", align=WD_ALIGN_PARAGRAPH.CENTER, indent=False,
                      size=14 if not self.appendix else 12)
        c.paragraph_format.space_after = Pt(6)

    def code(self, lines, caption=None, size=10):
        if caption:
            self.caption_above("Листинг", caption)
        t = self.doc.add_table(rows=1, cols=1)
        t.style = "Table Grid"
        cell = t.rows[0].cells[0]
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        pf = p.paragraph_format
        pf.first_line_indent, pf.line_spacing, pf.space_after = Cm(0), 1.0, Pt(0)
        for i, line in enumerate(lines):
            run = p.add_run(line.rstrip("\n").replace("\t", "  "))
            set_run_font(run, size, name=MONO)
            if i < len(lines) - 1:
                run.add_break()
        self.doc.add_paragraph().paragraph_format.first_line_indent = Cm(0)

    def toc(self):
        p = self.para("СОДЕРЖАНИЕ", align=WD_ALIGN_PARAGRAPH.CENTER, indent=False, bold=True)
        p.paragraph_format.space_after = Pt(12)
        add_field(self.doc.add_paragraph(), 'TOC \\o "1-3" \\h \\z \\u', 14)

    # markdown-like source
    def build(self, source):
        lines = source.read_text(encoding="utf-8").splitlines()
        i = 0
        pending_table_caption = None
        while i < len(lines):
            line = lines[i].rstrip()
            if not line.strip():
                i += 1; continue
            if line == "!toc":
                self.toc()
            elif line.startswith("# "):
                self.heading(line[2:].strip(), 1)
            elif line.startswith("## "):
                self.heading(line[3:].strip(), 2)
            elif line.startswith("### "):
                self.heading(line[4:].strip(), 3)
            elif line.startswith("#### "):
                self.heading(line[5:].strip(), 4)
            elif line.startswith("!appendix "):
                letter, title = [x.strip() for x in line[10:].split("|")]
                self.appendix_heading(letter, title)
            elif line.startswith("!table "):
                pending_table_caption = line[7:].strip()
            elif line.startswith("|"):
                block = []
                while i < len(lines) and lines[i].startswith("|"):
                    block.append([c.strip() for c in lines[i].strip().strip("|").split("|")]); i += 1
                rows = [r for r in block[1:] if not all(re.fullmatch(r":?-{2,}:?", c) for c in r)]
                self.table(block[0], rows, pending_table_caption)
                pending_table_caption = None
                continue
            elif line.startswith("```"):
                code = []
                i += 1
                while not lines[i].startswith("```"):
                    code.append(lines[i]); i += 1
                caption = None
                if i + 1 < len(lines) and lines[i + 1].startswith("!caption "):
                    caption = lines[i + 1][9:].strip(); i += 1
                self.code(code, caption)
            elif line.startswith("!fig "):
                parts = [x.strip() for x in line[5:].split("|")]
                self.figure(parts[0], parts[1], rotate=len(parts) > 2 and parts[2] == "rotate")
            elif line == "!permmatrix":
                h, r = permission_matrix()
                self.table(h, r, "Матрица «Роль × Объект × Действие» уровня приложения", size=10,
                           widths=[2.5, 4.3] + [1.45] * 6)
            elif line == "!pgmatrix":
                h, r = pg_matrix()
                self.table(h, r, "Фактические привилегии групповых ролей PostgreSQL", size=9,
                           widths=[4.8, 1.95, 1.8, 2.3, 2.65, 2.0])
            elif line == "!rbachttp":
                h, r = http_matrix()
                self.table(h, r, "Фактические HTTP-коды ответов API по ролям", size=9,
                           widths=[3.9, 1.3, 1.3, 1.3, 2.45, 2.45, 2.8])
            elif line.startswith("!tests "):
                kind, caption = [x.strip() for x in line[7:].split("|")]
                h, r = tests_table(kind)
                self.table(h, r, caption, size=10)
            elif line.startswith("!listing ") or line.startswith("!sqlfile "):
                path, caption = [x.strip() for x in line[9:].split("|")]
                text = (ROOT / path).read_text(encoding="utf-8").splitlines()
                self.code(text, caption, size=9 if line.startswith("!sqlfile") else 9.5)
            elif line.startswith("- "):
                p = self.para("– " + line[2:].strip())
                p.paragraph_format.left_indent = Cm(0)
            else:
                self.para(line.strip())
            i += 1

    def save(self, path):
        for p in self.doc.paragraphs:
            if p.style.name.startswith("Heading 1") and p.alignment == WD_ALIGN_PARAGRAPH.RIGHT:
                p.paragraph_format.page_break_before = True
        self.doc.save(path)


# ---------------------------------------------------------------- templates: title page and task blank

def replace_in_paragraph(p, old, new):
    if old not in p.text:
        return False
    for run in p.runs:
        if old in run.text:
            run.text = run.text.replace(old, new)
            return True
    full = p.text.replace(old, new)
    for run in p.runs[1:]:
        run.text = ""
    p.runs[0].text = full
    return True


def all_paragraphs(doc):
    yield from doc.paragraphs
    for t in doc.tables:
        for row in t.rows:
            for cell in row.cells:
                yield from cell.paragraphs


def build_title(pages):
    src = next(DOWNLOADS.glob("Титульный лист КП МДК 11.01 ТРЗБД*.docx"))
    doc = Document(src)
    for p in all_paragraphs(doc):
        if p.text.startswith("Тема:"):
            for run in p.runs[1:]:
                run.text = ""
            p.runs[0].text = f"Тема: «{TOPIC}»"
        replace_in_paragraph(p, "Листов: 0", f"Листов: {pages}")
        replace_in_paragraph(p, "И.И. Иванов", STUDENT_SHORT)
        while replace_in_paragraph(p, "2023", YEAR):
            pass
    path = OUT / "01_title.docx"
    doc.save(path)
    return path


def build_blank():
    src = next(DOWNLOADS.glob("Бланк задания (КП ТРЗБД)*.docx"))
    doc = Document(src)
    for p in all_paragraphs(doc):
        replace_in_paragraph(p, "Киселевскому Евгению Владимировичу", STUDENT_DATIVE)
        replace_in_paragraph(p, "П50-1-20", GROUP)
        replace_in_paragraph(p, "Е.В. Киселевский", STUDENT_SHORT)
        if p.text.startswith("Тема:"):
            for run in p.runs[1:]:
                run.text = ""
            p.runs[0].text = f"Тема: «{TOPIC}»."
        for old, new in DATES.items():
            replace_in_paragraph(p, old, new)
        while replace_in_paragraph(p, "2023", YEAR):
            pass
        for run in p.runs:
            run.font.color.rgb = RGBColor(0, 0, 0)
    path = OUT / "02_blank.docx"
    doc.save(path)
    return path


# ---------------------------------------------------------------- Word export

def word_export(jobs):
    import pythoncom
    import win32com.client
    pythoncom.CoInitialize()
    word = win32com.client.DispatchEx("Word.Application")
    word.Visible = False
    word.DisplayAlerts = 0
    try:
        for docx_path, pdf_path, is_note in jobs:
            d = word.Documents.Open(str(docx_path), False, False, False)
            if is_note:
                for idx in range(-20, -23, -1):  # wdStyleTOC1..TOC3
                    st = d.Styles(idx)
                    st.Font.Name = FONT
                    st.Font.Size = 14
                    st.ParagraphFormat.FirstLineIndent = 0
                    st.ParagraphFormat.LineSpacingRule = 1  # 1.5 lines
                    st.ParagraphFormat.Alignment = 0
                for toc in d.TablesOfContents:
                    toc.Update()
                d.Fields.Update()
                for toc in d.TablesOfContents:
                    toc.Update()
                d.Save()
            d.ExportAsFixedFormat(str(pdf_path), 17)
            d.Close(False)
    finally:
        word.Quit()


def page_count(pdf):
    from pypdf import PdfReader
    return len(PdfReader(str(pdf)).pages)


def main():
    note = Note()
    note.build(SOURCE)
    note_docx = OUT / "03_poyasnitelnaya_zapiska.docx"
    note.save(note_docx)
    blank_docx = build_blank()
    word_export([(note_docx, OUT / "03_pz.pdf", True), (blank_docx, OUT / "02_blank.pdf", False)])
    pz_pages, blank_pages = page_count(OUT / "03_pz.pdf"), page_count(OUT / "02_blank.pdf")
    title_docx = build_title(pz_pages + 1)
    word_export([(title_docx, OUT / "01_title.pdf", False)])

    from pypdf import PdfWriter
    writer = PdfWriter()
    for name in ("01_title.pdf", "02_blank.pdf", "03_pz.pdf"):
        writer.append(str(OUT / name))
    final = ROOT / "delivery" / "KP_TRZBD_Romanov_IS_P-2-23.pdf"
    with open(final, "wb") as f:
        writer.write(f)
    shutil.copy(note_docx, ROOT / "delivery" / "KP_TRZBD_Romanov_IS_P-2-23_PZ.docx")
    print(json.dumps({"pdf": str(final), "title": 1, "blank_pages": blank_pages, "pz_pages": pz_pages,
                      "total": page_count(final)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
