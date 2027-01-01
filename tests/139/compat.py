"""Repartir des sauvegardes 137 sur une copie et réinstaller la variante 137a du laboratoire."""
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
import shutil
import sys
import subprocess
from zipfile import ZipFile

PACKS = Path(__file__).resolve().parents[2] / "correctifs"
COMMIT = "44fc9cafeac7305daf4cf10cedc591af4830bc54"


def historique(nom, noms):
    cle = COMMIT + ":correctifs/" + nom
    with ZipFile(BytesIO(subprocess.check_output(["git", "show", cle], cwd=PACKS))) as archive:
        fichiers = {}
        for e in json.loads(archive.read("manifest.json"))["entries"]:
            if e["path"] in noms:
                data = archive.read("payloads/" + e["path"] + ".bin")
                assert sha256(data).hexdigest() == e.get("new", e.get("sha256"))
                fichiers[e["path"]] = data
    assert fichiers.keys() == noms
    return fichiers


def copier(base, sortie):
    assert not sortie.exists() and not sortie.is_relative_to(base)
    # Omettre les fichiers créés depuis la 137 et rétablir les originaux.
    ecrits = set()
    restaurer = {}
    journaux = set()
    for nom in ["137a-Liaison-Alina.zip", "137b-Programme-Termux.zip", "138-Mouvements-Libres.zip"]:
        with ZipFile(PACKS / nom) as archive:
            m = json.loads(archive.read("manifest.json"))
        journal = base / ".temple_modules" / m["id"]
        assert (journal / "journal.json").is_file()
        journaux.add(journal)
        for e in m["entries"]:
            k = e["path"]
            if e["op"] == "write":
                ecrits.add(base / k)
            elif base / k not in ecrits and k not in restaurer:
                original = (journal / k).read_bytes()
                if e["op"] == "anchor":
                    assert original.count(e["anchor"].encode()) == 1
                else:
                    assert sha256(original).hexdigest() == e["old"]
                restaurer[k] = original

    restaurer.update(historique("121y-Duel.zip", {"ovni/Autonomie107.gd", "ovni/Revision109.gd",
                                                "ovni/Memoire109.gd"}))
    noms = {"Atelier109.gd", "Diagnostic47.gd", "Secours109.gd", "AtelierSecours109k.gd",
            "RechercheSecours109g.gd", "Secours109-A121y.dat", "Secours109-D121y-bis.dat",
            "AtelierSecours109k-121y-bis.dat"}
    restaurer.update(historique("121y-bis.zip", {"ovni/" + nom for nom in noms}))

    def exclure(rep, fichiers):
        return [nom for nom in fichiers if Path(rep) / nom in ecrits | journaux]

    shutil.copytree(base, sortie, ignore=exclure)
    for k,data in restaurer.items():
        (sortie/k).write_bytes(data)
    print("PROTECTIONS_OK • copie du laboratoire 121y-bis prête pour la file de Mise facile")


if __name__ == "__main__":
    copier(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
