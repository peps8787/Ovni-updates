"""Préparer un installateur local à part, sans changer l'archive Mise facile."""
import hashlib
from pathlib import Path
import sys
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PATCH = HERE.parents[1] / 'correctifs/137-Tactiques-Alina.zip'


def construire(dest):
    assert dest.resolve() != PATCH
    payload = PATCH.read_bytes()
    script = (HERE / 'Installer137.gd').read_text().replace('__SHA256__', hashlib.sha256(payload).hexdigest())
    fichiers = {PATCH.name: payload, 'Installer137.gd': script.encode(),
                'Installer137.tscn': (HERE / 'Installer137.tscn').read_bytes()}
    with ZipFile(dest, 'w') as archive:
        for name, data in fichiers.items():
            archive.writestr(ZipInfo('Installation137/' + name), data, compress_type=ZIP_DEFLATED)
    print(dest, hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == '__main__':
    construire(Path(sys.argv[1]))
