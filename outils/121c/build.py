"""Reconstituer la 121c à partir des archives publiques. Python 3 et Git."""
import difflib
import hashlib
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory
import zipfile

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121b-escouade-46d14920912d"
AUTO = "ovni/Autonomie107.gd"
DIAG = "ovni/Diagnostic47.gd"
LAB = "ovni/Atelier109.gd"
MEM = "ovni/Memoire109.gd"
IA = "ovni/Recherche109c.gd"
NET = "ovni/NeuronesAlina.gd"
EXP = "ovni/Experience121c.gd"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def once(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)


def sources(version):
    base = {}
    with zipfile.ZipFile(PACKS / f"{version}-Alina.zip") as z:
        m = json.loads(z.read("manifest.json"))
        for entry in m["entries"]:
            k = entry["path"]
            if not k.startswith("ovni/") or entry["op"] not in ("write", "legacy"):
                continue
            data = z.read("payloads/" + k + ".bin")
            assert sha(data) == entry.get("new", entry.get("sha256"))
            base[k] = data
    if version == "121b":
        assert m["id"] == BASE
    return base


def positions(avant, apres):
    # Aligner les blocs identiques avec leur fonction, jamais par un décalage global.
    def lignes(data):
        fonc = ""
        for line in data.decode().splitlines():
            if line.startswith("func "):
                fonc = line.split("(")[0]
            yield fonc, line

    ancien = list(lignes(avant))
    actuel = list(lignes(apres))
    table = {}
    for i, j, n in difflib.SequenceMatcher(None, ancien, actuel, autojunk=False).get_matching_blocks():
        if i == j:
            continue
        for k in range(n):
            line = ancien[i+k][1].strip()
            if re.match(r"^(if|elif) .*?[<>]=? *[0-9.]+.*:", line) or line.startswith(
                    ("var second_poste :=", "var autre_cote :=", "plan108=", "direction*=", "prochain_contact=")):
                table[i+k+1] = j+k+1
    assert table[163] == 171 and table[590] == 608 and table[927] == 945
    return table


def construire(base):
    out = {EXP: (HERE / "Experience121c.gd").read_bytes()}
    with TemporaryDirectory() as folder:
        root = Path(folder)
        (root / "ovni").mkdir()
        scripts = (LAB, MEM, IA, NET)
        for path in scripts:
            (root / path).write_bytes(base[path])
        subprocess.run(["git", "apply", "--whitespace=error", HERE / "changes.diff"], cwd=root, check=True)
        for path in scripts:
            out[path] = (root / path).read_bytes()
    table = positions(sources("121")[AUTO], base[AUTO])
    mem = once(out[MEM].decode(), "__LIGNES_121__", repr(table))
    out[MEM] = once(mem, "__SOURCE_121B__", sha(base[AUTO])).encode()
    for data, nouveau in [(base[IA], False), (out[IA], True)]:
        lignes = [int(x) for x in re.findall(r'^\s*"[^"]+":\["[a-z]+",(\d+),', data.decode(), re.M)]
        if not nouveau:
            attendues = [table[n] for n in lignes]
        else:
            assert len(lignes) == 16 and lignes == attendues
    menu = base[DIAG].decode().replace("CHRONOS 121b", "CHRONOS 121c").replace("CHRONOS   /   121b", "CHRONOS   /   121c")
    for path, data in out.items():
        if path in base:
            menu = once(menu, sha(base[path]), sha(data))
        else:
            menu = once(menu, "const SCRIPTS70={", 'const SCRIPTS70={"res://' + path + '":"' + sha(data) + '",')
    out[DIAG] = menu.encode()
    diag = sha(out[DIAG])
    uid = "121c-memoire-" + diag[:12]
    copies = {LAB: "AtelierSecours109k-121c.dat", DIAG: "Secours109-D121c.dat", IA: "RechercheSecours-121c.dat"}
    for path, name in copies.items():
        out["ovni/" + name] = out[path]
    for script in ("AtelierSecours109k", "RechercheSecours109g", "Secours109"):
        path = "ovni/" + script + ".gd"
        text = base[path].decode()
        start = text.index("[", text.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(text[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121c", diag=diag)
        if script == "Secours109":
            text = once(text, '"121","121b"]', '"121","121b","121c"]')
            text = once(text, "const SOURCES := {", 'const SOURCES := {\n  "' + diag + '": "' + copies[DIAG] + '",')
        else:
            cible = IA if script == "RechercheSecours109g" else LAB
            entry.update(sha=sha(out[cible]), source=copies[cible])
            if cible == IA:
                # La 121c livre sa propre recherche, les précédentes gardent leurs références.
                for i in (17, 23):
                    text = once(text, f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
        out[path] = (text[:start] + "\n  " + json.dumps(entry) + "," + text[start:]).encode()
    return uid, out


def paquet():
    base = sources("121b")
    base[MEM] = sources("109s")[MEM]
    base[IA] = sources("109r")[IA]
    uid, out = construire(base)
    manifest = dict(id=uid, requires=[BASE], title="121c • Mémoire, expérience et export d’Alina",
                    summary="Ferme et rouvre le projet sans enregistrer. Laboratoire → Mes progrès → Exporter mon travail.",
                    entries=[])
    archive = PACKS / "121c-Alina.zip"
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
