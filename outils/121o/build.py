import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121n-temple-f2b3817480f6"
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
    path=PACKS/"121n-Alina.zip"
    assert digest(path.read_bytes())=="a8b0845b815e2cd5cf40fdfa364e41fe48cb44e3b1c38e3fe74ce92a8760a18e"
    with ZipFile(path) as z:
        assert json.loads(z.read("manifest.json"))["id"]==BASE
        return {k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG]+["ovni/"+x+".gd" for x in SCRIPTS]}

def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121o.dat", DIAG: "Secours109-D121o.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121o", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (11,29,35):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121L","121m","121n"]','"121L","121m","121n","121o"]')
        else:
            s=swap(s,'"121n"]','"121n","121o"]',6)
            s=swap(s,"const SOURCES := {",f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path]=(s[:start]+"\n  "+json.dumps(entry)+","+s[start:]).encode()


def bataille():
    entries=[]
    def patch(path, before, after):
        entries.append(dict(path=path, op="anchor", anchor=before, replacement=after))
    origin="origine119/"
    a="\tb.pressed.connect(func():\n\t\tif menu.charge:return"
    patch(origin+"Pont.gd",a,(HERE/"menu.gdpart").read_text()+a)
    a='manual=preload("res://origine119/play/Operation.gd").new()'
    patch(origin+"Parvis.gd",a,'manual=load("res://v188bis/Mission.gd").new() if scene_file_path=="res://v188bis/Parvis.tscn" else '+a[7:])
    operation=origin+"play/Operation.gd"
    a='map.assemble(game,beach,differe)\n\tif differe:'
    patch(operation,a,'''var interieur_bis:=has_method("construire_bis")
	if not interieur_bis:map.assemble(game,beach,differe)
	else:map.add_child(map.solids)
	if differe and not interieur_bis:''')
    a='if not flux:\n\t\t\tgallery=load('
    patch(operation,a,a.replace("not flux","not flux and not interieur_bis"))
    a='elif beach:\n\t\tmodels=UNIT.droids()'
    patch(operation,a,'elif interieur_bis:call("construire_bis")\n\t'+a)
    a='battle=preload("res://origine119/ztt/Battle53.gd").new()'
    patch(operation,a,'battle=load("res://v188bis/Bataille.gd").new() if interieur_bis else '+a[7:])
    a='if temple_v9 and not visite92:\n\t\tsiege93='
    patch(operation,a,a.replace('not visite92','not visite92 and not interieur_bis'))
    a='say("Hangar sécurisé • cessez le feu")'
    patch(operation,a,'say("Hall vitré sécurisé • cessez le feu" if has_method("construire_bis") else "Hangar sécurisé • cessez le feu")')
    hud=origin+"play/Controls.gd"
    a='"TEST 188" if op.bis else "TEST 188"'
    patch(hud,a,'"V188 bis" if op.has_method("construire_bis") else '+a)
    a='if op.battle and not op.finished:\n\t\t\tcaption("IO %d PV'
    patch(hud,a,a.replace('not op.finished','not op.finished and not op.has_method("construire_bis")'))
    a='if not op.visite92 and not op.beach and op.stage<3:'
    patch(hud,a,a[:-1]+' and not op.has_method("construire_bis"):')
    duel='play/Duel121L.gd'
    a='const SOL:=5.75'
    patch(duel,a,a+'\nvar decalage:=Vector3.ZERO')
    a='boss.setup_hall(op,Vector3(30,SOL,-42.6),false)'
    patch(duel,a,a.replace('),false',')+decalage,false'))
    a='boss.position=Vector3(30,SOL+.145*clampf(minf(d/.6+.5,11.5-d/.6),0.,6.),-42.6+d)'
    patch(duel,a,a+'+decalage')
    a='boss.position=boss.position.clamp(Vector3(16.6,SOL,-43.4),Vector3(43.4,SOL,-21.6))'
    patch(duel,a,a.replace('),Vector3',')+decalage,Vector3').replace('-21.6))','-21.6)+decalage)'))
    a='etat="Rejoins le hangar"'
    patch(duel,a,'etat="Rejoins le hall vitré" if decalage!=Vector3.ZERO else "Rejoins le hangar"')
    return entries


def build(dest):
    base=sources()
    corps="ovni/Corps70.gd"
    with ZipFile(PACKS/"70-Alina.zip") as z:
        base[corps]=z.read("payloads/"+corps)
    s=swap(base[LAB].decode(),"Laboratoire 121n","Laboratoire 121o")
    s=swap(s,"Alina 121n • combat","Alina 121o • combat")
    out={LAB:s.encode()}
    a='func sur_carte(p:Vector3)->bool:'
    s=swap(base[corps].decode(),a,a+'''
	if jeu and jeu.manual and jeu.manual.has_method("sur_carte_bis"):return jeu.manual.sur_carte_bis(p)''')
    a='global_position=p.global_position'
    s=swap(s,a,a+'''
	if g.manual and g.manual.has_method("sur_carte_bis"):global_position=Vector3(2.,0,16.)''')
    a='\t\tchoisir()\n\tvar vitesse:=4.1'
    s=swap(s,a,'''		choisir()
		if jeu.manual.has_method("orienter_bis"):direction=jeu.manual.orienter_bis(global_position,objectif,direction)
	var vitesse:=4.1''')
    out[corps]=s.encode()
    s=swap(base[DIAG].decode(),"CHRONOS 121n","CHRONOS 121o",3)
    s=swap(s,"CHRONOS   /   121n","CHRONOS   /   121o")
    for path in (LAB,corps):
        s=swap(s,digest(base[path]),digest(out[path]))
    out[DIAG]=s.encode()
    for path in sorted((HERE/"v188bis").iterdir()):
        if path.suffix in [".gd",".tscn"]:out["v188bis/"+path.name]=path.read_bytes()
    entries=bataille()
    uid="121o-v188bis-"+digest(b"".join(out.values())+json.dumps(entries).encode())[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,requires=[BASE],title="121o • TEST V188 bis • Assaut du Temple",
        summary="Rouvre sans enregistrer. Nouvelle bataille sous TEST 188. Trois galeries, renforts, escaliers et duel au hall vitré.",entries=entries)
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
