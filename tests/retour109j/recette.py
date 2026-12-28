"""Tester le retour sur le laboratoire officiel et des copies locales des Releases."""
import json
import os
from hashlib import sha256
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
PACKS = REPO / "correctifs"
ARCHIVES = REPO / "archives/109-auto"
GODOT = shutil.which(os.environ.get("GODOT", "godot"))
RELEASES = Path(sys.argv[2]).resolve()
RETURN = PACKS / "Retour-109j.zip"
BASE = """107-Chronos 107b-Chronos 107c-Chronos 107d-Chronos 107d-Compat-FPS
107e-Chronos 108-Chronos 109-Chronos 109-Compat-Play 109b-Chronos 109c-Chronos
109-Corrigee 109f-Alina 109g-Secours 109h-Alina 109i-Alina 109j-Alina 109k-Secours""".split()


def run(project, script, expected, *args):
    env = dict(os.environ, HOME=str(project.parent / ("home-" + project.name)))
    for key in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
        env.pop(key, None)
    cmd = [GODOT, "--headless", "-s", script + ".gd", "--", *args]
    try:
        log = subprocess.check_output(cmd, cwd=project, env=env, stderr=subprocess.STDOUT,
                                      text=True, timeout=12)
    except subprocess.TimeoutExpired as e:
        print(e.stdout.decode())
        raise
    print(project.name, log.strip(), flush=True)
    assert expected in log and "ERROR:" not in log


def launchers():
    with ZipFile(PACKS / "109-Chronos.zip") as z:
        standard = z.read("payloads/ovni/Depart.gd.bin")
    play = standard.decode()
    with ZipFile(PACKS / "06-Play.zip") as z:
        for e in json.loads(z.read("manifest.json"))["entries"]:
            if e["path"] == "ovni/Depart.gd":
                assert play.count(e["anchor"]) == 1
                play = play.replace(e["anchor"], e["replacement"])
    assert sha256(standard).hexdigest().startswith("70aa87e9")
    assert sha256(play.encode()).hexdigest() == "00de7054c25693b12271ad989edb1b1aa519542e44e51589146be885f4325bc2"
    return dict(standard=standard, play=play.encode())


with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    with ZipFile(sys.argv[1]) as z:
        z.extractall(root, [n for n in z.namelist() if n.startswith("v106/")])
    base = root / "v106"
    for script in ("Installer.gd", "Verifier.gd"):
        shutil.copy(HERE.parent / "109k" / script, base)
    shutil.copy(HERE / "TransitionRetour.gd", base)
    marker = base / ".temple_modules/106-chronos-7405b45f8230/journal.json"
    marker.parent.mkdir(parents=True)
    marker.write_text("{}")
    packs = [REPO / ("compatibilite" if "-Compat-" in n else "correctifs") / (n+".zip") for n in BASE]
    run(base, "Installer", "INSTALLATION 15", *packs)
    with ZipFile(PACKS / "109j-Alina.zip") as z:
        originals = {e["path"]: z.read("payloads/" + e["path"] + ".bin")
                     for e in json.loads(z.read("manifest.json"))["entries"]}
    assert all((base / p).read_bytes() == data for p, data in originals.items())
    assert RETURN.read_bytes() == (RELEASES / RETURN.name).read_bytes()
    with ZipFile(RETURN) as z:
        package = json.loads(z.read("manifest.json"))
    for name, launcher in launchers().items():
        for version in ("j", "l", "lm", "n", "mn"):
            project = shutil.copytree(base, root / (name+"-"+version))
            depart = project / "ovni/Depart.gd"
            depart.write_bytes(launcher)
            mods = []
            if version != "j":
                mods.append("109l-Alina")
            if "m" in version:
                mods.extend(["109m-Relance", "109m-Compat-Play"])
            if "n" in version:
                mods.append("109n-Alina")
            if mods:
                count = len(mods) - int("m" in version)
                run(project, "Installer", "INSTALLATION "+str(count), *[ARCHIVES / (n+".zip") for n in mods])
            before = {p: (project / p).read_bytes() for p in originals}
            launcher_before = depart.read_bytes()
            run(project, "TransitionRetour", "RETOUR_OK", RELEASES, "installation")
            saved = project / ".temple_modules" / package["id"]
            journal = json.loads((saved / "journal.json").read_text())
            assert journal["id"] == package["id"]
            assert all((project / p).read_bytes() == data for p, data in originals.items())
            assert depart.read_bytes() == launcher_before
            for path, data in before.items():
                if data != originals[path]:
                    assert (saved / path).read_bytes() == data
            run(project, "TransitionRetour", "Jeu à jour", RELEASES, "reprise")
            run(project, "Verifier", "GUARDIAN_CHRONOS_SELECTION_OK", "ok")
    bad = shutil.copytree(base, root / "modifie")
    run(bad, "Installer", "INSTALLATION 1", ARCHIVES / "109l-Alina.zip")
    with (bad / "ovni/RechercheSecours109g.gd").open("ab") as f:
        f.write(b"\n# local\n")
    before = {p: (bad / p).read_bytes() for p in originals}
    run(bad, "Installer", "Version incompatible pour ovni/RechercheSecours109g.gd", RETURN)
    assert all((bad / p).read_bytes() == data for p, data in before.items())
    assert not (bad / "ovni/Retour109j.txt").exists()
    if len(sys.argv)>3:
        shutil.copytree(project, sys.argv[3])
    print("RETOUR_109J_OK")
