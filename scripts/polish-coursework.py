from pathlib import Path
from docx import Document
from docx.oxml.ns import qn
from docx.shared import RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.text.paragraph import Paragraph
import json,re
path=Path(__file__).resolve().parents[1]/'delivery/Poyasnitelnaya_zapiska_DriftControl.docx'
doc=Document(path)
for style in doc.styles:
    for node in list(style.element.iter(qn('w:pBdr'))):node.getparent().remove(node)
for name in ['Normal','Title','Heading 1','Heading 2','Heading 3']:
    style=doc.styles[name];style.font.name='Times New Roman';style.font.color.rgb=RGBColor(0,0,0)
    fonts=style.element.get_or_add_rPr().get_or_add_rFonts()
    for key in list(fonts.attrib):del fonts.attrib[key]
    for key in ['ascii','hAnsi','eastAsia','cs']:fonts.set(qn('w:'+key),'Times New Roman')
doc.styles['Normal'].font.bold=False
for p in doc.paragraphs:
    for border in list(p._p.iter(qn('w:pBdr'))):border.getparent().remove(border)
source=path.parents[1]/'documentations/pz/04_Itogovaya_zapiska.md'
text=source.read_text(encoding='utf-8')
for p in list(doc.paragraphs):
    replacement=None
    if p.text.startswith('Функциональные требования включают'):
        replacement='Программа должна предоставлять связанные реестры, CRUD заявок, ролевой доступ, аудит, отчёты и резервные копии. Требуются транзакционность, серверная валидация, ограничения времени запросов, постраничная выдача и воспроизводимые миграции. Целостность проверяется через API и прямые SQL-запросы; эксплуатационные показатели уточняются на целевом объёме данных.'
    if p.text.startswith('Нефункциональные требования предусматривают'):
        text=text.replace(p.text+'\n','');p._p.getparent().remove(p._p);continue
    if p.text.startswith('При редактировании и отзыве блокируется'):
        replacement='Редактирование и отзыв блокируют строку заявки. Интеграционный тест инициирует исключение после записи аудита и подтверждает полный откат. SAVEPOINT позволяет проверить запреты изменения журнала и недопустимой оценки.'
    if replacement:text=text.replace(p.text,replacement);p.text=replacement
    if p.text.startswith('Время протокола UTC:'):
        filename=re.search(r'delivery/([\w-]+\.json)',p.text)
        if filename:
            data=json.loads((path.parent/filename.group(1)).read_text(encoding='utf-8'))
            p.text=f"Время протокола UTC: {data['date']}. Исходный файл: delivery/{filename.group(1)}."
for table_index,table in enumerate(doc.tables):
    if table_index>7:
        previous=table._tbl.getprevious()
        if previous is not None and previous.tag==qn('w:p'):
            Paragraph(previous,doc).paragraph_format.page_break_before=False
    for index,row in enumerate(table.rows):
        for cell in row.cells:
            for p in cell.paragraphs:
                p.paragraph_format.alignment=WD_ALIGN_PARAGRAPH.LEFT
                p.paragraph_format.keep_with_next=index < len(table.rows)-1
source.write_text(text,encoding='utf-8')
doc.save(path)
print('Title border removed; fonts normalized')
