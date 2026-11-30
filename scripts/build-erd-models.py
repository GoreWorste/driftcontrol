"""Build readable logical and physical ER diagrams from the Prisma schema."""
from pathlib import Path
from heapq import heappop, heappush
from typing import NamedTuple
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


class Relation(NamedTuple):
    parent: str
    child: str
    parent_end: str
    child_end: str
    foreign_key: str


KEY_LINKS = {
    ("coaches", "teams"): "#864516",
    ("teams", "team_members"): "#17685D",
    ("drivers", "team_members"): "#17685D",
    ("drivers", "cars"): "#254E85",
}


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
        normalized_relations = []
        for line in body.splitlines():
            m = re.match(r'\s*\w+\s+(\w+)\??\s+@relation\((?:"[^"]+",\s*)?fields:\s*\[([^\]]+)\]', line)
            if not m:
                continue
            target_model, field_list = m.groups()
            local_fields = [v.strip() for v in field_list.split(",")]
            scalars = [next(item for item in fields if item["field"] == field) for field in local_fields]
            for scalar in scalars:
                scalar["flags"].append("FK")
            unique_fk = any(set(local_fields) == s for s in unique_sets) or (
                len(local_fields) == 1 and any(f["field"] == local_fields[0] and ("@unique" in f["attrs"] or "@id" in f["attrs"]) for f in fields)
            ) or set(local_fields) == composite_pk
            normalized_relations.append(Relation(
                model_to_table[target_model], table_name,
                "0..1" if any(field["optional"] for field in scalars) else "1",
                "0..1" if unique_fk else "0..N",
                ", ".join(field["column"] for field in scalars),
            ))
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
    draw.text((x - (box[2] + box[0]) / 2, y - (box[3] + box[1]) / 2), value, font=font, fill=fill)


def draw_grid(draw, width, height):
    for x in range(32, width, 40):
        draw.line((x, 0, x, height), fill="#F1F4F7", width=1)
    for y in range(32, height, 40):
        draw.line((0, y, width, y), fill="#F1F4F7", width=1)


def draw_card(draw, box, node, kind, small_font, bold_font, line_h, bridge=False):
    x, y, w, h = box
    header = "#17685D" if bridge else "#245B7A"
    border = "#17685D" if bridge else "#9FB1C1"
    draw.rounded_rectangle((x, y, x + w, y + h), radius=12, fill="#FFFFFF", outline=border, width=4 if bridge else 3)
    header_h = 58 if kind == "physical" else 64
    draw.rounded_rectangle((x, y, x + w, y + header_h), radius=12, fill=header)
    draw.rectangle((x, y + header_h - 13, x + w, y + header_h), fill=header)
    draw.text((x + 20, y + 7), node["title"], font=bold_font, fill="#FFFFFF")
    if bridge:
        draw.text((x + w - 20, y + 11), "M:N", anchor="rt", font=bold_font, fill="#FFFFFF")
    fields = node["fields"]
    if kind == "physical":
        name_x = x + 19
        type_x = x + int(w * 0.52)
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
        if bridge:
            yy = y + header_h + 6 + len(fields) * line_h
            draw.text((name_x, yy), "Составной PK (team_id, driver_id)", font=small_font, fill=header)
    else:
        for i, item in enumerate(fields):
            yy = y + header_h + 6 + i * line_h
            if i % 2 == 1:
                draw.rectangle((x + 4, yy - 1, x + w - 4, yy + line_h - 2), fill="#F5F8FA")
            key, value = item
            if key:
                tag_color = {"PK": "#9A6700", "FK": "#176B54", "UQ": "#6941A5"}.get(key, "#566")
                draw.text((x + 16, yy + 1), key, font=small_font, fill=tag_color)
                offset = max(82, int(draw.textlength(key, font=small_font)) + 29)
                draw.text((x + offset, yy + 1), value, font=small_font, fill="#233244")
            else:
                draw.text((x + 16, yy + 1), value, font=small_font, fill="#233244")


GRID = 20
LEAD = 3
NEIGHBORS = ((1, 0), (0, 1), (-1, 0), (0, -1))


def ports(box, top):
    x, y, w, h = box
    for offset in range(3, h - 2):
        yield (x, y + offset), (x - LEAD, y + offset)
        yield (x + w, y + offset), (x + w + LEAD, y + offset)
    for offset in range(3, w - 2):
        if y > top:
            yield (x + offset, y), (x + offset, y - LEAD)
        yield (x + offset, y + h), (x + offset, y + h + LEAD)


def route_link(starts, ends, bounds, blocked, used_steps, used_points):
    goal_x = [p[0] for p in ends]
    goal_y = [p[1] for p in ends]
    xmin, xmax, ymin, ymax = min(goal_x), max(goal_x), min(goal_y), max(goal_y)

    def heuristic(x, y):
        return 10 * (max(xmin - x, x - xmax, 0) + max(ymin - y, y - ymax, 0))

    queue, distance, previous = [], {}, {}
    for (x, y), (edge_x, edge_y) in starts.items():
        direction = NEIGHBORS.index(((x - edge_x) // LEAD, (y - edge_y) // LEAD))
        state = (x, y, direction)
        distance[state] = 0
        heappush(queue, (heuristic(x, y), 0, state))
    while queue:
        _, cost, state = heappop(queue)
        if distance[state] != cost:
            continue
        x, y, direction = state
        if (x, y) in ends:
            points = [ends[(x, y)], (x, y)]
            while state in previous:
                state = previous[state]
                points.append(state[:2])
            points.append(starts[state[:2]])
            return list(reversed(points))
        for nd, (dx, dy) in enumerate(NEIGHBORS):
            nx, ny = x + dx, y + dy
            if not (1 <= nx < bounds[0] and bounds[1] <= ny <= bounds[2]):
                continue
            if (nx, ny) in blocked or ((x, y), (nx, ny)) in used_steps:
                continue
            next_state = (nx, ny, nd)
            new_cost = cost + 10 + (25 if nd != direction else 0) + (55 if (nx, ny) in used_points else 0)
            if new_cost < distance.get(next_state, float("inf")):
                distance[next_state] = new_cost
                previous[next_state] = state
                heappush(queue, (new_cost + heuristic(nx, ny), new_cost, next_state))
    raise ValueError("No connector route found")


def connect_tables(boxes, relations, width, top, bottom):
    reserved = {key: [] for key in boxes}
    blocked = {
        (px, py)
        for x, y, w, h in boxes.values()
        for px in range(x - LEAD + 1, x + w + LEAD)
        for py in range(y - LEAD + 1, y + h + LEAD)
    }
    routes, used_steps, used_points = {}, set(), set()

    def register(relation, points):
        routes[relation] = points
        reserved[relation.parent].append(points[0])
        reserved[relation.child].append(points[-1])
        for (x, y), (end_x, end_y) in zip(points, points[1:]):
            dx, dy = (end_x > x) - (end_x < x), (end_y > y) - (end_y < y)
            while (x, y) != (end_x, end_y):
                nxt = (x + dx, y + dy)
                used_steps.update((((x, y), nxt), (nxt, (x, y))))
                used_points.add(nxt)
                x, y = nxt

    ordinary = []
    for relation in relations:
        if (relation.parent, relation.child) not in KEY_LINKS:
            ordinary.append(relation)
            continue
        first_x, _, first_w, _ = boxes[relation.parent]
        second_x, _, second_w, _ = boxes[relation.child]
        y = top + 2
        start_x, end_x = (first_x + first_w, second_x) if first_x < second_x else (first_x, second_x + second_w)
        direction = 1 if start_x < end_x else -1
        register(relation, [(start_x, y), (start_x + direction * LEAD, y),
                            (end_x - direction * LEAD, y), (end_x, y)])

    def candidates(key):
        return {
            lead: edge for edge, lead in ports(boxes[key], top)
            if lead not in blocked and lead not in used_points
            and all(abs(edge[0] - x) + abs(edge[1] - y) >= 4 for x, y in reserved[key])
        }

    def distance_between(relation):
        x1, y1, _, _ = boxes[relation.parent]
        x2, y2, _, _ = boxes[relation.child]
        return abs(x1 - x2) + abs(y1 - y2)

    for relation in sorted(ordinary, key=distance_between):
        points = route_link(candidates(relation.parent), candidates(relation.child),
                            (width, top, bottom), blocked, used_steps, used_points)
        register(relation, points)
    return routes


def draw_diagram(path, title, subtitle, nodes, positions, relations, kind, width, cols, line_size, line_h):
    title_font = ImageFont.truetype(FONT_BOLD, 56)
    subtitle_font = ImageFont.truetype(FONT, 31)
    card_title_font = ImageFont.truetype(FONT_BOLD, 36 if kind == "physical" else 32)
    card_line_font = ImageFont.truetype(FONT, line_size)
    label_font = ImageFont.truetype(FONT_BOLD, 23)
    width_units = width // GRID
    gap, row_gap, top = 9, 9, 15
    width_each = (width_units - 8 - gap * (cols - 1)) // cols
    margin = (width_units - (width_each * cols + gap * (cols - 1))) // 2
    boxes = {}
    max_row = {}
    header_h = 58 if kind == "physical" else 64
    for key, node in nodes.items():
        col, row = positions[key]
        field_rows = len(node["fields"]) + (kind == "physical" and key == "team_members")
        height = (header_h + 7 + field_rows * line_h + 18 + GRID - 1) // GRID
        boxes[key] = [margin + col * (width_each + gap), 0, width_each, height]
        max_row[row] = max(max_row.get(row, 0), height)
    row_y = {}
    y = top
    for row in sorted(max_row):
        row_y[row] = y
        y += max_row[row] + row_gap
    bottom = y - 1
    height = (bottom + 6) * GRID
    for key, box in boxes.items():
        box[1] = row_y[positions[key][1]]
    routes = connect_tables(boxes, relations, width_units, top, bottom)
    image = Image.new("RGB", (width, height), "#FFFFFF")
    draw = ImageDraw.Draw(image)
    draw_grid(draw, width, height)
    text_center(draw, (width / 2, 62), title, title_font, "#172B3A")
    text_center(draw, (width / 2, 129), subtitle, subtitle_font, "#526475")

    def center_x(table):
        x, _, w, _ = boxes[table]
        return (x + w / 2) * GRID

    def callout(start, end, text, color):
        x1, x2 = center_x(start), center_x(end)
        y = top * GRID - 38
        draw.line([(x1, y + 18), (x1, y), (x2, y), (x2, y + 18)], fill=color, width=4)
        cx = (x1 + x2) / 2
        tw = draw.textlength(text, font=subtitle_font) / 2 + 19
        draw.rounded_rectangle((cx - tw, y - 21, cx + tw, y + 21), radius=10, fill="#FFFFFF", outline=color, width=2)
        text_center(draw, (cx, y), text, subtitle_font, color)

    callout("teams", "drivers", "M:N   Многие ко многим через team_members", "#17685D")
    for a, b, label in (("coaches", "teams", "1:1"), ("drivers", "cars", "1:M")):
        mid = (center_x(a) + center_x(b)) / 2
        text_center(draw, (mid, top * GRID - 37), label, subtitle_font, KEY_LINKS[a, b])

    link_order = sorted(routes, key=lambda r: (r.parent, r.child) in KEY_LINKS)
    for relation in link_order:
        color = KEY_LINKS.get((relation.parent, relation.child), "#77899A")
        points = [(x * GRID, y * GRID) for x, y in routes[relation]]
        thickness = 7 if (relation.parent, relation.child) in KEY_LINKS else 4
        draw.line(points, fill="#FFFFFF", width=thickness + 8, joint="curve")
        draw.line(points, fill=color, width=thickness, joint="curve")
    for key, node in nodes.items():
        draw_card(draw, [value * GRID for value in boxes[key]], node, kind,
                  card_line_font, card_title_font, line_h, bridge=key == "team_members")
    for relation in link_order:
        color = KEY_LINKS.get((relation.parent, relation.child), "#425668")
        points = routes[relation]
        for position, lead, label in ((points[0], points[1], relation.parent_end),
                                      (points[-1], points[-2], relation.child_end)):
            lx, ly = ((a + (b - a) * 0.58) * GRID for a, b in zip(position, lead))
            half_width = draw.textlength(label, font=label_font) / 2 + 7
            draw.rounded_rectangle((lx - half_width, ly - 15, lx + half_width, ly + 15),
                                   radius=6, fill="#FFFFFF", outline=color, width=2)
            text_center(draw, (lx, ly), label, label_font, color)
    legend_font = ImageFont.truetype(FONT, 29)
    text_center(draw, (width / 2, height - 82),
                "Кратность у концов линий     1 — ровно одна     0..1 — не более одной     0..N — любое число записей",
                legend_font, "#425668")
    legend = "PK — первичный ключ     FK — внешний ключ     UQ — уникальность"
    if kind == "physical":
        legend += "     UQ* — часть составного UNIQUE     NULL — необязательное поле"
    text_center(draw, (width / 2, height - 40), legend, legend_font, "#425668")
    image.save(path)
    return image.size


def mermaid_relations(relations):
    lines = [
        "erDiagram",
        "  direction LR",
        "  %% M:N между teams и drivers раскрывается через team_members.",
    ]
    for parent, child, left, right, foreign_key in relations:
        left_marker = {"1": "||", "0..1": "|o"}[left]
        right_marker = {"1": "||", "0..1": "o|", "0..N": "o{"}[right]
        tag = f"M:N / {foreign_key}" if child == "team_members" else foreign_key
        lines.append(f'  {parent} {left_marker}--{right_marker} {child} : "{tag}"')
    return lines


def physical_mermaid(models, relations):
    lines = mermaid_relations(relations)
    for table, model in models.items():
        lines.append(f"  {table} {{")
        for field in model["fields"]:
            sqltype = re.sub(r"[^A-Za-z0-9]+", "_", field["type"]).strip("_")
            flags = ", ".join("UK" if flag == "UQ" else flag for flag in field["flags"] if flag != "UQ*")
            notes = [note for condition, note in (("UQ*" in field["flags"], "part of compound UNIQUE"), (field["optional"], "NULL")) if condition]
            annotation = f' "{", ".join(notes)}"' if notes else ""
            lines.append(f"    {sqltype} {field['column']} {flags}{annotation}".rstrip())
        lines.append("  }")
    return "\n".join(lines) + "\n"


def build_erd_models():
    models = parse_schema()
    physical_edges = [relation for model in models.values() for relation in model["relations"]]
    title_ru = {
        "seasons": "Сезон", "championships": "Чемпионат", "tracks": "Трасса", "stages": "Этап",
        "drivers": "Пилот", "teams": "Команда", "coaches": "Тренер", "team_members": "Состав команды", "cars": "Автомобиль",
        "car_classes": "Класс автомобиля", "applications": "Заявка на участие", "application_statuses": "Статус заявки",
        "stage_results": "Результат этапа", "judge_assignments": "Назначение судьи", "qualification_scores": "Оценка судьи",
        "championship_standings": "Зачёт чемпионата", "users": "Учётная запись",
    }
    logical_specs = {
        "seasons": [("PK", "идентификатор"), ("", "год и название"), ("", "даты начала и окончания")],
        "championships": [("PK", "идентификатор"), ("FK", "сезон"), ("", "название и описание"), ("", "таблица очков и статус")],
        "tracks": [("PK", "идентификатор"), ("", "название, город, адрес"), ("", "длина и покрытие")],
        "stages": [("PK", "идентификатор"), ("FK", "чемпионат и трасса"), ("", "номер и название"), ("", "дата соревнования и публикация расписания"), ("", "окно регистрации и лимит"), ("", "статус")],
        "application_statuses": [("PK", "идентификатор"), ("", "код и название"), ("", "порядок сортировки"), ("", "признак активности")],
        "applications": [("PK", "идентификатор"), ("FK", "этап, пилот, автомобиль"), ("FK", "статус заявки"), ("", "стартовый номер"), ("", "подача и решение организатора")],
        "drivers": [("PK", "идентификатор"), ("FK", "учётная запись (необязательно)"), ("", "имя и фамилия"), ("", "лицензия и опыт"), ("", "город и дата рождения")],
        "cars": [("PK", "идентификатор"), ("FK", "владелец-пилот"), ("FK", "класс автомобиля"), ("", "марка, модель и год"), ("", "VIN")],
        "car_classes": [("PK", "идентификатор"), ("", "код и название"), ("", "порядок сортировки"), ("", "признак активности")],
        "stage_results": [("PK", "идентификатор"), ("FK", "этап и заявка"), ("", "итог квалификации"), ("", "место и начисленные очки"), ("", "признак итогового результата")],
        "qualification_scores": [("PK", "идентификатор"), ("FK", "этап и заявка"), ("FK", "судья"), ("", "оценка и причина")],
        "judge_assignments": [("PK", "идентификатор"), ("FK", "этап и судья"), ("", "дата назначения")],
        "teams": [("PK", "идентификатор"), ("FK + UQ", "тренер команды"), ("", "название, город, год основания")],
        "coaches": [("PK", "идентификатор"), ("", "ФИО тренера"), ("", "контакты и опыт")],
        "team_members": [("PK, FK", "код команды (team_id)"), ("PK, FK", "код пилота (driver_id)"), ("", "составной PK из двух кодов"), ("", "роль и даты членства")],
        "championship_standings": [("PK", "идентификатор"), ("FK", "чемпионат и пилот"), ("", "сумма очков"), ("", "количество этапов и позиция")],
        "users": [("PK", "идентификатор"), ("", "логин, email и ФИО"), ("", "активность учётной записи")],
    }
    logical_nodes = {key: {"title": title_ru.get(key, key), "fields": logical_specs[key]} for key in logical_specs}
    logical_positions = {
        "coaches": (0, 0), "teams": (1, 0), "team_members": (2, 0), "drivers": (3, 0), "cars": (4, 0),
        "application_statuses": (0, 1), "applications": (2, 1), "users": (3, 1), "car_classes": (4, 1),
        "stage_results": (0, 2), "qualification_scores": (1, 2), "judge_assignments": (2, 2), "stages": (3, 2), "tracks": (4, 2),
        "seasons": (1, 3), "championships": (2, 3), "championship_standings": (3, 3),
    }
    logical_edges = [
        # A result belongs to the same stage as its application. That rule,
        # together with UNIQUE(stage_id, application_id), gives at most one result.
        relation._replace(child_end="0..1") if (relation.parent, relation.child) == ("applications", "stage_results") else relation
        for relation in physical_edges if relation.parent in logical_nodes and relation.child in logical_nodes
    ]
    draw_diagram(
        ASSETS / "er-logical.png", "Логическая ER-диаграмма DriftControl",
        "Сущности соревнований, их атрибуты и кратность связей",
        logical_nodes, logical_positions, logical_edges,
        kind="logical", width=3600, cols=5, line_size=27, line_h=37,
    )

    # A single complete physical ERD: every Prisma model (and therefore every
    # PostgreSQL table) appears exactly once. Related tables are placed nearby.
    physical_order = [
        "coaches", "teams", "team_members", "drivers", "cars", "car_classes",
        "permissions", "role_permissions", "roles", "user_roles", "users", "refresh_tokens",
        "dba_metrics_history", "dba_maintenance_jobs", "import_rows", "import_jobs", "user_settings", "audit_log",
        "dba_backups", "emergency_access_requests", "championship_standings", "championships", "stages", "tracks",
        "application_statuses", "seasons", "applications", "stage_results", "qualification_scores", "judge_assignments",
    ]
    if set(physical_order) != set(models):
        missing = sorted(set(models) - set(physical_order))
        unknown = sorted(set(physical_order) - set(models))
        raise ValueError(f"Physical ERD table list does not match Prisma models; missing={missing}, unknown={unknown}")
    physical_nodes = {name: {"title": name, "fields": models[name]["fields"]} for name in physical_order}
    physical_positions = {table: (index % 6, index // 6) for index, table in enumerate(physical_order)}
    draw_diagram(
        ASSETS / "er-physical.png",
        "Физическая ER-диаграмма DriftControl",
        f"{len(models)} таблиц PostgreSQL с типами столбцов, ключами и кратностью связей",
        physical_nodes, physical_positions, physical_edges,
        kind="physical", width=6000, cols=6, line_size=31, line_h=39,
    )

    logical_mmd = mermaid_relations(logical_edges)
    (DIAGRAMS / "ER_logical.mmd").write_text("\n".join(logical_mmd) + "\n", encoding="utf-8")
    physical_mmd = physical_mermaid(models, physical_edges)
    (DIAGRAMS / "ER_physical.mmd").write_text(physical_mmd, encoding="utf-8")
    (DIAGRAMS / "ER_full.mmd").write_text(physical_mmd, encoding="utf-8")
    (DIAGRAMS / "ER_diagram.mmd").write_text("\n".join(logical_mmd) + "\n", encoding="utf-8")
    examples = (
        "## Три типа связей\n\n"
        "| Тип | Пример на обеих диаграммах |\n"
        "| --- | --- |\n"
        "| 1:1 | У команды ровно один тренер. Тренер закреплён максимум за одной командой. |\n"
        "| 1:M | У автомобиля один пилот-владелец. У пилота может быть несколько автомобилей. |\n"
        "| M:N | Команды и пилоты соединены двумя линиями через `team_members`. У команды может быть несколько пилотов, у пилота — несколько команд. |\n\n"
        "В `team_members` хранятся внешние ключи `team_id → teams.id` и `driver_id → drivers.id`. "
        "Пара `(team_id, driver_id)` образует составной первичный ключ.\n\n"
    )
    (DIAGRAMS / "ER_diagram.md").write_text(
        "# ER-модели базы данных DriftControl\n\n"
        "Логическая модель отражает сущности и связи предметной области. Физическая показывает таблицы PostgreSQL, их поля, типы и ключи.\n\n"
        + examples +
        "## Логическая модель\n\n![Логическая ER-модель](../../delivery/assets/er-logical.png)\n\nИсходник: [ER_logical.mmd](ER_logical.mmd).\n\n"
        "## Физическая модель\n\nНа диаграмме представлены все таблицы PostgreSQL, физические имена столбцов, типы данных, ключи и связи.\n\n"
        "![Полная физическая ER-модель](../../delivery/assets/er-physical.png)\n\n"
        "Полный исходник: [ER_physical.mmd](ER_physical.mmd); схема таблиц приложения: [schema.prisma](../../packages/db/prisma/schema.prisma).\n",
        encoding="utf-8",
    )
    (DIAGRAMS / "ER_models.md").write_text(
        "# ER-модели DriftControl\n\n"
        "Логическая модель показывает сущности предметной области автомобильных соревнований, связи и ключевые атрибуты. Физическая модель показывает реализованные таблицы PostgreSQL, физические имена столбцов, типы данных и обозначения PK/FK/UQ.\n\n"
        + examples +
        "- Логическая диаграмма: `delivery/assets/er-logical.png`.\n"
        "- Полная физическая ER-диаграмма: `delivery/assets/er-physical.png`.\n\n"
        "Типы и поля читаются из `packages/db/prisma/schema.prisma` и SQL-миграций. `ImportRow.stage_id`, `driver_id` и `car_id` сохраняются как данные предварительного импорта и намеренно не имеют внешних ключей. В `emergency_access_requests` идентификаторы инициатора и согласующего также не объявлены внешними ключами в текущей схеме.\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    build_erd_models()
