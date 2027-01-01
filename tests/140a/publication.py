"""Contrôler la commande du ZIP et le catalogue public, sans accès Workers AI."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "outils/140a"))
from build import BASE_SHA, COMMANDE, NOM, PACKS, PARENT, SHA, sources
sys.path.insert(0, str(ROOT / "tests/140"))
from publication import API, SOURCE, lire as telecharger


def controler(archive):
    original, source = sources()
    with ZipFile(archive) as z:
        m = json.loads(z.read("manifest.json"))
        assert not z.testzip() and m["requires"] == [PARENT]
        assert len(z.namelist()) == len(m["entries"]) + 1 == 5
        assert set(source) == {e["path"] for e in m["entries"]}
        for e in m["entries"]:
            k = e["path"]
            data = z.read(f"payloads/{k}.bin")
            assert e["op"] == "legacy" and data.decode() == source[k]
            assert e["old"] == e["normalized"] == sha256(original[k].encode()).hexdigest()
            assert e["new"] == sha256(data).hexdigest()
        ligne, = (l for l in source["auto134/Modeles.gd"].splitlines() if l.startswith("const COMMANDE_32B="))
        commande = json.loads(ligne.split("=", 1)[1])
        assert commande == COMMANDE and "--cloudflare" not in commande
        print("ZIP_OK", m["id"], sha256(archive.read_bytes()).hexdigest())
    # Tester la chaîne réelle jusqu'au lancement, puis provoquer une altération.
    with tempfile.TemporaryDirectory() as dossier:
        home = Path(dossier)
        env = dict(os.environ, HOME=dossier, PATH=dossier + os.pathsep + os.environ["PATH"])
        cible = home / "alina140a.sh"
        def simuler(nom, texte):
            path = home / nom
            path.write_text("#!/bin/sh\nset -eu\n" + texte)
            path.chmod(0o700)
        simuler("bash", 'test "$#" = 1 && test "$1" = "$HOME/alina140a.sh" && touch lance\n')
        subprocess.run(["/bin/bash", "-c", commande], env=env, check=True)
        assert (home/"lance").exists() and sha256(cible.read_bytes()).hexdigest() == SHA
        (home/"lance").unlink()
        simuler("curl", "echo incomplet > alina140a.sh.part\n")
        refus = subprocess.run(["/bin/bash", "-c", commande], env=env, capture_output=True)
        assert refus.returncode and not (home/"lance").exists()
        assert sha256(cible.read_bytes()).hexdigest() == SHA
        print("COMMANDE_OK • relais public vérifié, remplacement refusé si altéré")


def telecharger_zip(sortie):
    data = (PACKS / NOM).read_bytes()
    digest = sha256(data).hexdigest()
    tag = "maj-" + digest[:16]
    versions = {}
    for page in range(1, 9):
        lot = json.loads(telecharger(f"{API}?per_page=100&page={page}"))
        assert isinstance(lot, list)
        for v in lot:
            if not v["draft"] and not v["prerelease"]:
                versions[v["tag_name"]] = v
        if len(lot) < 100:
            break
    v = versions[tag]
    assert v["published_at"] > versions["maj-" + BASE_SHA[:16]]["published_at"]
    asset, = (a for a in v["assets"] if a["name"] == NOM)
    assert asset["digest"] == "sha256:" + digest and asset["size"] == len(data) <= 33554432
    assert asset["browser_download_url"] == SOURCE + "download/" + tag + "/" + NOM
    public = telecharger(asset["browser_download_url"])
    assert public == data
    sortie.mkdir(parents=True, exist_ok=True)
    with (sortie / NOM).open("xb") as copie:
        copie.write(public)
    print("PUBLICATION_OK", v["html_url"], len(data), "octets")
    return sortie / NOM


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("sortie", type=Path, nargs="?", help="Après publication, télécharger aussi le ZIP ici")
    dossier = p.parse_args().sortie
    controler(telecharger_zip(dossier) if dossier else PACKS / NOM)
