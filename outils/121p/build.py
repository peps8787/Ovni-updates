import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121o-v188bis-4ab40fe6b2e8"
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
    path=PACKS/"121o-V188bis.zip"
    assert digest(path.read_bytes())=="bb90291bcf21d9bc4d69c2bbc7574e657d3097031c1394bdcb9b59f5974a6d78"
    with ZipFile(path) as z:
        assert json.loads(z.read("manifest.json"))["id"]==BASE
        return {k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG,"ovni/Corps70.gd"]+["v188bis/"+x.name for x in sorted((HERE/"v188bis").glob("*.gd"))]+["ovni/"+x+".gd" for x in SCRIPTS]}

def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121p.dat", DIAG: "Secours109-D121p.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"] == BASE
        entry.update(id=uid, version="121p", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (12,30,36):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121L","121m","121n","121o"]','"121L","121m","121n","121o","121p"]')
        else:
            s=swap(s,'"121o"]','"121o","121p"]',6)
            s=swap(s,"const SOURCES := {",f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path]=(s[:start]+"\n  "+json.dumps(entry)+","+s[start:]).encode()


def bataille():
    entries=[]
    def patch(path, before, after):
        entries.append(dict(path=path, op="anchor", anchor=before, replacement=after))
    operation="origine119/play/Operation.gd"
    patch(operation,'else:map.add_child(map.solids)','else:map.assemble(game,false,false)')
    patch(operation,'elif interieur_bis:call("construire_bis")','elif interieur_bis:call("construire_bis",map)')
    patch(operation,'say("Hall vitré sécurisé • cessez le feu" if has_method("construire_bis")',
          'say("Parvis sécurisé • cessez le feu" if has_method("construire_bis")')
    patch("origine119/Pont.gd",'bis.text="TEST V188 bis  •  Assaut du Temple"','bis.text="TEST V188 bis  •  Parvis et Temple"')
    patch("origine119/Pont.gd",'bis.text="Ouverture des galeries…"','bis.text="Déploiement sur le parvis…"')
    hud="origine119/play/Controls.gd"
    patch(hud,'var team=op.units+op.game.guards','var team=op.effectifs_bis() if op.has_method("effectifs_bis") else op.units+op.game.guards')
    patch(hud,'op.stage<3 and not op.has_method("construire_bis")','op.stage in [0,1,2]')
    patch(hud,'if op.battle and not op.finished and not op.has_method("construire_bis"):','if op.battle and not op.finished and (not op.has_method("construire_bis") or not op.entered):')
    cible="if other.allied==allied or other.health<=0.: continue"
    patch("origine119/play/HallGuard.gd",cible,
          'if other.allied==allied or other.health<=0. or (op.has_method("construire_bis") and other.get("deploying")): continue')
    a='if game.manual and (game.manual.deck or not game.manual.beach and eye.z<32.):'
    patch("origine119/powers/Actions.gd",a,a.replace("eye.z<32.","(eye.z<32. or (game.manual.has_method(\"construire_bis\") and game.manual.stage==6))"))
    return entries


def build(dest):
    base=sources()
    corps="ovni/Corps70.gd"
    s=swap(base[LAB].decode(),"Laboratoire 121o","Laboratoire 121p")
    s=swap(s,"Alina 121o • combat","Alina 121p • combat")
    out={LAB:s.encode()}
    s=swap(base[corps].decode(),'if g.manual and g.manual.has_method("sur_carte_bis"):global_position=Vector3(2.,0,16.)',
           'if g.manual and g.manual.has_method("sur_carte_bis"):global_position=p.global_position+Vector3.RIGHT*1.6')
    out[corps]=s.encode()
    s=swap(base[DIAG].decode(),"CHRONOS 121o","CHRONOS 121p",3)
    s=swap(s,"CHRONOS   /   121o","CHRONOS   /   121p")
    for path in (LAB,corps):
        s=swap(s,digest(base[path]),digest(out[path]))
    out[DIAG]=s.encode()
    for path in sorted((HERE/"v188bis").iterdir()):
        if path.suffix in [".gd",".tscn"]:out["v188bis/"+path.name]=path.read_bytes()
    entries=bataille()
    uid="121p-v188bis-"+digest(b"".join(out.values())+json.dumps(entries).encode())[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,requires=[BASE],title="121p • TEST V188 bis • Parvis et Temple",
        summary="Rouvre sans enregistrer. TEST V188 bis démarre sur le parvis. Deux escouades, renforts selon les pertes, étage historique et retour au parvis.",entries=entries)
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
