"""Recomposer Iska 149 depuis les trois paquets publiés, sans profil utilisateur."""
from hashlib import sha256
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
NOM = "149-Iska-Escouade.zip"
PARENT = "148a-iska-47024c844913"
BASE_SHA = "8792d47eda1978f7c52c11a364426a8a753ddc880e27134ed022d74828efe271"
ARCHIVES = [
    ("147-Iska-Alina.zip", "d257820188b6a01c593c1c8a494d503ca6b94e796ef79d4a1021258634fc877a"),
    ("148-Atelier-Iska.zip", "74c68e8f28b28c85271e00ff05423fadf80604e39631a1be928129d017383179"),
    ("148a-Export-Iska.zip", BASE_SHA),
]
ANCIENS = ["atelier128/Extension.gd"] + [
    "iska/" + nom + ".gd" for nom in ("Front146", "Mission146", "Observateur", "Plage", "Scene146", "Viseur146")
]
NOUVEAUX = ["Equipe149.gd", "Pouvoirs149.gd"]


def empreinte(data):
    return sha256(data).hexdigest()


def sources():
    original = {}
    for nom, somme in ARCHIVES:
        fichier = PACKS / nom
        assert empreinte(fichier.read_bytes()) == somme
        with ZipFile(fichier) as z:
            for k in ANCIENS:
                chemin = "payloads/" + k + ".bin"
                if chemin in z.namelist():
                    original[k] = z.read(chemin).decode()
            assert nom != ARCHIVES[-1][0] or json.loads(z.read("manifest.json"))["id"] == PARENT
    assert set(original) == set(ANCIENS)
    with TemporaryDirectory() as dossier:
        racine = Path(dossier)
        for k, texte in original.items():
            (racine/k).parent.mkdir(exist_ok=True)
            (racine/k).write_bytes(texte.encode())
        subprocess.run(["patch", "--quiet", "--batch", "--fuzz=0", "-p1", "-i", str(HERE/"iska.diff")],
                       cwd=racine, check=True)
        src = {k: (racine/k).read_text(encoding="utf-8") for k in original}
    for k in NOUVEAUX:
        src["iska/" + k] = (HERE/k).read_text(encoding="utf-8")
    return original, src


def construire():
    original, src = sources()
    dest = PACKS / NOM
    entries = []
    with ZipFile(dest, "w") as archive:
        def ecrire(k, data):
            archive.writestr(ZipInfo(k), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            if k in original:
                ancien = empreinte(original[k].encode())
                assert ancien != empreinte(data)
                entries.append(dict(path=k, op="legacy", old=ancien, normalized=ancien, new=empreinte(data)))
            else:
                entries.append(dict(path=k, op="write", sha256=empreinte(data)))
            ecrire(f"payloads/{k}.bin", data)
        uid = "149-iska-" + empreinte(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="149 • Iska avec Alina et ses compagnons",
                         summary="Rouvre le jeu. ISKA → Assaut Bleu + → À pied • équipe → Jouer. Le relais 148 reste compatible.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, empreinte(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
