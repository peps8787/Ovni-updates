"""Contrôler la découverte par Mise facile avec les pages publiques non filtrées."""
from pathlib import Path
import json
import os
import subprocess
import sys
import tempfile

racine = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(racine/"tests/140"))
from publication import lire, API

base = Path(sys.argv[1]).resolve()
assert (base/".temple_modules/147-iska-ba6214ae6a13/journal.json").is_file()
archive = Path(sys.argv[2])/"148-Atelier-Iska.zip"
assert archive.read_bytes() == (racine/"correctifs"/archive.name).read_bytes()
with tempfile.TemporaryDirectory() as h:
    dossier = Path(h)
    (dossier/archive.name).write_bytes(archive.read_bytes())
    trouve = False
    for i in range(1, 9):
        brut = lire(f"{API}?per_page=100&page={i}")
        trouve |= archive.name.encode() in brut
        (dossier/f"{i}.json").write_bytes(brut)
        if len(json.loads(brut)) < 100:
            break
    assert trouve
    env = dict(os.environ, PROFILS=h, PROFILE="catalogue")
    result = subprocess.run(["bash", str(racine/"tests/137b/banc/godot-test"),
                             "--quit-after","600","-s",str(racine/"tests/148/Catalogue.gd"),"--",h],
                            cwd=base, env=env, check=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(result.stdout.decode().strip())
    assert b"CATALOGUE_OK" in result.stdout and b"ERROR:" not in result.stdout
