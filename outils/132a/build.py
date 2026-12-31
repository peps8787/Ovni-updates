"""Restaurer les séries de résultats après conversion des entiers en nombres JSON."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json
patches=Path(__file__).resolve().parents[2]/'correctifs'
prev=patches/'132-Tactique-Alina.zip'
assert sha256(prev.read_bytes()).hexdigest()=='7cd71a4ad77dd33e24821bf8ebbc4728b069b9c12524bf0e28d1b2b6cc3323e8'
with ZipFile(prev) as z:
    dep=json.loads(z.read('manifest.json'))['id']
    src=z.read('payloads/tactique132/Pilote.gd.bin').decode()
old='or v[1] not in [-2,-1,0,1,2]:continue'
new='or not is_finite(v[1]) or absf(v[1])>2. or v[1]!=floor(v[1]):continue'
assert src.count(old)==1
titre='''titre.text!="CHRONOS   /   132":
				titre.text="CHRONOS   /   132"'''
entries=[dict(op='anchor',path='tactique132/Pilote.gd',anchor=old,replacement=new),
         dict(op='anchor',path='atelier128/Extension.gd',anchor=titre,replacement=titre.replace('132','132a'))]
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='132a-reprise-'+key,title='132a • Mémoire tactique',
 summary='Conserver les ajustements de garde et d’assaut après redémarrage. Rouvre Godot.',
 requires=[dep],entries=entries)
patchfile=patches/'132a-Memoire-Tactique.zip'
with ZipFile(patchfile,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
print(manifest['id'],sha256(patchfile.read_bytes()).hexdigest())
