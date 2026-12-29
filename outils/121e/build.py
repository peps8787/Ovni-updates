"""Reconstitue la 121e depuis les archives publiques intactes (Python et Git)."""
import json
from hashlib import sha256
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / 'correctifs'
BASE = '121d-pilote-7d0271d51635'
AUTO = 'Autonomie107.gd'
LAB = 'Atelier109.gd'
DIAG = 'Diagnostic47.gd'


def sha(data):
    return sha256(data).hexdigest()


def once(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)


base = {}
for version in ('109s-Alina', '116b-Vagues', '121-Alina', '121b-Alina', '121c-Alina', '121d-Alina'):
    with ZipFile(PACKS / (version + '.zip')) as z:
        m = json.loads(z.read('manifest.json'))
        for e in m['entries']:
            k = e['path']
            if k.startswith('ovni/') and k.endswith('.gd') and e['op'] in ('write', 'legacy'):
                data = z.read('payloads/' + k + '.bin')
                assert sha(data) == e.get('new', e.get('sha256'))
                base[k[5:]] = data
assert m['id'] == BASE
with TemporaryDirectory() as tmp:
    for name, data in base.items():
        (Path(tmp) / name).write_bytes(data)
    run(['git','apply','--whitespace=error',str(HERE/'direct.diff')], cwd=tmp, check=True)
    out = {k:(Path(tmp)/k).read_bytes() for k in base if (Path(tmp)/k).read_bytes()!=base[k]}

for name in ['Revision109.gd','Memoire109.gd']:
    out[name]=once(base[name].decode(),sha(base[AUTO]),sha(out[AUTO])).encode()
menu = out.pop(DIAG).decode()
for path,data in out.items():
    menu = once(menu,sha(base[path]),sha(data))
out[DIAG]=menu.encode()
diag=sha(out[DIAG])
uid='121e-direct-'+diag[:12]
copies={LAB:'AtelierSecours109k-121e.dat',DIAG:'Secours109-D121e.dat',AUTO:'Secours109-A121e.dat'}
for path,name in copies.items():
    out[name]=out[path]
for script in ('AtelierSecours109k','RechercheSecours109g','Secours109'):
    path=script+'.gd'
    text=base[path].decode()
    start=text.index('[',text.index('const VERSIONS'))+1
    entry=json.JSONDecoder().raw_decode(text[start:].lstrip())[0]
    assert entry['id']==BASE
    entry.update(id=uid,version='121e',diag=diag)
    if script=='AtelierSecours109k':
        entry.update(sha=sha(out[LAB]),source=copies[LAB])
    elif script=='Secours109':
        entry.update(auto=sha(out[AUTO]))
        text=once(text,'"121c","121d"]','"121c","121d","121e"]')
        for k in (AUTO,DIAG):
            text=once(text,'const SOURCES := {','const SOURCES := {\n  "'+sha(out[k])+'": "'+copies[k]+'",')
    else:
        for i in (1,19,25):
            text=once(text,f'VERSIONS[{i}]',f'VERSIONS[{i+1}]')
        text=once(text,'if version.version=="121d":','if version.version in ["121d","121e"]:')
    out[path]=(text[:start]+'\n  '+json.dumps(entry)+','+text[start:]).encode()

manifest=dict(id=uid,requires=[BASE],title='121e • Alina en direct',summary='Ferme puis rouvre le projet sans enregistrer. Active Menu IA pour voir les évaluations et les apprentissages en combat.',entries=[])
archive=PACKS/'121e-Alina.zip'
with ZipFile(archive,'w') as z:
    def write(name,data):
        z.writestr(ZipInfo(name,(2026,1,1,0,0,0)),data,compress_type=ZIP_DEFLATED)
    for k,data in sorted(out.items()):
        path='ovni/'+k
        entry=dict(path=path,op='write',sha256=sha(data))
        if k in base:
            old=sha(base[k])
            entry=dict(path=path,op='legacy',old=old,normalized=old,new=sha(data))
        manifest['entries'].append(entry)
        write('payloads/'+path+'.bin',data)
    write('manifest.json',json.dumps(manifest,ensure_ascii=False).encode())
print(uid,sha(archive.read_bytes()))
