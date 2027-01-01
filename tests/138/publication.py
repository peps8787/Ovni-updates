"""Contrôler la publication publique de Mise facile. Aucune clé GitHub requise."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import zipfile


NOM = "138-Mouvements-Libres.zip"
API = "https://api.github.com/repos/peps8787/Ovni-updates/releases"
SOURCE = "https://github.com/peps8787/Ovni-updates/releases/download/"


def lire(url):
    return subprocess.check_output(["curl", "-fsSL", "--proto", "=https", "--max-time", "40",
                                    "-H", "User-Agent: Ovni-Godot", url])


def verifier(dossier):
    local = (Path(__file__).resolve().parents[2] / "correctifs" / NOM).read_bytes()
    empreinte = hashlib.sha256(local).hexdigest()
    tag = "maj-" + empreinte[:16]
    catalogue = []
    for page in range(1, 9):
        versions = json.loads(lire(f"{API}?per_page=100&page={page}"))
        assert isinstance(versions, list)
        catalogue.extend(v for v in versions if not v["draft"] and not v["prerelease"])
        if len(versions) < 100:
            break
    catalogue.sort(key=lambda v: v["published_at"])
    precedent = next(v for v in catalogue if any(a["name"] == "137b-Programme-Termux.zip" for a in v["assets"]))
    version = next((v for v in catalogue if v["tag_name"] == tag), None)
    if not version:
        raise SystemExit("La 138 est absente du catalogue public")
    assert version["published_at"] > precedent["published_at"]
    fichier = next(a for a in version["assets"] if a["name"] == NOM)
    assert fichier["digest"] == "sha256:" + empreinte
    assert fichier["size"] == len(local) <= 33554432
    assert fichier["browser_download_url"] == SOURCE + tag + "/" + NOM
    public = lire(fichier["browser_download_url"])
    assert public == local
    dossier.mkdir(parents=True, exist_ok=True)
    chemin = dossier / NOM
    with chemin.open("xb") as copie:
        copie.write(public)
    with zipfile.ZipFile(chemin) as archive:
        assert not archive.testzip()
        manifeste = json.loads(archive.read("manifest.json"))
        assert manifeste["requires"] == ["137b-programme-eea6fe19f1b9"]
    print(version["html_url"])
    print("PUBLICATION_OK", manifeste["id"], empreinte, len(public), "octets")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sortie", type=Path)
    verifier(parser.parse_args().sortie)
