"""Contrôler la découverte par Mise facile avec les pages publiques non filtrées."""
from pathlib import Path
from hashlib import sha256
import json
import os
import subprocess
import sys
import tempfile

racine = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(racine/"tests/140"))
from publication import lire, API

base = Path(sys.argv[1]).resolve()
assert (base/".temple_modules/148a-iska-47024c844913/journal.json").is_file()
archive = Path(sys.argv[2])/"149-Iska-Escouade.zip"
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
    # Le lanceur du banc précédent connaît déjà la pagination et le journal.
    pilote = (racine/"tests/148/Catalogue.gd").read_text()
    pilote = pilote.replace("148-Atelier-Iska.zip", archive.name)
    pilote = pilote.replace("assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(\"res://\"+e.path),chemin)==OK)", "if e.op==\"legacy\":assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(\"res://\"+e.path),chemin)==OK)")
    pilote = pilote.replace("==e.new)", "==e.get(\"new\",e.get(\"sha256\")))")
    pilote = pilote.replace("74c68e8f28b28c85", sha256(archive.read_bytes()).hexdigest()[:16])
    script = dossier/"Catalogue.gd"
    script.write_text(pilote)
    env = dict(os.environ, PROFILS=h, PROFILE="catalogue")
    result = subprocess.run(["bash", str(racine/"tests/137b/banc/godot-test"),
                             "--quit-after","600","-s",str(script),"--",h],
                            cwd=base, env=env, check=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(result.stdout.decode().strip())
    assert b"CATALOGUE_OK" in result.stdout and b"ERROR:" not in result.stdout
