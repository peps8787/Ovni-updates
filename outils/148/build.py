from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "148-Atelier-Iska.zip"
PARENT = "147-iska-ba6214ae6a13"
BASE_SHA = "d257820188b6a01c593c1c8a494d503ca6b94e796ef79d4a1021258634fc877a"
REVISION = "708b84ccf4a7b619b42915dad123c862306a786f"
SHA = "38c1cf06817b34774e8a50693d4ab37addcfbbdd18225cec63d4d24dc50af231"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina148.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina148.sh.part && "
    f"echo '{SHA}  alina148.sh.part' | sha256sum -c - && "
    "mv alina148.sh.part alina148.sh && bash ~/alina148.sh"
)


def digest(data):
    return sha256(data).hexdigest()

def sources():
    assert digest((ROOT/"docs/alina148.sh").read_bytes())==SHA
    plage,mission,front=["iska/"+f+".gd" for f in ("Plage","Mission146","Front146")]
    menu="atelier128/Extension.gd"
    modeles="auto134/Modeles.gd"
    hud="iska/Viseur146.gd"
    archive=PACKS/"147-Iska-Alina.zip"
    with ZipFile(archive) as z:
        assert digest(archive.read_bytes())==BASE_SHA and json.loads(z.read("manifest.json"))["id"]==PARENT
        original={k:z.read("payloads/"+k+".bin").decode() for k in (plage,mission,front,hud,menu,modeles)}
    obs="iska/Observateur.gd"
    with ZipFile(PACKS/"145-Iska-Plage.zip") as z:
        data=z.read("payloads/"+obs+".bin")
        assert digest(data)=="c7d13c4584f43e9fc11742b23ab8afb019e1d6c3f3b5dc07b8f1485122c99117"
        original[obs]=data.decode()
    src=original.copy()
    def change(k,a,b,n=1):
        assert src[k].count(a)==n,a
        src[k]=src[k].replace(a,b)
    def lire(n):
        return Path(__file__).with_name(n+".txt").read_text()
    change(menu,"CHRONOS   /   147","CHRONOS   /   148",2)
    change(modeles,"bash ~/alina147.sh.","bash ~/alina148.sh.")
    change(modeles,"Commande 147","Commande 148")
    change(modeles,"Alina 147","Alina 148")
    change(modeles,'get("relais")!="147"','get("relais")!="148"')
    for mode,suffix in (("3B"," --local"),("32B","")):
        line,=[l for l in src[modeles].splitlines() if l.startswith("const COMMANDE_"+mode+"=")]
        change(modeles,line,line.split("=",1)[0]+"="+json.dumps(COMMANDE+suffix))
    assert src[plage].endswith(Path(__file__).parents[1].joinpath("147/atelier.txt").read_text())
    src[plage]=src[plage].split('const FICHIER=')[0]+lire("atelier")+lire("terrain")
    change(plage,'\tinterface.hide()','\tafficher148(plan147 if test147 else {})\n\tinterface.hide()')
    change(plage,'if ticket:stop147("")','if ticket:stop147("",false)')
    change(front,'for i in reserve.size():reserve[i].vague=1 if i<120 else (2 if i<235 else 3)',
           'var tailles=plan.get("groupes",[120,115])\n\tfor i in reserve.size():reserve[i].vague=1 if i<tailles[0] else (2 if i<tailles[0]+tailles[1] else 3)')
    change(front,'# Les centres','for b in plan.get("abris",[]):bloc(Vector3(b[0],0,b[1]),b[2]*.5,b[3]*.5,b[4])\n\t# Les centres')
    change(front,'plan.vagues[numero-1][','ordres[',3)
    change(front,'numero+=1','numero+=1\n\tif plan:ordres=plan.vagues[numero-1].duplicate(true)')
    change(front,'\tdebarquer(a)\n','\tdebarquer(a)\n\tif plan.has("regles"):calcul148()\n')
    change(front,'salves.append([p,q,0 if allie else 1,false])','tirs148[0 if allie else 1]+=1\n\tsalves.append([p,q,0 if allie else 1,false])')
    src[front]+=lire("ordres")
    change(mission,'front.plan.vagues[front.numero-1][0]','front.ordres[0]')
    change(mission,'var precedent=front.numero','var precedent=front.numero\n\tvar avant=front.ordres[0] if front.plan else []')
    change(mission,'(front.tick==1 and front.plan)','(front.plan and (front.tick==1 or avant!=front.ordres[0]))')
    change(hud,'f.plan.vagues[f.numero-1][0]','f.ordres[0]')
    # La vue en plan doit elle aussi suivre la simulation.
    debut=src[obs].index("\tfor troupe in a.troupes:")
    fin=src[obs].index("\tfor i in a.lourds.size():")
    ancien=src[obs][debut:fin]
    change(obs,ancien,"""	if monde.simulation:
		for u in monde.simulation.bleus:point(cam.unproject_position(u.pos),BLEU,3.)
		for u in monde.simulation.rouges:point(cam.unproject_position(u.pos),OR if u.camp=="Droideka" else ROUGE,2.7)
	else:
"""+''.join("\t"+l for l in ancien.splitlines(keepends=True)))
    change(plage,"\t\tfx.animer(temps)","\t\tif not simulation:fx.animer(temps)")
    return original,src


def construire():
    original, src = sources()
    dest = PACKS / NOM
    entries = []
    with ZipFile(dest, "w") as archive:
        def ecrire(k, data):
            archive.writestr(ZipInfo(k), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            ancien = digest(original[k].encode())
            assert ancien != digest(data)
            entries.append(dict(path=k, op="legacy", old=ancien, normalized=ancien, new=digest(data)))
            ecrire(f"payloads/{k}.bin", data)
        uid = "148-iska-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="148 • Atelier de création sur Iska",
                         summary="Rouvre le jeu. ISKA → Copier 120B. Ctrl+C dans Termux puis colle. Création → simulation → Test 3D.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
