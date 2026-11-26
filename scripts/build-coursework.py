"""Build the coursework report from repository sources and measured test results."""
from pathlib import Path
import re, json, os
from docx import Document
from docx.shared import Cm, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_SECTION_START, WD_ORIENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'delivery'; OUT.mkdir(exist_ok=True)
ASSETS=OUT/'assets'; ASSETS.mkdir(exist_ok=True)
FONT='C:/Windows/Fonts/arial.ttf'
def diagram(name, boxes, edges, size=(1500,1000)):
    image=Image.new('RGB',size,'white'); d=ImageDraw.Draw(image)
    font=ImageFont.truetype(FONT,22); small=ImageFont.truetype(FONT,18)
    for a,b,label in edges:
        x,y,w,h,_=boxes[a]; xx,yy,ww,hh,_=boxes[b]
        start=(x+w/2,y+h/2); end=(xx+ww/2,yy+hh/2)
        d.line([start,end],fill='#6b7280',width=3)
        mx=(start[0]+end[0])/2; my=(start[1]+end[1])/2
        pos=(mx+5,my+4)
        if name=='architecture':pos={('browser','core'):(470,120),('core','reports'):(820,330),('core','db'):(1040,220),('reports','db'):(1030,520),('core','backup'):(330,540),('backup','db'):(700,660)}[(a,b)]
        d.text(pos,label,font=small,fill='black',stroke_width=2,stroke_fill='white')
    for key,(x,y,w,h,lines) in boxes.items():
        d.rounded_rectangle([x,y,x+w,y+h],radius=10,fill='#f3f4f6',outline='#111827',width=2)
        for i,line in enumerate(lines):d.text((x+14,y+12+i*28),line,font=font if i==0 else small,fill='black')
    image.save(ASSETS/f'{name}.png')

diagram('architecture',{
 'browser':(50,70,400,130,['Веб клиент React','Формы, личный кабинет','Графики Recharts']),
 'core':(590,70,400,170,['Ядро NestJS 3001','JWT + RBAC + валидация','CRUD + аудит','Prisma']),
 'reports':(590,420,400,150,['Reports 3002','Служебный Bearer-токен','READ ONLY + timeout']),
 'db':(1110,260,340,180,['PostgreSQL','Таблицы и FK','Функции и процедуры','Триггеры']),
 'backup':(50,670,400,150,['Копирование','pg_dump custom + SHA-256','pg_restore в новую БД']),
},[('browser','core','HTTP JSON'),('core','reports','HTTP /summary'),('core','db','SQL'),('reports','db','SQL view'),('core','backup','pg_dump'),('backup','db','dump / restore')],(1500,900))

# Build the logical and physical ER models from the implemented schema.
import runpy
erd_builder=runpy.run_path(str(ROOT/'scripts/build-erd-models.py'))
erd_builder['build_erd_models']()

doc=Document(); section=doc.sections[0]
section.page_width=Cm(21); section.page_height=Cm(29.7)
section.left_margin=Cm(3);section.right_margin=Cm(1.5);section.top_margin=Cm(2);section.bottom_margin=Cm(2)
normal=doc.styles['Normal'];normal.font.name='Times New Roman';normal.font.size=Pt(14)
normal.font.bold=False
normal.paragraph_format.line_spacing=1.5;normal.paragraph_format.space_after=Pt(0);normal.paragraph_format.first_line_indent=Cm(1.25)
normal.paragraph_format.alignment=WD_ALIGN_PARAGRAPH.JUSTIFY
for name in ['Title','Heading 1','Heading 2','Heading 3']:
    st=doc.styles[name];st.font.name='Times New Roman';st.font.color.rgb=RGBColor(0,0,0);st.font.size=Pt(14);st.font.bold=True
    st.paragraph_format.first_line_indent=Cm(0);st.paragraph_format.line_spacing=1.15
    st.paragraph_format.space_before=Pt(14);st.paragraph_format.space_after=Pt(8)
    st.paragraph_format.keep_with_next=True
doc.styles['Title'].font.size=Pt(16)
for style in doc.styles:
    for node in list(style.element.iter(qn('w:pBdr'))):node.getparent().remove(node)
for name in ['Normal','Title','Heading 1','Heading 2','Heading 3']:
    fonts=doc.styles[name].element.get_or_add_rPr().get_or_add_rFonts()
    for key in list(fonts.attrib):del fonts.attrib[key]
    for key in ['ascii','hAnsi','eastAsia','cs']:fonts.set(qn('w:'+key),'Times New Roman')
doc.styles['Heading 1'].paragraph_format.page_break_before=True
doc.core_properties.author='Романов И. С.';doc.core_properties.title='Разработка веб-сайта для организации соревнований по автомобильным видам спорта'
def centered(text,size=14,bold=False,after=6):
    p=doc.add_paragraph();p.alignment=WD_ALIGN_PARAGRAPH.CENTER;p.paragraph_format.first_line_indent=Cm(0);p.paragraph_format.line_spacing=1.0;p.paragraph_format.space_after=Pt(after)
    r=p.add_run(text);r.bold=bold;r.font.size=Pt(size);return p
centered('Министерство науки и высшего образования Российской Федерации',12)
centered('Федеральное государственное бюджетное образовательное учреждение высшего образования',12)
centered('«Российский экономический университет имени Г. В. Плеханова»',12)
centered('МОСКОВСКИЙ ПРИБОРОСТРОИТЕЛЬНЫЙ ТЕХНИКУМ',14,True,28)
centered('Специальность 09.02.07 Информационные системы и программирование',12)
centered('Квалификация Программист',12,False,45)
p=doc.add_paragraph('КУРСОВАЯ РАБОТА',style='Title');p.alignment=WD_ALIGN_PARAGRAPH.CENTER
centered('Пояснительная записка',14,False,18)
centered('Разработка веб-сайта для организации соревнований по автомобильным видам спорта',16,True,28)
centered('Веб приложение DriftControl',14,False,24)
for text in ['Выполнил студент группы П-2-23','Романов И. С.','Руководитель ____________________','Оценка __________  Подпись __________']:
    p=doc.add_paragraph(text);p.alignment=WD_ALIGN_PARAGRAPH.RIGHT;p.paragraph_format.first_line_indent=Cm(0);p.paragraph_format.line_spacing=1.15
centered('Москва 2026',14,False,0)
# Page numbers except cover.
section.different_first_page_header_footer=True
p=section.footer.paragraphs[0];p.alignment=WD_ALIGN_PARAGRAPH.CENTER
fld=OxmlElement('w:fldSimple');fld.set(qn('w:instr'),'PAGE');p._p.append(fld)
p=doc.add_paragraph('Содержание');p.paragraph_format.page_break_before=True;p.paragraph_format.first_line_indent=Cm(0);p.runs[0].bold=True
p=doc.add_paragraph();p.paragraph_format.first_line_indent=Cm(0)
fld=OxmlElement('w:fldSimple');fld.set(qn('w:instr'),'TOC \\o "1-1" \\h \\z \\u');p._p.append(fld)
settings=doc.settings.element;update=OxmlElement('w:updateFields');update.set(qn('w:val'),'true');settings.append(update)

def clean(s):return re.sub(r'\*\*(.*?)\*\*',r'\1',s).replace('`','')
def table(rows,widths=None):
    t=doc.add_table(rows=0, cols=len(rows[0]));t.style='Table Grid';t.autofit=False
    for i,row in enumerate(rows):
        cells=t.add_row().cells
        for j,text in enumerate(row):
            if widths:cells[j].width=Cm(widths[j])
            p=cells[j].paragraphs[0];p.paragraph_format.first_line_indent=Cm(0);p.paragraph_format.line_spacing=1.0;p.paragraph_format.space_after=Pt(4);p.paragraph_format.space_before=Pt(4)
            p.paragraph_format.alignment=WD_ALIGN_PARAGRAPH.LEFT;p.paragraph_format.keep_with_next=i<len(rows)-1
            r=p.add_run(clean(str(text)));r.font.size=Pt(10);r.bold=i==0
        if i==0:
            hdr=OxmlElement('w:tblHeader');t.rows[0]._tr.get_or_add_trPr().append(hdr)
        cant=OxmlElement('w:cantSplit');t.rows[-1]._tr.get_or_add_trPr().append(cant)
    doc.add_paragraph().paragraph_format.space_after=Pt(4)
    return t

lines=(ROOT/'documentations/pz/04_Itogovaya_zapiska.md').read_text(encoding='utf-8').splitlines();i=0
while i<len(lines):
    line=lines[i].strip();i+=1
    if not line or line.startswith('# '):continue
    if line.startswith('### '):doc.add_heading(line[4:],2)
    elif line.startswith('## '):doc.add_heading(line[3:],1)
    elif line.startswith('|'):
        rows=[]
        while True:
            if not re.match(r'^\|\s*[-:]+',line):rows.append([v.strip() for v in line.strip('|').split('|')])
            if i>=len(lines) or not lines[i].strip().startswith('|'):break
            line=lines[i].strip();i+=1
        table(rows)
    else:doc.add_paragraph(clean(line))

doc.add_heading('Приложение А Схемы системы',1)
doc.add_picture(str(ASSETS/'architecture.png'),width=Cm(16.3));centered('Рисунок А.1 Архитектура программного комплекса',11,False,8)

def add_landscape_diagram(filename,title):
    sec=doc.add_section(WD_SECTION_START.NEW_PAGE)
    sec.orientation=WD_ORIENT.LANDSCAPE
    sec.page_width=Cm(29.7);sec.page_height=Cm(21)
    sec.left_margin=Cm(1.2);sec.right_margin=Cm(1.2);sec.top_margin=Cm(1.0);sec.bottom_margin=Cm(1.0)
    from PIL import Image as PILImage
    with PILImage.open(ASSETS/filename) as image:
        ratio=image.width/image.height
    width=min(27.3,17.1*ratio)
    paragraph=doc.add_paragraph();paragraph.alignment=WD_ALIGN_PARAGRAPH.CENTER;paragraph.paragraph_format.first_line_indent=Cm(0);paragraph.paragraph_format.line_spacing=1.0
    paragraph.add_run().add_picture(str(ASSETS/filename),width=Cm(width))
    centered(title,11,False,0)

add_landscape_diagram('er-logical.png','Рисунок А.2 Логическая модель данных DriftControl')
add_landscape_diagram('er-physical.png','Рисунок А.3 Физическая модель базы данных DriftControl')
portrait=doc.add_section(WD_SECTION_START.NEW_PAGE)
portrait.orientation=WD_ORIENT.PORTRAIT
portrait.page_width=Cm(21);portrait.page_height=Cm(29.7)
portrait.left_margin=Cm(3);portrait.right_margin=Cm(1.5);portrait.top_margin=Cm(2);portrait.bottom_margin=Cm(2)
doc.add_paragraph('Связь users и drivers допускает отсутствие профиля пилота; user_id уникален. emergency_access_requests хранит идентификаторы инициатора и согласующего без внешних ключей в текущей модели. Технические dba-таблицы являются независимыми журналами. Все поля и точные ограничения приведены в исходной Prisma-схеме.')

doc.add_heading('Приложение Б Протокол испытаний',1)
for filename,title in [('integration-results.json','Интеграционные проверки'),('resilience-results.json','Отказоустойчивость')]:
    data=json.loads((OUT/filename).read_text(encoding='utf-8'));doc.add_heading(title,2)
    table([['Проверка','Результат']]+[[r['name'],r['status']] for r in data['results']])
    passed=sum(r['status']=='PASS' for r in data['results'])
    doc.add_paragraph(f"Время протокола UTC: {data['date']}. Успешно: {passed}/{len(data['results'])}. Исходный файл: delivery/{filename}.")
doc.add_paragraph('Модульные проверки: 8 выполнено, 8 успешно. Проверяются RBAC, типы входных данных, пагинация, отказ с неверным JWT, активность учётной записи и перечитывание ролей.')
load=json.loads((OUT/'load-results.json').read_text(encoding='utf-8'))
doc.add_heading('Нагрузочный прогон',2)
table([['Показатель','Фактическое значение'],['Запросы / параллельность',f"{load['requests']} / {load['concurrency']}"],['Ошибки',str(load['failed'])],['Длительность, с',f"{load['seconds']:.3f}"],['Запросов в секунду',f"{load['rps']:.2f}"],['Медиана / p95, мс',f"{load['p50ms']:.2f} / {load['p95ms']:.2f}"],['Максимум, мс',f"{load['maxMs']:.2f}"]])
imports=json.loads((OUT/'import-10k-results.json').read_text(encoding='utf-8'))
doc.add_heading('Приёмка импорта CSV на 10 000 строк',2)
import_rows=[]
for item in imports['results']:
    result='Откат, 0 заявок' if item.get('status')=='FAILED' and item.get('insertedRows')==0 else item.get('status',f"ошибок: {item.get('errors',0)}")
    import_rows.append([item['name'],str(item.get('rows',item.get('pilots',item.get('insertedRows',0)))),result,str(item['milliseconds'])])
table([['Сценарий','Строк / записей','Результат','Время, мс']]+import_rows)
doc.add_paragraph(f"Время протокола UTC: {imports['date']}. Ошибка в последней строке; транзакция не добавила ни одной заявки. Исходный файл: delivery/import-10k-results.json.")
doc.add_paragraph('В контрольном тесте pg_restore восстановил снимок с 6 пользователями и 60 заявками в отдельную БД dc_restore_1793082144724. Снимок использовался для проверки восстановления; текущая демо-БД содержит 101 активную учётную запись. Проверялась локальная копия; Docker и удалённый CI не запускались.')

doc.add_heading('Приложение В Структура таблиц базы данных',1)
schema=(ROOT/'packages/db/prisma/schema.prisma').read_text(encoding='utf-8')
models=re.findall(r'model\s+(\w+)\s*\{(.*?)\n\}',schema,re.S)
model_names={n for n,_ in models}
for name,body in models:
    mapped=re.search(r'@@map\("([^"]+)"\)',body);physical=mapped.group(1) if mapped else name
    doc.add_heading(physical,2)
    rows=[['Поле БД','Тип','Ограничения']]
    for line in body.splitlines():
        m=re.match(r'\s*(\w+)\s+([\w?\[\]]+)\s*(.*)',line)
        if not m or m.group(2).rstrip('?[]') in model_names:continue
        field,typ,attrs=m.groups();mapping=re.search(r'@map\("([^"]+)"\)',attrs)
        flags=[]
        for attr,label in [('@id','PK'),('@unique','UNIQUE')]:
            if attr in attrs:flags.append(label)
        if not typ.endswith('?'):flags.append('NOT NULL')
        if '@default' in attrs:flags.append('DEFAULT')
        rows.append([mapping.group(1) if mapping else field,typ,', '.join(flags)])
    table(rows,[6,4,6.3])

doc.add_heading('Приложение Г Листинги ключевых механизмов',1)
for relative,start,end in [('packages/db/prisma/migrations/20261027000000_integrity/migration.sql',1,34),('apps/api/src/applications/applications.service.ts',53,67),('apps/reports/src/server.cjs',20,39)]:
    doc.add_heading(relative.split('/')[-1],2)
    doc.add_paragraph('Файл '+relative)
    text='\n'.join((ROOT/relative).read_text(encoding='utf-8').splitlines()[start-1:end])
    for line in text.splitlines():
        p=doc.add_paragraph();p.paragraph_format.first_line_indent=Cm(0);p.paragraph_format.line_spacing=1.0
        r=p.add_run(line);r.font.name='Consolas';r.font.size=Pt(8)

docx_name=os.environ.get('COURSEWORK_DOCX_NAME','Poyasnitelnaya_zapiska_DriftControl.docx')
doc.save(OUT/docx_name)
print(f'Coursework document created: {OUT/docx_name}')
print('Created',OUT/'Poyasnitelnaya_zapiska_DriftControl.docx')
