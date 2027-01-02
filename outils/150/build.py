"""Recomposer la 150 depuis un projet importé en version 149."""
from hashlib import sha256
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
import os
PACKS = HERE.parents[1] / "correctifs"
NOM = "150-Iska-Navette.zip"
PARENT = "149-iska-dae3a58cf9d3"
BASE_SHA = "f8d5221ab31897f396ca9db9475e5a444a33d0e4b64147f6be5b39ef3461e7ed"


def empreinte(data):
    return sha256(data).hexdigest()


def sources():
    base = Path(os.environ["BASE149"])
    assert empreinte((PACKS / "149-Iska-Escouade.zip").read_bytes()) == BASE_SHA
    assert (base/".temple_modules"/PARENT/"journal.json").is_file()
    anciens = json.loads((HERE/"avant.json").read_text())
    original = {}
    with TemporaryDirectory() as dossier:
        racine = Path(dossier)
        for k, somme in anciens.items():
            donnees = (base/k).read_bytes()
            assert empreinte(donnees) == somme, k
            original[k] = donnees.decode()
            (racine/k).parent.mkdir(exist_ok=True, parents=True)
            (racine/k).write_bytes(donnees)
        subprocess.run(["patch", "--quiet", "--batch", "--fuzz=0", "-p1", "-i", str(HERE/"mission.diff")],
                       cwd=racine, check=True)
        src = {k: (racine/k).read_text(encoding="utf-8") for k in anciens}
    for k in ["mission150/Navette.gd", "mission150/Reflexion.gd", "iska/Direction150.gd"]:
        assert not (base/k).exists()
        src[k] = (HERE/k).read_text(encoding="utf-8")
    return original, src


def construire():
    original, src = sources()
    dest = PACKS / NOM
    entries = []
    with ZipFile(dest, "w") as archive:
        def ecrire(k, data):
            archive.writestr(ZipInfo(k), data, compress_type=ZIP_DEFLATED)
        # Le lanceur cherche par suffixe. Placer play/Controls avant origine119/play/Controls.
        for k, texte in sorted(src.items(), key=lambda item: (len(item[0]), item[0])):
            data = texte.encode()
            if k in original:
                ancien = empreinte(original[k].encode())
                assert ancien != empreinte(data)
                entries.append(dict(path=k, op="legacy", old=ancien, normalized=ancien, new=empreinte(data)))
            else:
                entries.append(dict(path=k, op="write", sha256=empreinte(data)))
            ecrire(f"payloads/{k}.bin", data)
        uid = "150-iska-" + empreinte(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="150 • Iska autonome et navette du Temple",
                         summary="Rouvre le jeu. ISKA → Journal d’Alina et Test 3D. Copier 120B pour le relais 150. Temple → Navette et Déposer 4.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, empreinte(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
