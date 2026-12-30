from pathlib import Path
import hashlib
import json
from zipfile import ZipFile, ZipInfo

data = Path(__file__).with_name('Journal.gd').read_bytes()
sha = hashlib.sha256(data).hexdigest()
path = 'alina123h/Journal.gd'
manifest = {
    'id': '123h-diagnostic-' + sha[:12],
    'title': '123h • Alina observe les bugs',
    'summary': 'Rouvrir le projet. Pause → Exporter les bugs. Rapport JSON local sans envoi automatique.',
    'requires': ['123g-parvis-a56b6351cc22'],
    'entries': [
        {'op': 'write', 'path': path, 'sha256': sha},
        {'op': 'autoload', 'name': 'AlinaJournal123h', 'path': 'res://' + path},
    ],
}
with ZipFile('correctifs/123h-Alina.zip', 'w') as archive:
    archive.writestr(ZipInfo('payloads/' + path + '.bin'), data)
    archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False))
