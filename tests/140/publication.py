"""Comparer le catalogue de Mise facile, le ZIP téléchargé et le relais au dépôt."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[2]
NOM = "140-Cloudflare-32B.zip"
API = "https://api.github.com/repos/peps8787/Ovni-updates/releases"
SOURCE = "https://github.com/peps8787/Ovni-updates/releases/"


def lire(url):
    return subprocess.check_output(["curl", "-fsSL", "--proto", "=https", "--max-time", "50",
                                    "-H", "User-Agent: Ovni-Godot", url])


def verifier(sortie):
    local = (ROOT / "correctifs" / NOM).read_bytes()
    sha = hashlib.sha256(local).hexdigest()
    tag = "maj-" + sha[:16]
    versions = {}
    for page in range(1, 9):
        lot = json.loads(lire(f"{API}?per_page=100&page={page}"))
        assert isinstance(lot, list)
        for v in lot:
            if not v["draft"] and not v["prerelease"]:
                versions[v["tag_name"]] = v
        if len(lot) < 100:
            break
    if tag not in versions:
        raise SystemExit("La 140 est absente du catalogue public")
    version = versions[tag]
    assert version["published_at"] > versions["maj-8b92519e32995d3b"]["published_at"]
    fichier = next(a for a in version["assets"] if a["name"] == NOM)
    assert fichier["digest"] == "sha256:" + sha
    assert fichier["size"] == len(local) <= 33554432
    assert fichier["browser_download_url"] == SOURCE + "download/" + tag + "/" + NOM
    public = lire(fichier["browser_download_url"])
    assert public == local
    sortie.mkdir(parents=True, exist_ok=True)
    chemin = sortie / NOM
    with chemin.open("xb") as copie:
        copie.write(public)
    with zipfile.ZipFile(chemin) as archive:
        assert not archive.testzip()
        m = json.loads(archive.read("manifest.json"))
        assert m["requires"] == ["139-invention-681e94117e59"]
        commande = archive.read("payloads/auto134/Modeles.gd.bin").decode()
        url = re.search(r"https://raw\.githubusercontent\.com/peps8787/Ovni-updates/[a-f0-9]{40}/docs/alina140\.sh",commande)[0]
        lanceur = lire(url)
        assert lanceur == (ROOT/"docs/alina140.sh").read_bytes()
        somme = hashlib.sha256(lanceur).hexdigest()
        assert somme + "  alina140.sh.part" in commande
    print(version["html_url"])
    print("PUBLICATION_OK", m["id"], sha, len(public), "octets")
    print("LANCEUR_OK", somme)


if __name__ == "__main__":
    verifier(Path(sys.argv[1]))
