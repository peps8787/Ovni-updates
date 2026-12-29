"""Tester une copie de 121h déjà importée. Aucun téléchargement, aucun jeu distribué."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
GODOT = os.environ.get("GODOT", "godot")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def paquet(rep):
    archive = rep / "121i-Alina.zip"
    subprocess.run([sys.executable, ROOT / "outils/121i/build.py", archive], check=True)
    digest = sha(archive.read_bytes())
    url = f"https://github.com/peps8787/Ovni-updates/releases/download/maj-{digest[:16]}/{archive.name}"
    asset = dict(name=archive.name, size=archive.stat().st_size, digest="sha256:" + digest, browser_download_url=url)
    page = [dict(published_at="2026-12-29T16:00:00Z", draft=False, prerelease=False, assets=[asset])]
    (rep / "page1.json").write_text(json.dumps(page), encoding="utf-8")
    return archive


def verifier(jeu, archive):
    with ZipFile(archive) as z:
        m = json.loads(z.read("manifest.json"))
        journal = json.loads((jeu / ".temple_modules" / m["id"] / "journal.json").read_bytes())
        assert journal["id"] == m["id"]
        fichiers = {e["path"]: e["after_sha"] for e in journal["files"]}
        for e in m["entries"]:
            path = e["path"]
            data = (jeu / path).read_bytes()
            assert sha(data) == fichiers[path], path
            if e["op"] == "anchor":
                assert data.decode().count(e["replacement"]) == 1, path
            else:
                assert data == z.read("payloads/" + path + ".bin") and sha(data) == e.get("new", e.get("sha256"))
    print("JOURNAL_OK", len(fichiers), m["id"], flush=True)
    return m["id"]


def tester(source, rep):
    jeu = rep / "jeu"
    shutil.copytree(source, jeu)
    for script in [*HERE.glob("*.gd"), HERE.parent / "121/Relance.gd", HERE.parent / "121/MiseFacile.gd", HERE.parent / "121g/SecoursG.gd",
                   HERE.parent / "121g/Memoire.gd"]:
        shutil.copy(script, jeu)

    def essai(nom, marque, profil, *args):
        env = {k: v for k, v in os.environ.items() if not k.startswith("XDG_")}
        env["HOME"] = str(rep / profil)
        Path(env["HOME"]).mkdir(exist_ok=True)
        cmd = [GODOT, "--headless", "--quit-after", "600", "-s", nom+".gd", "--", *args]
        proc = subprocess.run(cmd, cwd=jeu, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              timeout=75, text=True)
        print(proc.stdout, flush=True)
        assert proc.returncode == 0 and marque in proc.stdout and "ERROR:" not in proc.stdout, nom
        return proc.stdout

    verifier(jeu, ROOT / "correctifs/121h-Alina.zip")
    trace = essai("Temoin", "TEMOIN_OK", "temoin").split("TEMOIN_OK ")[1].splitlines()[0]
    archive = paquet(rep)
    essai("MiseFacile", "MISE_FACILE_OK", "transition", str(rep), "121h", archive.name)
    uid = verifier(jeu, archive)
    essai("Relance", "RELANCE_121i_OK", "transition", "121i")
    assert "TEMOIN_OK "+trace in essai("Physique", "PHYSIQUE_OK", "mesures")
    essai("Relecture", "RELECTURE_OK", "mesures", "--copie-jetable")
    essai("Memoire", "MEMOIRE_OK", "lecons", "init")
    essai("Memoire", "MEMOIRE_OK", "lecons")
    essai("SecoursG", "SECOURS_OK", "secoursG", "--copie-jetable")
    # Même exercice de secours avec la copie et le journal propres à l'observateur.
    secours = (jeu / "SecoursG.gd").read_text(encoding="utf-8")
    secours = secours.replace("Experience121c.gd", "Observation121i.gd").replace("121d-pilote-7d0271d51635", uid)
    (jeu / "SecoursI.gd").write_text(secours.replace("Secours109-E121g.dat", "Secours109-O121i.dat"), encoding="utf-8")
    essai("SecoursI", "SECOURS_OK", "secoursI", "--copie-jetable")
    verifier(jeu, archive)
    print("BANC_121I_OK", flush=True)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as dossier:
        tester(Path(sys.argv[1]).resolve(), Path(dossier))
