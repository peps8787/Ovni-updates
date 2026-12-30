import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
BASE = "121w-alina-9d5d12c05321"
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
    copies = {LAB: "AtelierSecours109k-121x.dat", DIAG: "Secours109-D121x.dat"}
    for k, name in copies.items():
        out["ovni/" + name] = out[k]
    for script in SCRIPTS:
        path = "ovni/" + script + ".gd"
        s = base[path].decode()
        start = s.index("[", s.index("const VERSIONS")) + 1
        entry = json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
        assert entry["id"].startswith("121w-")
        entry.update(id=uid, version="121x", diag=digest(out[DIAG]))
        if script == "AtelierSecours109k":
            entry.update(sha=digest(out[LAB]), source=copies[LAB])
        elif script == "RechercheSecours109g":
            for i in (14,32,38):
                s=swap(s,f"VERSIONS[{i}]", f"VERSIONS[{i+1}]")
            s=swap(s,'"121L","121m","121n","121o","121p","121w"]','"121L","121m","121n","121o","121p","121w","121x"]')
        else:
            s=swap(s,'"121w"]','"121w","121x"]',6)
            s=swap(s,"const SOURCES := {",f'const SOURCES := {{\n  "{digest(out[DIAG])}": "{copies[DIAG]}",')
        out[path]=(s[:start]+"\n  "+json.dumps(entry)+","+s[start:]).encode()



def build(dest):
    with ZipFile(PACKS/"121w-Alina.zip") as z:
        base={k:z.read("payloads/"+k+".bin") for k in [LAB,DIAG]+["ovni/"+x+".gd" for x in SCRIPTS]}
    s=base[LAB].decode().replace("Laboratoire 121w","Laboratoire 121x").replace("Alina 121w • combat","Alina 121x • combat")
    import base64,zlib
    from combat import combat
    data=(PACKS.parent/'docs/reveil121x.py').read_bytes()
    cmd="python3 -c 'import zlib,base64,sys;sys.stdout.buffer.write(zlib.decompress(base64.b64decode(sys.argv[1])))' "+base64.b64encode(zlib.compress(data)).decode()+" > ~/reveil121x.py.part && mv ~/reveil121x.py.part ~/reveil121x.py && python3 ~/reveil121x.py"
    a="func copier_i():"
    s=swap(s,a,"const COMMANDE121X="+json.dumps(cmd)+"\n"+(HERE/"reveil.gd").read_text()+"\n"+a)
    a='bouton(actions,"Copier la commande",copier_i)'
    s=swap(s,a,'if lie:bouton(actions,"Copier veille",copier121x)\n\t'+a)
    s=swap(s,'Lance une seule session Termux.','Pour démarrer automatiquement, colle « Copier veille » dans une session Termux séparée. Garde-la ouverte. Relance avec python3 ~/reveil121x.py.')
    for a in ['var temporaire:bool=resultat!=OK or http in [0,502,503,504]','var msg:="Modèle 18770 en chargement."']:
        s=swap(s,a,'if resultat==HTTPRequest.RESULT_CANT_CONNECT:reveil121x()\n\t\t'+a)
    s=swap(s,'pression121k.resume()', 'pression121k.resume().replace("5 adversaires contre Alina","Ciblage général • suivi de 5 poursuivants").replace("comparaison sans poursuite","Ciblage général • sans poursuite spéciale")')
    s=swap(s,"Menace V188 • ","Poursuite spéciale • ")
    out={LAB:s.encode()}
    s=swap(base[DIAG].decode(),digest(base[LAB]),digest(out[LAB]))
    out[DIAG]=s.replace("CHRONOS 121w","CHRONOS 121x").replace("CHRONOS   /   121w","CHRONOS   /   121x").encode()
    entries=combat()
    uid="121x-combat-"+digest(out[LAB]+json.dumps(entries).encode())[:12]
    secours(base,out,uid)
    manifest=dict(id=uid,title="121x • Combat en équipe",summary="Alina ciblable toute la partie, duel mobile et veille Termux optionnelle.",requires=[BASE],entries=entries)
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
