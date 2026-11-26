"""Build readable logical and physical ER diagrams from the Prisma schema."""
from pathlib import Path
import re
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "packages/db/prisma/schema.prisma"
ASSETS = ROOT / "delivery/assets"
DIAGRAMS = ROOT / "documentations/diagrams"
ASSETS.mkdir(parents=True, exist_ok=True)
DIAGRAMS.mkdir(parents=True, exist_ok=True)

FONT = "C:/Windows/Fonts/arial.ttf"
FONT_BOLD = "C:/Windows/Fonts/arialbd.ttf"


def fonts(size):
    return ImageFont.truetype(FONT, size), ImageFont.truetype(FONT_BOLD, size)


def parse_schema():
    source = SCHEMA.read_text(encoding="utf-8")
    raw_models = re.findall(r"model\s+(\w+)\s*\{(.*?)\n\}", source, re.S)
    model_names = {name for name, _ in raw_models}
    model_to_table = {}
    for model_name, model_body in raw_models:
        mapped = re.search(r'@@map\("([^\"]+)"\)', model_body)
        model_to_table[model_name] = mapped.group(1) if mapped else model_name
    models = {}
    for name, body in raw_models:
        mapped = re.search(r'@@map\("([^\"]+)"\)', body)
        table_name = mapped.group(1) if mapped else name
        composite_pk = set()
        m = re.search(r"@@id\(\[([^\]]+)\]", body)
        if m:
            composite_pk.update(v.strip() for v in m.group(1).split(","))
        unique_sets = []
        for m in re.finditer(r"@@unique\(\[([^\]]+)\]", body):
            unique_sets.append({v.strip() for v in m.group(1).split(",")})
        fields, relations = [], []
        for line in body.splitlines():
            m = re.match(r"\s*(\w+)\s+([\w?\[\]]+)\s*(.*)", line)
            if not m:
                continue
            field, typ, attrs = m.groups()
            base_type = typ.rstrip("?[]")
            if base_type in model_names:
                continue
            col = re.search(r'@map\("([^\"]+)"\)', attrs)
            column = col.group(1) if col else field
            sql_type = physical_type(typ, attrs, name, field)
            flags = []
            if "@id" in attrs or field in composite_pk:
                flags.append("PK")
            if "@unique" in attrs:
                flags.append("UQ")
            for unique_set in unique_sets:
                if field in unique_set:
                    flags.append("UQ*")
                    break
            if "@default(autoincrement())" in attrs:
                sql_type = "bigserial"
            fields.append({
                "field": field, "column": column, "type": sql_type,
                "flags": flags, "optional": typ.endswith("?"), "attrs": attrs,
            })
        fk_fields = set()
        normalized_relations = []
        for line in body.splitlines():
            m = re.match(r"\s*(\w+)\s+(\w+)\??\s+@relation\(fields:\s*\[([^\]]+)\]", line)
            if not m:
                continue
            _, target_model, field_list = m.groups()
            local_fields = [v.strip() for v in field_list.split(",")]
            fk_fields.update(local_fields)
            for field in local_fields:
                scalar = next((item for item in fields if item["field"] == field), None)
                if scalar and "FK" not in scalar["flags"]:
                    scalar["flags"].append("FK")
            unique_fk = any(set(local_fields) == s for s in unique_sets) or (
                len(local_fields) == 1 and any(f["field"] == local_fields[0] and ("@unique" in f["attrs"] or "@id" in f["attrs"]) for f in fields)
            ) or set(local_fields) == composite_pk
            optional_fk = any(next((f["optional"] for f in fields if f["field"] == field), False) for field in local_fields)
            cardinality = "1:0..1" if unique_fk and optional_fk else "1:1" if unique_fk else "1:M"
            normalized_relations.append((model_to_table.get(target_model, target_model), table_name, cardinality))
        models[table_name] = {"model": name, "body": body, "fields": fields, "relations": normalized_relations}
    return models


def physical_type(typ, attrs, model, field):
    if "@db.Date" in attrs:
        return "date"
    dec = re.search(r"@db\.Decimal\((\d+),\s*(\d+)\)", attrs)
    if dec:
        return f"numeric({dec.group(1)},{dec.group(2)})"
    base = typ.rstrip("?")
    if base == "BigInt": return "bigint"
    if base == "Int": return "integer"
    if base == "Boolean": return "boolean"
    if base == "Json": return "jsonb"
    if base == "Decimal": return "numeric"
    if base == "DateTime":
        if model in {"JudgeAssignment", "QualificationScore", "ImportJob", "ImportRow"}:
            return "timestamptz"
        return "timestamp(3)"
    return "text"


def text_center(draw, xy, value, font, fill):
    x, y = xy
    box = draw.textbbox((0, 0), value, font=font)
    draw.text((x - (box[2] - box[0]) / 2, y - (box[3] - box[1]) / 2), value, font=font, fill=fill)


def draw_grid(draw, width, height):
    for x in range(32, width, 40):
        draw.line((x, 0, x, height), fill="#F1F4F7", width=1)
    for y in range(32, height, 40):
        draw.line((0, y, width, y), fill="#F1F4F7", width=1)


def draw_card(draw, box, node, kind, small_font, bold_font, line_h):
    x, y, w, h = box
    draw.rounded_rectangle((x, y, x + w, y + h), radius=12, fill="#FFFFFF", outline="#9FB1C1", width=3)
    header_h = 58 if kind == "physical" else 64
    draw.rounded_rectangle((x, y, x + w, y + header_h), radius=12, fill="#245B7A", outline="#245B7A", width=1)
    draw.rectangle((x, y + header_h - 13, x + w, y + header_h), fill="#245B7A")
    draw.text((x + 20, y + 7), node["title"], font=bold_font, fill="#FFFFFF")
    fields = node["fields"]
    if kind == "physical":
        name_x = x + 19
        type_x = x + int(w * 0.57)
        tags_x = x + int(w * 0.79)
        for i, item in enumerate(fields):
            yy = y + header_h + 5 + i * line_h
            if i % 2 == 1:
                draw.rectangle((x + 4, yy - 1, x + w - 4, yy + line_h - 2), fill="#F5F8FA")
            draw.text((name_x, yy + 1), item["column"], font=small_font, fill="#233244")
            draw.text((type_x, yy + 1), item["type"], font=small_font, fill="#536577")
            tags = item["flags"] + (["NULL"] if item["optional"] else [])
            if tags:
                tag_text = " ".join(tags)
                tag_color = "#6B7280" if tags == ["NULL"] else "#6941A5" if "UQ" in tags or "UQ*" in tags else "#176B54" if "FK" in tags else "#9A6700"
                draw.text((tags_x, yy + 2), tag_text, font=small_font, fill=tag_color)
    else:
        for i, item in enumerate(fields):
            yy = y + header_h + 6 + i * line_h
            if i % 2 == 1:
                draw.rectangle((x + 4, yy - 1, x + w - 4, yy + line_h - 2), fill="#F5F8FA")
            key, value = item
            if key:
                tag_color = {"PK": "#9A6700", "FK": "#176B54", "UQ": "#6941A5"}.get(key, "#566")
                draw.text((x + 16, yy + 1), key, font=small_font, fill=tag_color)
                draw.text((x + 82, yy + 1), value, font=small_font, fill="#233244")
            else:
                draw.text((x + 16, yy + 1), value, font=small_font, fill="#233244")


def draw_diagram(path, title, subtitle, nodes, positions, relations, kind="physical", width=3600, cols=4, margin=70, gap=72, top=180, row_gap=80, line_size=28, line_h=34, min_height=0):
    small, _ = fonts(line_size)
    title_font = ImageFont.truetype(FONT_BOLD, 56)
    subtitle_font = ImageFont.truetype(FONT, 27)
    card_title_font = ImageFont.truetype(FONT_BOLD, 38 if kind == "physical" and line_size > 30 else 32 if kind == "physical" else 35)
    card_line_font = ImageFont.truetype(FONT, line_size)
    width_each = int((width - margin * 2 - gap * (cols - 1)) / cols)
    boxes = {}
    labels_to_draw = []
    max_row = {}
    header_h = 58 if kind == "physical" else 64
    for key, node in nodes.items():
        col, row = positions[key]
        height = header_h + 7 + len(node["fields"]) * line_h + 18
        boxes[key] = [margin + col * (width_each + gap), 0, width_each, height]
        max_row[row] = max(max_row.get(row, 0), height)
    row_y = {}
    y = top
    for row in sorted(max_row):
        row_y[row] = y
        y += max_row[row] + row_gap
    height = max(min_height, y - row_gap + 60)
    image = Image.new("RGB", (width, height), "#FFFFFF")
    draw = ImageDraw.Draw(image)
    draw_grid(draw, width, height)
    text_center(draw, (width / 2, 62), title, title_font, "#172B3A")
    text_center(draw, (width / 2, 123), subtitle, subtitle_font, "#526475")
    for key, box in boxes.items():
        box[1] = row_y[positions[key][1]]
    for parent, child, label in relations:
        if parent not in boxes or child not in boxes:
            continue
        bx1, by1, bw1, bh1 = boxes[parent]
        bx2, by2, bw2, bh2 = boxes[child]
        c1 = (bx1 + bw1 / 2, by1 + bh1 / 2)
        c2 = (bx2 + bw2 / 2, by2 + bh2 / 2)
        if abs(c2[0] - c1[0]) >= abs(c2[1] - c1[1]):
            start = (bx1 + bw1 if c2[0] > c1[0] else bx1, c1[1])
            end = (bx2 if c2[0] > c1[0] else bx2 + bw2, c2[1])
            midx = (start[0] + end[0]) / 2
            points = [start, (midx, start[1]), (midx, end[1]), end]
            label_xy = (midx, (start[1] + end[1]) / 2)
        else:
            start = (c1[0], by1 + bh1 if c2[1] > c1[1] else by1)
            end = (c2[0], by2 if c2[1] > c1[1] else by2 + bh2)
            midy = (start[1] + end[1]) / 2
            points = [start, (start[0], midy), (end[0], midy), end]
            label_xy = ((start[0] + end[0]) / 2, midy)
        draw.line(points, fill="#7E8C99", width=4, joint="curve")
        if label:
            lx, ly = label_xy
            overlaps = any(bx <= lx <= bx + bw and by <= ly <= by + bh for key, (bx, by, bw, bh) in boxes.items() if key not in {parent, child})
            if not overlaps:
                labels_to_draw.append((label_xy, label))
    for key, node in nodes.items():
        draw_card(draw, boxes[key], node, kind, card_line_font, card_title_font, line_h)
    for label_xy, label in labels_to_draw:
        label_font = ImageFont.truetype(FONT_BOLD, 23)
        bb = draw.textbbox((0, 0), label, font=label_font)
        lw, lh = bb[2] - bb[0], bb[3] - bb[1]
        lx, ly = label_xy
        draw.rounded_rectangle((lx - lw / 2 - 7, ly - lh / 2 - 4, lx + lw / 2 + 7, ly + lh / 2 + 5), radius=6, fill="#FFFFFF", outline="#D6DEE5", width=1)
        text_center(draw, label_xy, label, label_font, "#3B4A58")
    legend_y = height - 42
    if kind == "physical":
        legend = "PK — первичный ключ     FK — внешний ключ     UQ — отдельная уникальность     UQ* — часть составного UNIQUE     NULL — значение может отсутствовать"
    else:
        legend = "PK — первичный ключ     FK — внешний ключ     UQ — уникальность     1:1 — один к одному     1:M — один ко многим     M:N — таблица-связка и две связи 1:M"
    text_center(draw, (width / 2, legend_y), legend, ImageFont.truetype(FONT, 22), "#526475")
    image.save(path)
    return image.size


def model_nodes(models, table_names, titles=None, stubs=None):
    titles = titles or {}
    stubs = stubs or {}
    result = {}
    for name in table_names:
        if name in stubs:
            result[name] = {"title": stubs[name][0], "fields": stubs[name][1]}
            continue
        model = models[name]
        result[name] = {
            "title": titles.get(name, name),
            "fields": [{k: v for k, v in field.items() if k in {"column", "type", "flags", "optional"}} for field in model["fields"]],
        }
    return result


def mermaid_relations(models):
    lines = ["erDiagram"]
    for model in models.values():
        for parent, child, cardinality in model["relations"]:
            if cardinality == "1:0..1":
                relation = "||--o|"
            elif cardinality == "1:1":
                relation = "||--||"
            else:
                relation = "||--o{"
            lines.append(f"  {parent} {relation} {child} : relates")
    for table, model in models.items():
        lines.append(f"  {table} {{")
        for field in model["fields"]:
            sqltype = re.sub(r"[^A-Za-z0-9]+", "_", field["type"]).strip("_")
            flags = " ".join(field["flags"])
            lines.append(f"    {sqltype} {field['column']} {flags}".rstrip())
        lines.append("  }")
    return "\n".join(lines) + "\n"


def build_erd_models():
    models = parse_schema()
    title_ru = {
        "seasons": "Сезон", "championships": "Чемпионат", "tracks": "Трасса", "stages": "Этап",
        "drivers": "Пилот", "teams": "Команда", "coaches": "Тренер команды", "team_members": "Состав команды M:N", "cars": "Автомобиль",
        "car_classes": "Класс автомобиля", "applications": "Заявка на участие", "application_statuses": "Статус заявки",
        "stage_results": "Результат этапа", "judge_assignments": "Назначение судьи", "qualification_scores": "Оценка судьи",
        "championship_standings": "Зачёт чемпионата", "users": "Учётная запись",
    }
    logical_specs = {
        "seasons": [("PK", "идентификатор"), ("", "год и название"), ("", "даты начала и окончания")],
        "championships": [("PK", "идентификатор"), ("FK", "сезон"), ("", "название и описание"), ("", "таблица очков и статус")],
        "tracks": [("PK", "идентификатор"), ("", "название, город, адрес"), ("", "длина и покрытие")],
        "stages": [("PK", "идентификатор"), ("FK", "чемпионат и трасса"), ("", "номер и название"), ("", "дата соревнования"), ("", "окно регистрации и лимит"), ("", "статус")],
        "application_statuses": [("PK", "идентификатор"), ("", "код и название"), ("", "порядок сортировки"), ("", "признак активности")],
        "applications": [("PK", "идентификатор"), ("FK", "этап, пилот, автомобиль"), ("FK", "статус заявки"), ("", "стартовый номер"), ("", "подача и решение организатора")],
        "drivers": [("PK", "идентификатор"), ("FK", "учётная запись (необязательно)"), ("", "имя и фамилия"), ("", "лицензия и опыт"), ("", "город и дата рождения")],
        "cars": [("PK", "идентификатор"), ("FK", "владелец-пилот"), ("FK", "класс автомобиля"), ("", "марка, модель и год"), ("", "VIN")],
        "car_classes": [("PK", "идентификатор"), ("", "код и название"), ("", "порядок сортировки"), ("", "признак активности")],
        "stage_results": [("PK", "идентификатор"), ("FK", "этап и заявка"), ("", "итог квалификации"), ("", "место и начисленные очки"), ("", "признак итогового результата")],
        "qualification_scores": [("PK", "идентификатор"), ("FK", "этап и заявка"), ("FK", "судья"), ("", "оценка и причина")],
        "judge_assignments": [("PK", "идентификатор"), ("FK", "этап и судья"), ("", "дата назначения")],
        "teams": [("PK", "идентификатор"), ("FK + UQ", "единственный тренер команды"), ("", "название, город, год основания")],
        "coaches": [("PK", "идентификатор"), ("", "ФИО тренера"), ("", "контакты и опыт")],
        "team_members": [("PK", "команда + пилот"), ("FK", "команда и пилот"), ("", "таблица-связка M:N"), ("", "роль и даты членства")],
        "championship_standings": [("PK", "идентификатор"), ("FK", "чемпионат и пилот"), ("", "сумма очков"), ("", "количество этапов и позиция")],
        "users": [("PK", "идентификатор"), ("", "логин, email и ФИО"), ("", "активность учётной записи")],
    }
    logical_nodes = {key: {"title": title_ru.get(key, key), "fields": logical_specs[key]} for key in logical_specs}
    logical_positions = {
        "seasons": (0, 0), "championships": (1, 0), "stages": (2, 0), "tracks": (3, 0),
        "application_statuses": (0, 1), "applications": (1, 1), "drivers": (2, 1), "cars": (3, 1),
        "car_classes": (0, 2), "stage_results": (1, 2), "qualification_scores": (2, 2), "judge_assignments": (3, 2),
        "teams": (0, 3), "team_members": (1, 3), "championship_standings": (2, 3), "users": (3, 3), "coaches": (0, 4),
    }
    logical_edges = [
        ("seasons", "championships", "1:M"), ("championships", "stages", "1:M"), ("tracks", "stages", "1:M"),
        ("stages", "applications", "1:M"), ("application_statuses", "applications", "1:M"),
        ("drivers", "applications", "1:M"), ("cars", "applications", "1:M"), ("drivers", "cars", "1:M"),
        ("car_classes", "cars", "1:M"), ("stages", "stage_results", "1:M"), ("applications", "stage_results", "1:0..1"),
        ("stages", "qualification_scores", "1:M"), ("applications", "qualification_scores", "1:M"),
        ("users", "qualification_scores", "1:M"), ("stages", "judge_assignments", "1:M"),
        ("users", "judge_assignments", "1:M"), ("teams", "team_members", "1:M"),
        ("drivers", "team_members", "1:M"), ("teams", "coaches", "1:1"), ("championships", "championship_standings", "1:M"),
        ("drivers", "championship_standings", "1:M"), ("users", "drivers", "1:0..1"),
    ]
    emphasized = {("seasons", "championships"), ("championships", "stages"), ("application_statuses", "applications"), ("drivers", "cars"), ("car_classes", "cars"), ("teams", "team_members"), ("drivers", "team_members"), ("teams", "coaches"), ("users", "drivers")}
    logical_display_edges = [(p, c, label if (p, c) in emphasized else "") for p, c, label in logical_edges]
    draw_diagram(ASSETS / "er-logical.png", "Логическая модель данных DriftControl", "Предметные сущности, ключевые атрибуты и связи", logical_nodes, logical_positions, logical_display_edges, kind="logical", width=3200, cols=4, margin=70, gap=65, top=180, row_gap=55, line_size=27, line_h=36, min_height=1860)

    # A single complete physical ERD: every Prisma model (and therefore every
    # PostgreSQL table) appears exactly once. Related tables are placed nearby.
    physical_order = [
        "users", "roles", "permissions", "role_permissions", "user_roles", "user_settings",
        "refresh_tokens", "audit_log", "emergency_access_requests", "seasons", "championships", "stages",
        "tracks", "teams", "coaches", "drivers", "team_members", "cars", "car_classes",
        "application_statuses", "applications", "stage_results", "judge_assignments", "qualification_scores", "championship_standings",
        "import_jobs", "import_rows", "dba_metrics_history", "dba_maintenance_jobs", "dba_backups",
    ]
    if set(physical_order) != set(models):
        missing = sorted(set(models) - set(physical_order))
        unknown = sorted(set(physical_order) - set(models))
        raise ValueError(f"Physical ERD table list does not match Prisma models; missing={missing}, unknown={unknown}")
    physical_nodes = model_nodes(models, physical_order)
    physical_positions = {table: (index % 6, index // 6) for index, table in enumerate(physical_order)}
    physical_edges = [(parent, child, "") for model in models.values() for parent, child, _ in model["relations"]]
    draw_diagram(
        ASSETS / "er-physical.png",
        "Физическая модель базы данных DriftControl",
        f"Все {len(models)} таблиц PostgreSQL: поля, типы данных, ключи и связи",
        physical_nodes, physical_positions, physical_edges,
        width=6000, cols=6, margin=80, gap=40, top=190, row_gap=60,
        line_size=29, line_h=38, min_height=0,
    )

    logical_mmd = ["erDiagram"]
    for parent, child, card in logical_edges:
        marker = "||--o|" if card == "1:0..1" else "||--||" if card == "1:1" else "||--o{"
        logical_mmd.append(f"  {parent} {marker} {child} : {card}")
    (DIAGRAMS / "ER_logical.mmd").write_text("\n".join(logical_mmd) + "\n", encoding="utf-8")
    physical_mmd = mermaid_relations(models)
    (DIAGRAMS / "ER_physical.mmd").write_text(physical_mmd, encoding="utf-8")
    (DIAGRAMS / "ER_full.mmd").write_text(physical_mmd, encoding="utf-8")
    (DIAGRAMS / "ER_diagram.mmd").write_text("\n".join(logical_mmd) + "\n", encoding="utf-8")
    (DIAGRAMS / "ER_diagram.md").write_text(
        "# ER-модели базы данных DriftControl\n\n"
        "Модель подготовлена в двух уровнях: логическая отражает сущности и связи предметной области, физическая показывает таблицы PostgreSQL, их поля, типы и ключи.\n\n"
        "## Логическая модель\n\n![Логическая ER-модель](../../delivery/assets/er-logical.png)\n\nИсходник: [ER_logical.mmd](ER_logical.mmd).\n\n"
        "## Физическая модель\n\nНа диаграмме представлены все таблицы PostgreSQL, физические имена столбцов, типы данных, ключи и связи.\n\n"
        "![Полная физическая ER-модель](../../delivery/assets/er-physical.png)\n\n"
        "Полный исходник: [ER_physical.mmd](ER_physical.mmd); схема таблиц приложения: [schema.prisma](../../packages/db/prisma/schema.prisma).\n",
        encoding="utf-8",
    )
    (DIAGRAMS / "ER_models.md").write_text(
        "# ER-модели DriftControl\n\n"
        "Логическая модель показывает сущности предметной области автомобильных соревнований, связи и ключевые атрибуты. Физическая модель показывает реализованные таблицы PostgreSQL, физические имена столбцов, типы данных и обозначения PK/FK/UQ.\n\n"
        "- Логическая диаграмма: `delivery/assets/er-logical.png`.\n"
        "- Полная физическая ER-диаграмма: `delivery/assets/er-physical.png`.\n\n"
        "Типы и поля читаются из `packages/db/prisma/schema.prisma` и SQL-миграций. `ImportRow.stage_id`, `driver_id` и `car_id` сохраняются как данные предварительного импорта и намеренно не имеют внешних ключей. В `emergency_access_requests` идентификаторы инициатора и согласующего также не объявлены внешними ключами в текущей схеме.\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    build_erd_models()
