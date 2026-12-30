from bataille import bataille
"""Assembler la 121n sur les fichiers publics 121m vérifiés."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121m-lecons-f93e2e1bb3fb"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
SCRIPTS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    if text.count(old) != n:
        raise ValueError(f"Ancre inattendue {old!r}")
    return text.replace(old, new)


def sources():
    path=PACKS/"121m-Alina.zip"
    assert digest(path.read_bytes())=="f97d5e9b40333425c679c3169ee8914ca742197338598ea06d4a73e2b33a76fd"
    with ZipFile(path) as z:
        assert json.loads(z.read("manifest.json"))["id"]==BASE
        return {k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG]+["ovni/"+x+".gd" for x in SCRIPTS]}

def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121n.dat", DIAG: "Secours109-D121n.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121n", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (10,28,34):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121L","121m"]','"121L","121m","121n"]')
        else:
            s=swap(s,'"121m"]','"121m","121n"]',6)
            s=swap(s,"const SOURCES := {",f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path]=(s[:start]+"\n  "+json.dumps(entry)+","+s[start:]).encode()


def build(dest):
    base=sources()
    s=swap(base[LAB].decode(),"Laboratoire 121m","Laboratoire 121n")
    s=swap(s,"Alina 121m • combat","Alina 121n • combat")
    s=swap(s,'const SUJETS={','''const SUJETS={
		"repli":["Repli","Reculer peut être volontaire. Une paroi peut aussi bloquer un repli.","Quand reconnaître un repli exécuté vers un abri ?","consigne de repli vers cet abri","distance à cet abri réduite",1],''')
    s=swap(s,'var ordre:Array=p.ordre()', '''p.noter("repli","Exercice du joueur",1,-1,"scénario rapporté • vague sur les marches, repli à couvert puis tir à distance")
	var ordre:Array=p.ordre()''')
    anchor='detail(fiche_code,"Ce que je ne comprends pas'
    s=swap(s,anchor,'''if k=="repli":
		detail(fiche_code,"Traces locales • ? = donnée absente. Les totaux ne prouvent ni le moment du repli ni son effet sur la victoire.",18,"ffdda2")
		for ligne_n in revue121n(memoire.d.combats,p.profil.batailles):
			if ligne_n.combat in [47,48]:detail(fiche_code,resume121n(ligne_n),18,"c4d7e5")
		detail(fiche_code,"Exercice • si les deux indices sont réunis, le recul par rapport aux marches est compatible avec un repli réussi. Sinon, vérifier la consigne et les contacts avant de conclure à un blocage.",18,"77e9c2")
	'''+anchor)
    anchor='bilan.revue121m=revue121m(parcours.profil)'
    s=swap(s,anchor,anchor+'''
	bilan.repli121n={"traces":revue121n(memoire.d.combats,parcours.profil.batailles),
		"source_exercice":"récit du joueur","effet":"exercice uniquement","chronologie":"non déduite des totaux"}''')
    out={LAB:(s+(HERE/"repli.gdpart").read_text()).encode()}
    s=swap(base[DIAG].decode(),"CHRONOS 121m","CHRONOS 121n",3)
    s=swap(s,"CHRONOS   /   121m","CHRONOS   /   121n")
    out[DIAG]=swap(s,digest(base[LAB]),digest(out[LAB])).encode()
    entries=bataille()
    uid="121n-temple-"+digest(out[DIAG]+json.dumps(entries).encode())[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,requires=[BASE],title="121n • Canonnière, bonus, escorte et repli",
        summary="Rouvre sans enregistrer. Visée assistée. TEST 188 • Bonus et renforts dans le hall. Questions → Repli.",entries=entries)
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
