from pathlib import Path

from docx import Document
from docx.shared import Pt

md_path = Path(__file__).with_name("DriftControl_Вариант_темы_КП.md")
out_path = Path(__file__).with_name("DriftControl_Вариант_темы_КП.docx")

md = md_path.read_text(encoding="utf-8")
doc = Document()
style = doc.styles["Normal"]
style.font.name = "Times New Roman"
style.font.size = Pt(12)

for line in md.splitlines():
    if not line.strip():
        doc.add_paragraph("")
        continue
    if line.startswith("# "):
        doc.add_heading(line[2:].strip(), level=0)
        continue
    if line.startswith("## "):
        doc.add_heading(line[3:].strip(), level=1)
        continue
    if line.startswith("### "):
        doc.add_heading(line[4:].strip(), level=2)
        continue
    if line.startswith("|") and "|" in line[1:]:
        if set(line.replace("|", "").strip()) <= set("-: "):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        doc.add_paragraph(" | ".join(cells))
        continue
    if line.startswith("- "):
        doc.add_paragraph(line[2:], style="List Bullet")
        continue
    doc.add_paragraph(line)

doc.save(out_path)
print(out_path)
