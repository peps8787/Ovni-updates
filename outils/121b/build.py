"""Recréer 121b-Alina.zip depuis le paquet public 121 (Python 3 et Git)."""
import hashlib
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import zipfile

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121-pilotage-ef82f0bf406e"
AUTO = "ovni/Autonomie107.gd"
DIAG = "ovni/Diagnostic47.gd"
LAB = "ovni/Atelier109.gd"
REV = "ovni/Revision109.gd"
ECOLE = "ovni/EcoleRex121b.gd"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def once(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)


def sources():
    base = {}
    with zipfile.ZipFile(PACKS / "121-Alina.zip") as z:
        m = json.loads(z.read("manifest.json"))
        for entry in m["entries"]:
            k = entry["path"]
            if not k.startswith("ovni/"):
                continue
            data = z.read("payloads/" + k + ".bin")
            assert sha(data) == entry.get("new", entry.get("sha256"))
            base[k] = data
    assert m["id"] == BASE
    return base


def construire(base):
    out = {ECOLE: (HERE / "EcoleRex121b.gd").read_bytes()}
    with TemporaryDirectory() as folder:
        root = Path(folder)
        (root / "ovni").mkdir()
        scripts = (AUTO, "ovni/NeuronesAlina.gd")
        for path in scripts:
            (root / path).write_bytes(base[path])
        subprocess.run(["git", "apply", "--whitespace=error", HERE / "commandes.diff"], cwd=root, check=True)
        for path in scripts:
            out[path] = (root / path).read_bytes()
    out[REV] = once(base[REV].decode(), sha(base[AUTO]), sha(out[AUTO])).encode()
    out[LAB] = once(base[LAB].decode(), "Laboratoire 121", "Laboratoire 121b").encode()
    menu = base[DIAG].decode().replace("CHRONOS 121", "CHRONOS 121b").replace("CHRONOS   /   121", "CHRONOS   /   121b")
    for path, data in out.items():
        if path in base:
            menu = once(menu, sha(base[path]), sha(data))
        else:
            menu = once(menu, "const SCRIPTS70={", 'const SCRIPTS70={"res://' + path + '":"' + sha(data) + '",')
    out[DIAG] = menu.encode()
    diag = sha(out[DIAG])
    uid = "121b-escouade-" + diag[:12]
    copies = {LAB: "AtelierSecours109k-121b.dat", DIAG: "Secours109-D121b.dat", AUTO: "Secours109-A121b.dat"}
    for path, name in copies.items():
        out["ovni/" + name] = out[path]
    for script in ("AtelierSecours109k", "RechercheSecours109g", "Secours109"):
        path = "ovni/" + script + ".gd"
        text = base[path].decode()
        start = text.index("[", text.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(text[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121b", diag=diag)
        if script == "AtelierSecours109k":
            entry.update(sha=sha(out[LAB]), source=copies[LAB])
        else:
            text = once(text, '"120","121"]', '"120","121","121b"]')
        if script == "RechercheSecours109g":
            for i in (16, 22):
                text = once(text, f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
        if script == "Secours109":
            entry.update(auto=sha(out[AUTO]))
            for k in (AUTO, DIAG):
                text = once(text, "const SOURCES := {", 'const SOURCES := {\n  "' + sha(out[k]) + '": "' + copies[k] + '",')
        out[path] = (text[:start] + "\n  " + json.dumps(entry) + "," + text[start:]).encode()
    return uid, out


def paquet():
    base = sources()
    uid, out = construire(base)
    manifest = dict(id=uid, requires=[BASE], title="121b • Alina apprend à commander en observant Rex",
                    summary="Ferme et rouvre le projet sans enregistrer. Active Menu IA et écris « Bilan Rex » en combat.",
                    entries=[])
    archive = PACKS / "121b-Alina.zip"
    with zipfile.ZipFile(archive, "w") as z:
        def write(name, data):
            z.writestr(zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, compress_type=zipfile.ZIP_DEFLATED)
        for path, data in out.items():
            if path in base:
                old = sha(base[path])
                entry = dict(path=path, op="legacy", old=old, normalized=old, new=sha(data))
            else:
                entry = dict(path=path, op="write", sha256=sha(data))
            manifest["entries"].append(entry)
            write("payloads/" + path + ".bin", data)
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, sha(archive.read_bytes()), archive.stat().st_size)


if __name__ == "__main__":
    paquet()
