"""Appliquer sur une copie de travail 121m uniquement."""
import sys,json,hashlib,zipfile
from pathlib import Path
jeu=Path(sys.argv[1])
sha=lambda b:hashlib.sha256(b).hexdigest()
for v in 'n':
    with zipfile.ZipFile(f'correctifs/121{v}-Alina.zip') as z:
        for e in json.loads(z.read('manifest.json'))['entries']:
            k=e['path']
            if e["op"]=="anchor":
                s=(jeu/k).read_text()
                assert s.count(e["anchor"])==1,(k,e["anchor"])
                (jeu/k).write_text(s.replace(e["anchor"],e["replacement"]))
                continue
            if not k.startswith('ovni/') or e['op'] not in ['write','legacy']:continue
            data=z.read('payloads/'+k+'.bin')
            assert sha(data)==e.get('new',e.get('sha256'))
            if v=='n' and e['op']=='legacy':assert sha((jeu/k).read_bytes())==e['old']
            (jeu/k).write_bytes(data)
assert (jeu/'ovni/Atelier109.gd').read_bytes()==(jeu/'ovni/AtelierSecours109k-121n.dat').read_bytes()
