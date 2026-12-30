import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121v-rempart-6a951f02"
LAB = "ovni/Atelier109.gd"
DIAG = "ovni/Diagnostic47.gd"
SCRIPTS = ["AtelierSecours109k", "RechercheSecours109g", "Secours109"]


def digest(data):
    return sha256(data).hexdigest()


def swap(text, old, new, n=1):
    if text.count(old) != n:
        raise ValueError(f"Ancre inattendue {old!r}")
    return text.replace(old, new)


def secours(base, out, uid):
    copies = {LAB: "AtelierSecours109k-121w.dat", DIAG: "Secours109-D121w.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"].startswith("121p-")
        entry.update(id=uid, version="121w", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (13,31,37):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121L","121m","121n","121o","121p"]','"121L","121m","121n","121o","121p","121w"]')
        else:
            s=swap(s,'"121p"]','"121p","121w"]',6)
            s=swap(s,"const SOURCES := {",f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path]=(s[:start]+"\n  "+json.dumps(entry)+","+s[start:]).encode()



def build(dest):
    with ZipFile(PACKS/"121p-V188bis.zip") as z:
        base={k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG]+["ovni/"+x+".gd" for x in SCRIPTS]}
    s=base[LAB].decode().replace("Laboratoire 121p","Laboratoire 121w").replace("Alina 121p • combat","Alina 121w • combat")
    s=swap(s,"func configurer121h():",(HERE/"accord.gd").read_text()+"func configurer121h():\n\taccord121w()")
    s=swap(s,"\tduo117.attendre121h=true\n\tessais121i=0","\tif lire_i(REFLEXION_W,16)==\"on\" and not get_parent().prive79:mode121i(true)\n\tduo117.attendre121h=true\n\tessais121i=0")
    s=swap(s,"\tparcours.actif=valeur",'\tparcours.actif=valeur\n\tif not memoire.ecrire(REFLEXION_W,"on" if valeur else "off"):statut="Préférence de réflexion non enregistrée."')
    out={LAB:s.encode()}
    s=swap(base[DIAG].decode(),digest(base[LAB]),digest(out[LAB]))
    out[DIAG]=s.replace("CHRONOS 121p","CHRONOS 121w").replace("CHRONOS   /   121p","CHRONOS   /   121w").encode()
    uid="121w-alina-"+digest(out[LAB])[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,title="121w • Alina et Termux",summary="Mémorise la réflexion Termux. Accord unique L624 et activation Termux sur le journal autorisé. Autres validations manuelles.",requires=[BASE],entries=[])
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
