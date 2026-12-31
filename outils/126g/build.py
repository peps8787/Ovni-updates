"""Depuis la racine du dépôt, python3 outils/126g/build.py."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

scripts = {'marches126g/'+p.name: p.read_bytes() for p in sorted(Path(__file__).parent.glob('*.gd'))}
entries = [dict(op='write', path=path, sha256=sha256(content).hexdigest())
           for path, content in scripts.items()]
for path, old, new in [
    ('origine119/characters/RearGunship.gd','embarquement123i/Vol.gd','marches126g/Vol.gd'),
    ('origine119/ztt/Battle53.gd','percee126e/Percee.gd','marches126g/Marches.gd'),
    ('origine119/play/Operation.gd','percee126e/Percee.gd','marches126g/Marches.gd'),
]:
    entries.append(dict(op='anchor', path=path, anchor='res://'+old, replacement='res://'+new))
entries.append(dict(op='anchor', path='origine119/ztt/Battle53.gd',
                    anchor='if not percee126e and (g.walker.position.z<=80. or breach_ready()):',
                    replacement='if not percee126e and g.walker.position.z<=80.:'))
key = sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id='126g-marches-'+key, title='126g • Navettes des marches',
                summary='Dès la percée, 45 soldats du Temple et deux navettes. Deux tireurs par porte couvrent la descente.',
                requires=['126f-jetpack-dee7e9dfc793'], entries=entries)
with ZipFile('correctifs/126g-Marches.zip', 'w') as archive:
    archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    for path, content in scripts.items():
        archive.writestr(ZipInfo('payloads/'+path+'.bin'), content, compress_type=ZIP_DEFLATED)
