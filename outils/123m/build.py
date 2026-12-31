"""Depuis la racine du dépôt, python3 outils/123m/build.py."""
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo

data = Path(__file__).with_name('Analyse.gd').read_bytes()
sha = hashlib.sha256(data).hexdigest()
path = 'alina123m/Analyse.gd'
manifest = {
    'id': '123m-analyse-' + sha[:12],
    'title': '123m • Alina analyse les combats',
    'summary': 'Rouvrir Godot. Menu IA → Analyse et corrections auto. Avec CHRONOS actif, essais locaux entre les combats et retrait en cas de régression.',
    'requires': ['123h-diagnostic-1fd7b49e876c'],
    'entries': [
        {'op': 'write', 'path': path, 'sha256': sha},
        {'op': 'autoload', 'name': 'AnalyseCombat123m', 'path': 'res://' + path},
    ],
}
with ZipFile('correctifs/123m-Alina.zip', 'w') as archive:
    archive.writestr(ZipInfo('payloads/' + path + '.bin'), data)
    archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False))
print(manifest['id'])
