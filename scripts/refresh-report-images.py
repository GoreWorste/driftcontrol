from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image
from io import BytesIO
root=Path(__file__).resolve().parents[1]
path=root/'delivery/Poyasnitelnaya_zapiska_DriftControl.docx'
with ZipFile(path) as z:contents={name:z.read(name) for name in z.namelist()}
media=sorted(name for name in contents if name.startswith('word/media/'))
keys=['architecture','er-logical','er-physical']
if len(media)!=len(keys):raise ValueError(f'Expected {len(keys)} report images; found {len(media)}')
for name,key in zip(media,keys):
    contents[name]=(root/f'delivery/assets/{key}.png').read_bytes()
with ZipFile(path,'w',ZIP_DEFLATED) as z:
    for name,data in contents.items():z.writestr(name,data)
print('Diagrams updated')
