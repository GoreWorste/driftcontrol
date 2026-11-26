from pathlib import Path
from docx import Document
from docx.shared import Cm,Pt
from docx.text.paragraph import Paragraph
from docx.oxml.ns import qn
root=Path(__file__).resolve().parents[1]
path=root/'delivery/Poyasnitelnaya_zapiska_DriftControl.docx'
doc=Document(path);remove=False
for element in list(doc.element.body):
    if element.tag==qn('w:p') and Paragraph(element,doc).text=='Приложение Г Листинги ключевых механизмов':remove=True
    if remove and element.tag!=qn('w:sectPr'):doc.element.body.remove(element)
doc.add_heading('Приложение Г Листинги ключевых механизмов',1)
sql_path='packages/db/prisma/migrations/20261027000000_integrity/migration.sql'
sql=(root/sql_path).read_text(encoding='utf-8').split('CREATE OR REPLACE FUNCTION trg_result_stage_consistency')[0]
api_path='apps/api/src/applications/applications.service.ts'
api=(root/api_path).read_text(encoding='utf-8').split('  async create(',1)[1].split('  private async ownEditable',1)[0]
api='  async create('+api
server_path='apps/reports/src/server.cjs'
for title,filename,text in [('Серверная проверка регистрации',sql_path,sql),('Метод создания заявки и записи аудита',api_path,api),('Дополнительный сервис отчётности',server_path,(root/server_path).read_text(encoding='utf-8'))]:
    doc.add_heading(title,2);doc.add_paragraph('Файл '+filename)
    for line in text.strip().splitlines():
        p=doc.add_paragraph();p.paragraph_format.first_line_indent=Cm(0);p.paragraph_format.line_spacing=1.0;p.paragraph_format.space_after=Pt(0)
        r=p.add_run(line);r.font.name='Consolas';r.font.size=Pt(8)

def section(relative, start, end):
    lines=(root/relative).read_text(encoding='utf-8').splitlines()
    first=next(i for i,line in enumerate(lines) if start in line)
    last=next(i for i,line in enumerate(lines[first+1:],first+1) if end in line)
    return '\n'.join(lines[first:last]).strip()

snippets=[
    ('Жизненный цикл этапа и атомарный пересчёт результатов','apps/api/src/stages/stages.service.ts',section('apps/api/src/stages/stages.service.ts','  async create(input:','  async findAll()')),
    ('Судейские оценки и исправление результата после закрытия','apps/api/src/judging/judging.service.ts',section('apps/api/src/judging/judging.service.ts','  async saveScore(input:','  private async rebuildStandings')),
    ('Предпросмотр CSV и атомарное фоновое применение','apps/api/src/imports/imports.service.ts',section('apps/api/src/imports/imports.service.ts','  async preview(ownerId:','  private async validateStaged')),
    ('Ограничение SQL для аудируемой правки оценки','packages/db/prisma/migrations/20261102040000_chief_score_revision/migration.sql',(root/'packages/db/prisma/migrations/20261102040000_chief_score_revision/migration.sql').read_text(encoding='utf-8')),
]
for title,filename,text in snippets:
    doc.add_heading(title,2);doc.add_paragraph('Файл '+filename)
    for line in text.splitlines():
        p=doc.add_paragraph();p.paragraph_format.first_line_indent=Cm(0);p.paragraph_format.line_spacing=1.0;p.paragraph_format.space_after=Pt(0)
        r=p.add_run(line);r.font.name='Consolas';r.font.size=Pt(8)
doc.save(path)
print('Complete code excerpts written')
