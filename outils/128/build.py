"""Reconstruction déterministe de l'extension. Aucune entrée ne remplace un fichier."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json

here = Path(__file__).resolve().parent
repo = here.parents[1]
patches = repo/'correctifs'
previous = patches/'127-Examen-Alina.zip'
assert sha256(previous.read_bytes()).hexdigest() == '5f7837e50220ceba7cf801e6000042ed475b9ace08c4a54d195f41df086d6a06'
with ZipFile(previous) as z:
    dep = json.loads(z.read('manifest.json'))['id']
files = {p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'atelier128').glob('*.gd'))}
files["atelier128/convertir.py.txt"] = (here/"convertir.py").read_bytes()
entries = [dict(op='write', path=n, sha256=sha256(b).hexdigest()) for n,b in files.items()]
entries.append(dict(op='autoload', name='BibliothequeAlina128', path='res://atelier128/Extension.gd'))
key = sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id='128-packs-'+key,title='128 • Alina et les packs de ressources',
                summary='Bibliothèque 3D locale, code de référence, créations et essais sur copies.',
                requires=[dep],entries=entries)
patch = patches/'128-Packs-Alina.zip'
with ZipFile(patch,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    for n,b in files.items():
        archive.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
with ZipFile(patch) as archive:
    assert not archive.testzip() and sum(i.file_size for i in archive.infolist())<=67108864
    assert patch.stat().st_size<=33554432
print(manifest['id'],sha256(patch.read_bytes()).hexdigest(),len(files),'fichiers')
