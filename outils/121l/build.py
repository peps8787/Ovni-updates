"""Assembler la 121L sur les fichiers publics 121k vérifiés."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121k-hangar-ba1756bb9a56"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
PILOTE = "ovni/Pilotage121.gd"
PRESSION = "ovni/Pression121k.gd"
SCRIPTS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    if text.count(old) != n:
        raise ValueError(f"Ancre inattendue {old!r}")
    return text.replace(old, new)


def sources():
    path=PACKS/"121k-Alina.zip"
    assert digest(path.read_bytes())=="c70b06eab6ecf94ca40132ea9ea2bacd9abea47d24c15464a90b7e106343ba6c"
    with ZipFile(path) as z:
        assert json.loads(z.read("manifest.json"))["id"]==BASE
        return {k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG,PILOTE]+["ovni/"+name+".gd" for name in SCRIPTS]}


def ancrages():
    entries=[]
    def patch(path, before, after):
        entries.append(dict(path=prefix+path, op="anchor", anchor=before, replacement=after))
    h=(HERE.parent/"121k/Hangar.gdpart").read_text()
    ancien=h[h.index("func securise121k()"):h.index("func enregistrer121k()")]
    navigation=ancien[ancien.index("\tif not zone121k(p)"):ancien.index("\telif not frozen")]
    op="play/Operation.gd"
    for prefix in ("", "origine119/"):
        patch(op, ancien, (HERE/"Final.gdpart").read_text()+navigation+(HERE/"Appel.gdpart").read_text().replace("PREFIX",prefix)+"\n")
        patch(op, "if mission121k():return", "if mission121k(dt):return")
        patch(op, "if success and temple121k():\n\t\tif not securise121k():return", """if not success and is_instance_valid(duel121l):duel121l.finir(false)
	if success and temple121k():
		if not securise121k():return
		duel121l.finir(true)""")
        patch(op,"Hangar sécurisé • ","Anakin vaincu • ")
        # L'ancien pointeur désignait Rex resté invisible sur le parvis.
        patch("Parvis.gd","func get_rex():\n\tfor soldier in guards:", """func get_rex():
	if is_instance_valid(manual) and manual.get("temple_v9")==true and manual.get("entered")==true:
		for interieur in manual.units:
			if is_instance_valid(interieur) and interieur.get("is_rex")==true and not interieur.escaped:return interieur
	for soldier in guards:""")
        patch("characters/Clone.gd","func _process(dt):",'''var rex121l:=false

func _process(dt):
	if is_rex and not rex121l and parts.size()==14:
		rex121l=true
		var tenue121l=preload("res://play/Corps121L.gd").new()
		add_child(tenue121l)
		if not tenue121l.rex(self):tenue121l.queue_free()''')
    return entries


def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121L.dat", DIAG: "Secours109-D121L.dat", PILOTE: "Secours109-P121L.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121L", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (8,26,32):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121j","121k"]','"121j","121k","121L"]')
        else:
            modele=s[s.index("func pilotage121k("):]
            s=swap(s,'"121j","121k"]','"121j","121k","121L"]',4)
            for key in ("source", "PRESSION121K"):
                s=swap(s,f"preuve121g(v.id,{key},PRESSION121K_SHA)",f'preuve121g("{BASE}",{key},PRESSION121K_SHA)')
            s=swap(s,'if v.version=="121k" and v.diag==disque and empreinte(RACINE+PRESSION121K)', 'if v.version in ["121k","121L"] and v.diag==disque and empreinte(RACINE+PRESSION121K)')
            ref='if v.version=="121k" and v.diag==disque'
            s=swap(s,ref,'if v.version=="121L" and v.diag==disque and empreinte(RACINE+PILOTAGE121L)!=PILOTAGE121L_SHA:\n\t\t\t\treturn pilotage121l(v)\n\t\t\t'+ref)
            s=swap(s,"const SOURCES := {",f'''const PILOTAGE121L:="Pilotage121.gd"
const PILOTAGE121L_SHA:="{digest(out[PILOTE])}"
const SOURCES := {{
  PILOTAGE121L_SHA: "{copies[PILOTE]}",
  "{digest(out[DIAG])}": "{copies[DIAG]}",''')
            s+="\n"+modele.replace("pilotage121k","pilotage121l").replace("PILOTAGE121K","PILOTAGE121L").replace("Pilotage 121k","Pilotage 121L")
        out[path] = (s[:start] + "\n  " + json.dumps(entry) + "," + s[start:]).encode()


def build(dest):
    if PACKS.resolve() in dest.resolve().parents:
        raise ValueError("Construire le candidat hors du répertoire de diffusion.")
    base=sources()
    out={"play/"+p.name:p.read_bytes() for p in list(HERE.glob("*.gd"))+list((HERE/"media").glob("*.dat"))}
    for prefix in ("","origine119/"):
        out[prefix+"play/Adversaire121L.gd"]=(HERE/"Adversaire.gdpart").read_text().replace("PREFIX",prefix).encode()
    s=swap(base[PILOTE].decode(),"var pression:=tanh((s.ennemis-s.amis*.32)/7.+(.6 if danger else 0.))",'''var base121l:float=(s.ennemis-s.amis*.32)/7.+(.6 if danger else 0.)
	if not s.has("son121L"):s.son121L=signal121l
	var pression:=tanh(base121l+float(s.son121L))
	delta121l=pression-tanh(base121l)''')
    s=swap(s,'var meilleur:=-INF','var meilleur:=-INF\n\tvar muet:=-INF\n\tvar sans_son:=""')
    s=swap(s,'if z>meilleur:', '''if delta121l!=0. and comparer:
			var score:float=z-delta121l*(w[4]+(0. if ajustement.is_empty() else ajustement[3]))
			if score>muet:
				muet=score
				sans_son=k
		if z>meilleur:''')
    s=swap(s,'comparaisons121e+=1','''if not sans_son.is_empty() and not empreinte121l.is_empty():
			mesures121l+=1
			if choix!=sans_son:changements121l+=1
		comparaisons121e+=1''')
    out[PILOTE]=(s+(HERE/"Ecoute.gdpart").read_text()).encode()
    s=swap(base[LAB].decode(), "Laboratoire 121k", "Laboratoire 121L")
    s=swap(s, "Alina 121k • combat", "Alina 121L • combat")
    s=swap(s,"bilan.merge(parcours.exporter(inclure121i))","if neurones120:bilan.sons121L=neurones120.pilote.exporter121l()\n\tbilan.merge(parcours.exporter(inclure121i))")
    s=swap(s,'if pression121k:\n\t\t\t\ttexte.text=',r'''if neurones120:texte.text=neurones120.pilote.resume121l()+"\n"+texte.text
			texte.text+="\n\n121L • Modèles adaptés • Anakin par alnmathew et Rex par Anakin (CC BY 4.0), sabre par Manuel W. (CC BY-NC 4.0). Sources et licences • github.com/peps8787/Ovni-updates/blob/main/docs/Alina121L.md"
			if pression121k:
				texte.text=''')
    out[LAB]=s.encode()
    s=swap(base[DIAG].decode(),"CHRONOS 121k","CHRONOS 121L",3)
    s=swap(s,"CHRONOS   /   121k","CHRONOS   /   121L")
    for path in (LAB, PILOTE):
        s=swap(s,digest(base[path]),digest(out[path]))
    out[DIAG]=s.encode()
    entries=ancrages()
    uid="121l-duel-"+digest(json.dumps(entries).encode()+b"".join(v for k,v in sorted(out.items())))[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,requires=[BASE],title="121L • Anakin, Rex et l’écoute d’Alina",
                  summary="Rouvre sans enregistrer. Élimine Anakin au fond du Temple après la garnison. Rex garde ses ordres. Alina peut tomber et apprend des conséquences du motif musical.", entries=entries)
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
