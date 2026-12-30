"""Depuis la racine d'Ovni-updates. Banc isolé des fonctions 123i modifiées."""
from pathlib import Path
from zipfile import ZipFile
from tempfile import TemporaryDirectory
import subprocess, json, os

def replay(root):
    data={}
    for path in sorted(Path('correctifs').glob('1[12]*zip')):
        if path.name<'119' or path.name>'123k-Temple.zip' or 'Reprise' in path.name or '123f-Compat' in path.name:continue
        with ZipFile(path) as z:
            m=json.loads(z.read('manifest.json'))
            for e in m['entries']:
                p=e['path']
                if not p.endswith(('.gd','.dat')):continue
                k='payloads/'+p+'.bin'
                if e['op'] in ('write','legacy') and k in z.namelist():
                    if p.endswith('.gd'):data[p]=z.read(k).decode()
                    elif p.startswith('renfort123/'):
                        (root/p).parent.mkdir(exist_ok=True)
                        (root/p).write_bytes(z.read(k))
                elif e['op']=='anchor' and p in data:
                    a,b=e['anchor'],e['replacement']
                    if path.name.startswith('123k'):
                        assert data[p].count(a)==1 and b not in data[p],(p,a)
                    if data[p].count(a)==1 and b not in data[p]:data[p]=data[p].replace(a,b)
    for p,s in data.items():
        if p.startswith(('renfort123/','embarquement123i/')):(root/p).parent.mkdir(exist_ok=True);(root/p).write_text(s)
    return data

with TemporaryDirectory() as tmp:
    root=Path(tmp)
    data=replay(root)
    code=Path('tests/123k/Banc.gd.in').read_text()
    for path,start,end in [
        ('ovni/Autonomie107','var recul123k','func choisir():'),
        ('origine119/play/Operation','func zone121k','func temple121k'),
        ('origine119/play/Operation','func defense121k','func mission121k'),
        ('origine119/characters/Commandement','func temple_manifest188','\nfunc '),
        ('origine119/Parvis','func transports188','func reserve188')]:
        s=data[path+'.gd']
        i=s.index(start)
        code+='\n'+s[i:s.index(end,i+1)]+'\n'
    (root/'Banc.gd').write_text(code)
    (root/'project.godot').write_text('config_version=5\n')
    r=subprocess.run(['godot','--headless','--quit-after','20','-s','Banc.gd'],cwd=root,env=dict(os.environ,HOME=tmp,XDG_CACHE_HOME=tmp),stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=30)
    print(r.stdout)
    assert r.returncode==0 and 'VALIDÉ' in r.stdout and 'ERROR:' not in r.stdout
