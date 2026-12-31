"""Depuis la racine du dépôt, python3 outils/126f/build.py."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

script = Path(__file__).with_name('Jet.gd').read_bytes()
path = 'jet126f/Jet.gd'
anchor = 'game.pilot.cabine123e=preload("res://embarquement123i/Jet.gd").new()'
entries = [
    dict(op='write', path=path, sha256=sha256(script).hexdigest()),
    dict(op='anchor', path='origine119/play/Operation.gd', anchor=anchor,
         replacement=anchor.replace('embarquement123i', 'jet126f')),
]
key = sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id='126f-jetpack-'+key, title='126f • Jetpack du Temple',
                summary='Vise une navette B ou C et active le jetpack. Alina peut te suivre à bord.',
                requires=['126e-percee-8e4f4209de0f'], entries=entries)
with ZipFile('correctifs/126f-Jetpack.zip', 'w') as archive:
    archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    archive.writestr(ZipInfo('payloads/'+path+'.bin'), script, compress_type=ZIP_DEFLATED)
