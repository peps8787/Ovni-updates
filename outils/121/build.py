"""Recréer 121-Alina.zip depuis les paquets publics 119 et 120 (Python 3 et Git)."""
import hashlib
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import zipfile

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "120-neurones-52ec261960e9"
AUTO = "ovni/Autonomie107.gd"
DIAG = "ovni/Diagnostic47.gd"
LAB = "ovni/Atelier109.gd"
REV = "ovni/Revision109.gd"
PILOTE = "ovni/Pilotage121.gd"
TEST = "origine119/play/Operation.gd"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def once(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)


def sources():
    base = {}
    for nom in ("119-Test188.zip", "120-Alina.zip"):
        with zipfile.ZipFile(PACKS / nom) as z:
            m = json.loads(z.read("manifest.json"))
            for entry in m["entries"]:
                k = entry["path"]
                if k != TEST and not k.startswith("ovni/"):
                    continue
                data = z.read("payloads/" + k + ".bin")
                assert sha(data) == entry.get("new", entry.get("sha256"))
                base[k] = data
    assert m["id"] == BASE
    return base


def construire(base):
    out = {PILOTE: (HERE / "Pilotage121.gd").read_bytes()}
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
    out[LAB] = once(base[LAB].decode(), "Laboratoire 120", "Laboratoire 121").encode()
    menu = base[DIAG].decode().replace("CHRONOS 120", "CHRONOS 121").replace("CHRONOS   /   120", "CHRONOS   /   121")
    menu = once(menu, "func restaurer65_unused():", "func restaurer65():")
    menu = once(menu, "\n\tdemarrer()\n", "\n\tdemarrer()\n\trestaurer65()\n")
    for path, data in out.items():
        if path in base:
            menu = once(menu, sha(base[path]), sha(data))
        else:
            menu = once(menu, "const SCRIPTS70={", 'const SCRIPTS70={"res://' + path + '":"' + sha(data) + '",')
    out[DIAG] = menu.encode()
    # TEST 188 conserve son soutien d'origine. Le poste vient du corps actif,
    # après les ordres du joueur et avant le contournement du joueur.
    op = once(base[TEST].decode(), "func command_goal(", '''func poste_alina121(u)->Vector3:
	if not temple_v9 or not u.allied or order>=2 or called(u):return Vector3.INF
	var corps=game.get_node_or_null("CorpsChronos70")
	if is_instance_valid(corps) and corps.has_method("objectif108"):
		return corps.objectif108(u)
	return Vector3.INF

func command_goal(''')
    op = once(op, "\t# Les combattants autonomes", '''	var poste:=poste_alina121(u)
	if poste.is_finite():automatic=poste
	# Les combattants autonomes''')
    out[TEST] = op.encode()
    diag = sha(out[DIAG])
    uid = "121-pilotage-" + diag[:12]
    copies = {LAB: "AtelierSecours109k-121.dat", DIAG: "Secours109-D121.dat", AUTO: "Secours109-A121.dat"}
    for path, name in copies.items():
        out["ovni/" + name] = out[path]
    for script in ("AtelierSecours109k", "RechercheSecours109g", "Secours109"):
        path = "ovni/" + script + ".gd"
        text = base[path].decode()
        start = text.index("[", text.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(text[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121", diag=diag)
        if script == "AtelierSecours109k":
            entry.update(sha=sha(out[LAB]), source=copies[LAB])
        else:
            text = once(text, '"117","120"]', '"117","120","121"]')
        if script == "RechercheSecours109g":
            for i in (15, 21):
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
    manifest = dict(id=uid, requires=[BASE], title="121 • Pilotage neuronal d’Alina",
                    summary="Ferme et rouvre le projet sans enregistrer. Vérifie Menu IA ON, puis Laboratoire → Mes progrès.",
                    entries=[])
    archive = PACKS / "121-Alina.zip"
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
        # Ces passages de 107b sont communs aux variantes du Temple.
        for anchor, replacement in [
            ("if not veteran107 and temps>=30. and proches>=8 and vie107<=75.:",
             "if not veteran107 and temps>=30. and proches>=8 and vie107<=75. and corps.precision121():"),
            ("\tfor i in choix:\n\t\tif complet45(op,i) or alina107.has(i)",
             "\tfor i in corps.soutien121(choix,op,blesses):\n\t\tif complet45(op,i) or alina107.has(i)"),
        ]:
            manifest["entries"].append(dict(path="play/Appui188.gd", op="anchor", anchor=anchor, replacement=replacement))
        # Les soldats continuent d'exécuter leur propre mouvement et leur tir.
        # Seule la cible proposée à leur contrôleur peut changer.
        for prefix in ("", "origine119/"):
            for name in ("powers/Actions.gd", "play/HallGuard.gd", "play/Unit.gd"):
                if name == "powers/Actions.gd":
                    anchor = "\t\t\tvar target=command_ai.target_cache.get(g.index)"
                    replacement = anchor + """
			if g.allied and g!=controlled:
				var chef121=game.get_node_or_null("CorpsChronos70")
				if is_instance_valid(chef121) and chef121.has_method("tir_escouade121"):
					target=chef121.tir_escouade121(g,target,false)"""
                else:
                    anchor = "\tif target==null: return\n\tvar aim:Vector3=target.position+Vector3.UP*1.25"
                    replacement = """	if allied and op.temple_v9 and op.entered:
		var chef121=op.game.get_node_or_null("CorpsChronos70")
		if is_instance_valid(chef121) and chef121.has_method("tir_escouade121"):
			target=chef121.tir_escouade121(self,target,true)
""" + anchor
                manifest["entries"].append(dict(path=prefix + name, op="anchor", anchor=anchor, replacement=replacement))
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, sha(archive.read_bytes()), archive.stat().st_size)


if __name__ == "__main__":
    paquet()
