"""Rejouer les tests sur une copie importée de la 121y avec Godot 4."""
import hashlib
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
VERIFIER = runpy.run_path(str(ROOT / "tests/121l/banc.py"))["verifier"]
GODOT = os.environ.get("GODOT", "godot")


def run(source, tmp):
    jeu = tmp / "jeu"
    shutil.copytree(source, jeu)
    archive = tmp / "121y-bis.zip"
    subprocess.run([sys.executable, "-B", ROOT / "outils/121y-bis/build.py", archive], check=True)
    assert archive.read_bytes() == (ROOT / "correctifs" / archive.name).read_bytes()
    h = hashlib.sha256(archive.read_bytes()).hexdigest()
    asset = dict(name=archive.name, size=archive.stat().st_size, digest="sha256:" + h,
                 browser_download_url=f"https://github.com/peps8787/Ovni-updates/releases/download/maj-{h[:16]}/{archive.name}")
    page = [dict(published_at="2026-12-30T15:00:00Z", draft=False, prerelease=False, assets=[asset])]
    (tmp / "page1.json").write_text(json.dumps(page), encoding="utf-8")
    for f in [ROOT / "tests/121/MiseFacile.gd", ROOT / "tests/121/Relance.gd", HERE / "SecoursBis.gd"]:
        shutil.copyfile(f, jeu / f.name)
    with ZipFile(archive) as z:
        assert z.testzip() is None
        entries = json.loads(z.read("manifest.json"))["entries"]
        assert len(entries) == 8 and all(e["path"].startswith("ovni/") for e in entries)
        assert not any(e["path"] == "ovni/Autonomie107.gd" for e in entries)
    auto = (jeu / "ovni/Autonomie107.gd").read_bytes()
    assert auto == ZipFile(ROOT / "correctifs/121y-Duel.zip").read("payloads/ovni/Autonomie107.gd.bin")
    # 121y démarre le duel immédiatement. Le tir exige une cible vivante.
    # Utiliser deux parties indépendantes sans réanimer Alina ni changer les dégâts.
    combat = (ROOT / "tests/121x/Combat.gd").read_text(encoding="utf-8")
    debut = combat[:combat.index("\tfor i in 55:duel.avancer")]
    duel = combat[:combat.index("\tfor u in op.units:")]
    tirs = combat[combat.index("\tfor u in op.units:"):]
    (jeu / "DuelBis.gd").write_text(duel + '\tprint("DUEL_OK")\n\tquit()\n', encoding="utf-8")
    (jeu / "TirsBis.gd").write_text(debut + '\tassert(c.vie>0.)\n' + tirs, encoding="utf-8")

    def essai(nom, marque, profile, *args):
        home = tmp / profile
        home.mkdir(exist_ok=True)
        env = dict(os.environ, HOME=str(home), XDG_DATA_HOME=str(home / "data"),
                   XDG_CONFIG_HOME=str(home / "config"), XDG_CACHE_HOME=str(home / "cache"))
        proc = subprocess.run([GODOT, "--headless", "--fixed-fps", "60", "--quit-after", "600",
                               "-s", nom+".gd", "--", *args], cwd=jeu, env=env, text=True,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=240)
        print(proc.stdout, flush=True)
        assert proc.returncode == 0 and marque in proc.stdout and "ERROR:" not in proc.stdout, nom

    # L'étiquette du menu de départ est restée en 121x dans le paquet 121y.
    VERIFIER(jeu, ROOT / "correctifs/121y-Duel.zip")
    essai("MiseFacile", "MISE_FACILE_OK Jeu à jour", "transition", str(tmp), "121x", archive.name)
    VERIFIER(jeu, archive)
    essai("Relance", "RELANCE_121y-bis_OK", "transition", "121y-bis")
    essai("SecoursBis", "SECOURS_BIS_OK", "secours", "--copie-jetable")
    assert auto == (jeu / "ovni/Autonomie107.gd").read_bytes()
    VERIFIER(jeu, archive)
    essai("TirsBis", "EQUIPE_OK", "tirs")
    essai("DuelBis", "DUEL_OK", "duel")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as temp:
        run(Path(sys.argv[1]).resolve(), Path(temp))
