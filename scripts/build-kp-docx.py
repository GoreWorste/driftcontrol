"""Сборка Word-документа «Вариант темы КП» из Markdown."""
from __future__ import annotations

import re
import sys
from pathlib import Path

from docx import Document
from docx.shared import Cm, Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH


def configure_document(doc: Document) -> None:
    section = doc.sections[0]
    section.top_margin = Cm(2)
    section.bottom_margin = Cm(2)
    section.left_margin = Cm(3)
    section.right_margin = Cm(1.5)

    normal = doc.styles["Normal"]
    normal.font.name = "Times New Roman"
    normal.font.size = Pt(14)
    pf = normal.paragraph_format
    pf.line_spacing = 1.15
    pf.space_after = Pt(6)

    for level in range(1, 4):
        h = doc.styles[f"Heading {level}"]
        h.font.name = "Times New Roman"
        h.font.bold = True
        h.font.size = Pt(16 - level)


def add_paragraph(doc: Document, text: str, style: str | None = None) -> None:
    text = text.strip()
    if not text:
        return
    text = re.sub(r"\*\*(.+?)\*\*", r"\1", text)
    text = text.replace("`", "")
    doc.add_paragraph(text, style=style)


def convert_md_to_docx(md_path: Path, out_path: Path) -> None:
    lines = md_path.read_text(encoding="utf-8").splitlines()
    doc = Document()
    configure_document(doc)

    for raw in lines:
        line = raw.rstrip()
        if not line.strip():
            continue
        if line.strip() == "---":
            continue
        if line.startswith("# "):
            title = line[2:].strip()
            p = doc.add_paragraph()
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            run = p.add_run(title)
            run.bold = True
            run.font.size = Pt(16)
            run.font.name = "Times New Roman"
            continue
        if line.startswith("## "):
            doc.add_heading(line[3:].strip(), level=1)
            continue
        if line.startswith("### "):
            doc.add_heading(line[4:].strip(), level=2)
            continue
        if line.startswith("|") and re.match(r"^\|\s*[-:]+", line):
            continue
        if line.startswith("|"):
            cells = [c.strip() for c in line.strip("|").split("|")]
            add_paragraph(doc, " — ".join(cells))
            continue
        if line.startswith("- "):
            add_paragraph(doc, line[2:], style="List Bullet")
            continue
        if re.match(r"^\d+\.\s", line):
            add_paragraph(doc, line, style="List Number")
            continue
        if line.startswith("*") and line.endswith("*"):
            add_paragraph(doc, line.strip("*"))
            continue
        add_paragraph(doc, line)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    doc.save(out_path)


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    md = root / "docs" / "DriftControl_Вариант_темы_КП.md"
    if not md.exists():
        print(f"Не найден файл: {md}", file=sys.stderr)
        return 1

    outputs = [
        root / "docs" / "DriftControl_Variant_temy_KP.docx",
        Path(r"c:\Users\hellt\Downloads") / "DriftControl_Variant_temy_KP.docx",
    ]
    for out in outputs:
        convert_md_to_docx(md, out)
        print(f"Создан: {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
