from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import os
root=Path(__file__).resolve().parents[1]
output=root/'delivery/DriftControl_submission.zip'
excluded={'node_modules','dist','.git','.local-pg','backups','qa','_kp_example','.agents','.codex'}
with ZipFile(output,'w',ZIP_DEFLATED) as z:
    for directory,dirs,files in os.walk(root):
        dirs[:]=[d for d in dirs if d not in excluded and not (Path(directory)/d).is_symlink()]
        for name in files:
            p=Path(directory)/name
            if name.startswith('~$') or name.startswith('.env') and name!='.env.example' or p==output or p.suffix in {'.zip','.log','.tsbuildinfo','.pyc'}:continue
            if name.startswith('_kp_example'):continue
            if 'packages/shared/src' in p.as_posix() and p.suffix=='.js':continue
            z.write(p,Path('DriftControl')/p.relative_to(root))
with ZipFile(output) as z:
    assert z.testzip() is None
    names=set(z.namelist())
    assert not any('/node_modules/' in n or n.endswith('/.env.demo') or n.endswith('/.env') for n in names)
    required={
        'DriftControl/delivery/Poyasnitelnaya_zapiska_DriftControl.docx',
        'DriftControl/delivery/Poyasnitelnaya_zapiska_DriftControl.pdf',
        'DriftControl/delivery/START_HERE.md',
        'DriftControl/delivery/Проверка_по_требованиям_преподавателя.md',
        'DriftControl/documentations/api/openapi.yaml',
    }
    assert required.issubset(names),f'Missing submission files: {required-names}'
    print('Archive verified:',len(z.namelist()),'files,',output.stat().st_size,'bytes')
