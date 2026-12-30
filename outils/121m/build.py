"""Assembler la 121m sur les fichiers publics 121l vérifiés."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121l-duel-84a146312d04"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
PILOTE = "ovni/Pilotage121.gd"
PRESSION = "ovni/Pression121l.gd"
SCRIPTS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    if text.count(old) != n:
        raise ValueError(f"Ancre inattendue {old!r}")
    return text.replace(old, new)


def sources():
    path=PACKS/"121l-Alina.zip"
    assert digest(path.read_bytes())=="7163efd19d03846c91a200a59a72e4df4412c0310396a07b79a1c56b35c475d7"
    with ZipFile(path) as z:
        assert json.loads(z.read("manifest.json"))["id"]==BASE
        return {k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG]+["ovni/"+x+".gd" for x in SCRIPTS]}

def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121m.dat", DIAG: "Secours109-D121m.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121m", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (9,27,33):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121k","121L"]','"121k","121L","121m"]')
        else:
            s=swap(s,'"121L"]','"121L","121m"]',5)
            s=swap(s,'v.version=="121L"','v.version in ["121L","121m"]')
            for key in ("source","PILOTAGE121L"):
                s=swap(s,f"preuve121g(v.id,{key},PILOTAGE121L_SHA)",f'preuve121g("{BASE}",{key},PILOTAGE121L_SHA)')
            s=swap(s,"const SOURCES := {",f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path]=(s[:start]+"\n  "+json.dumps(entry)+","+s[start:]).encode()


def build(dest):
    base=sources()
    s=swap(base[LAB].decode(),"Laboratoire 121L","Laboratoire 121m")
    s=swap(s,"Alina 121L • combat","Alina 121m • combat")
    s=swap(s,"bilan.merge(parcours.exporter(inclure121i))","bilan.merge(parcours.exporter(inclure121i))\n\tbilan.revue121m=revue121m(parcours.profil)")
    s=swap(s,'var i:=0\n\tfor idee in branche.idees:',r'''texte.text+="\n\nCombat 46 • Pistes retenues pour essai, sans activation automatique\n"+"\n".join(PISTES121M)+"\n"+CRITERE121M
	var i:=0
	for idee in branche.idees:''')
    s=swap(s,'for t in b.periodes:texte.text+=',r'''for ligne_m in rappels121m(parcours.profil,b.combat):
			texte.text+="Leçon retrouvée au bilan • "+ligne_m+"\n"
		for t in b.periodes:texte.text+=''')
    anchor='var r:=selection121i(p.LOGIQUES,q.regle)'
    s=swap(s,anchor,anchor+'\n\t\tbouton(actions,"A et B",exemple121m.bind(champ,r,sujet))')
    out={LAB:(s+(HERE/"revue.gdpart").read_text()).encode()}
    s=swap(base[DIAG].decode(),"CHRONOS 121L","CHRONOS 121m",3)
    s=swap(s,"CHRONOS   /   121L","CHRONOS   /   121m")
    out[DIAG]=swap(s,digest(base[LAB]),digest(out[LAB])).encode()
    uid="121m-lecons-"+digest(out[DIAG])[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,requires=[BASE],title="121m • Leçons et innovations",
        summary="Rouvre sans enregistrer. Questions • A et B prépare un exemple. Comparer les batailles affiche les leçons retrouvées. Deux pistes à tester dans Innovation.",entries=[])
    dest.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(dest, "w") as z:
        def write(name, data):
            z.writestr(ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, compress_type=ZIP_DEFLATED)
        for k, data in sorted(out.items(), key=lambda p:(p[0].count("/"),p[0])):
            entry = dict(path=k, op="write", sha256=digest(data))
            if k in base:
                old = digest(base[k])
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            manifest["entries"].append(entry)
            write("payloads/" + k + ".bin", data)
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()))


if __name__ == "__main__":
    build(Path(sys.argv[1]))
