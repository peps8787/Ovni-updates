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
    subprocess.run([sys.executable, "-B", ROOT / "outils/121i/build.py", archive], check=True)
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
                   HERE.parent / "121g/Memoire.gd", HERE.parent / "121b/Escouade.gd", HERE.parent / "121f/Pause.gd"]:
        shutil.copy(script, jeu)

    def essai(nom, marque, profil, *args):
        env = {k: v for k, v in os.environ.items() if not k.startswith("XDG_")}
        env["HOME"] = str(rep / profil)
        Path(env["HOME"]).mkdir(exist_ok=True)
        cadence = ["--fixed-fps", "60"] if nom in ("Mise109m","Pause","Escouade","Scene188") else []
        cmd = [GODOT, "--headless", *cadence, "--quit-after", "600", "-s", nom+".gd", "--", *args]
        proc = subprocess.run(cmd, cwd=jeu, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              timeout=180 if nom == "Scene188" else 90, text=True)
        print(proc.stdout, flush=True)
        assert proc.returncode == 0 and marque in proc.stdout and "ERROR:" not in proc.stdout, nom
        return proc.stdout

    if "--109m" in sys.argv:
        # Deux variantes historiques, une seule peut correspondre à la copie.
        depart = jeu / "ovni/Depart.gd"
        for path in (ROOT / "archives/109-auto").glob("109m-*.zip"):
            with ZipFile(path) as z:
                e, = json.loads(z.read("manifest.json"))["entries"]
                if sha(depart.read_bytes()) != e["old"]:
                    continue
                data = z.read("payloads/ovni/Depart.gd.bin")
                assert sha(data) == e["new"]
                depart.write_bytes(data)
                print("LANCEUR", path.name, flush=True)
                break
        else:
            raise ValueError("Option --109m réservée à une copie avec le lanceur 109 initial.")
    verifier(jeu, ROOT / "correctifs/121h-Alina.zip")
    trace = essai("Temoin", "TEMOIN_OK", "temoin").split("TEMOIN_OK ")[1].splitlines()[0]
    archive = paquet(rep)
    if "var relance_requise" in (jeu / "ovni/Depart.gd").read_text(encoding="utf-8"):
        essai("Mise109m", "RELANCE_REQUISE_OK", "transition", str(rep))
    else:
        essai("MiseFacile", "MISE_FACILE_OK", "transition", str(rep), "121h", archive.name)
    uid = verifier(jeu, archive)
    essai("Relance", "RELANCE_121i_OK", "transition", "121i")
    assert "TEMOIN_OK "+trace in essai("Physique", "PHYSIQUE_OK", "mesures")
    essai("Cas", "CAS_OK", "cas")
    essai("Murs", "MURS_OK", "murs")
    essai("Relecture", "RELECTURE_OK", "mesures", "--copie-jetable")
    essai("Memoire", "MEMOIRE_OK", "lecons", "init")
    essai("Memoire", "MEMOIRE_OK", "lecons")
    essai("Etude", "ETUDE_OK", "didactique", "init")
    essai("Etude", "ETUDE_OK", "didactique")
    if "--campagne" in sys.argv:
        essai("Pause", "PAUSE_MANUELLE_OK", "pause")
        for mode in ("Campagne118","TempleV9"):
            essai("Escouade", "ESCOUADE_OK", mode, mode)
    if "--test188" in sys.argv:
        essai("Scene188", "TEST188_OK", "test188", "121i")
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
