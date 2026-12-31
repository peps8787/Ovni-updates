"""Reconstruction déterministe de l'extension. Ajout indépendant et compatibilité Godot 4.4.1 de la bibliothèque 128."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json

here = Path(__file__).resolve().parent
repo = here.parents[1]
patches = repo/'correctifs'
previous = patches/'128-Packs-Alina.zip'
assert sha256(previous.read_bytes()).hexdigest() == '1251d3a428a6543c6de73f550c36607a493482835643de72b43b5c04aecf8d6c'
with ZipFile(previous) as z:
    dep = json.loads(z.read('manifest.json'))['id']
files = {p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'memoire129').glob('*.gd'))}
entries = [dict(op='write', path=n, sha256=sha256(b).hexdigest()) for n,b in files.items()]
# La méthode statique FileAccess.get_size est absente sous Godot 4.4.1.
# Ancrages exacts relatifs aux seules lectures de taille de la bibliothèque.
with ZipFile(previous) as z:
    for name in ['Depot','Bibliotheque','Formats']:
        path=f'atelier128/{name}.gd'
        source=z.read('payloads/'+path+'.bin').decode()
        if name=='Depot':
            anchor='static func budget():'
            replacement="""static func octets129(p):
	var fichier=FileAccess.open(p,FileAccess.READ)
	if not fichier:return -1
	var longueur=fichier.get_length()
	fichier.close()
	return longueur

static func budget():"""
            entries.append(dict(op='anchor',path=path,anchor=anchor,replacement=replacement))
        for line in source.splitlines():
            if 'FileAccess.get_size(' not in line:continue
            assert source.count(line)==1
            method='octets129(' if name=='Depot' else 'Depot.octets129('
            entries.append(dict(op='anchor',path=path,anchor=line,replacement=line.replace('FileAccess.get_size(',method)))
assert sum(e['op']=='anchor' for e in entries)==9
entries.append(dict(op='autoload', name='MemoireAlina129', path='res://memoire129/Extension.gd'))
key = sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id='129-memoire-'+key,title='129 • Mémoire complète d’Alina',
                summary='Tous les bilans disponibles, autocorrection locale par lot et suivi des résultats.',
                requires=[dep],entries=entries)
patch = patches/'129-Memoire-Alina.zip'
with ZipFile(patch,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    for n,b in files.items():
        archive.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
with ZipFile(patch) as archive:
    assert not archive.testzip() and sum(i.file_size for i in archive.infolist())<=67108864
    assert patch.stat().st_size<=33554432
print(manifest['id'],sha256(patch.read_bytes()).hexdigest(),len(files),'fichiers')
