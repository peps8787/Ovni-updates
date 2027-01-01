from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "147-Iska-Alina.zip"
PARENT = "146-iska-f420a71adc99"
BASE_SHA = "0e74c8a76b3aaa6821490f7bc844ff02377332e40337cc48d94ecc3722229b25"
REVISION = "2780cbd2be06438bf1ac646881943f07e5ab2bac"
SHA = "03281685539a17088a3de7f70390929edf9dc357f2bf79d9cccf16f577d332c8"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina147.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina147.sh.part && "
    f"echo '{SHA}  alina147.sh.part' | sha256sum -c - && "
    "mv alina147.sh.part alina147.sh && bash ~/alina147.sh"
)


def digest(data):
    return sha256(data).hexdigest()

def sources():
    assert digest((ROOT/"docs/alina147.sh").read_bytes())==SHA
    plage,mission,front=["iska/"+f+".gd" for f in ("Plage","Mission146","Front146")]
    menu="atelier128/Extension.gd"
    modeles="auto134/Modeles.gd"
    scene="iska/Scene146.gd"
    hud="iska/Viseur146.gd"
    examen="examen127/Examen.gd"
    original={}
    for version,files in [(146,[plage,mission,front,scene,hud]),(141,[examen]),(145,[menu]),(143,[modeles])]:
        archive,=PACKS.glob(f"{version}-*.zip")
        with ZipFile(archive) as z:
            if version==146:
                assert digest(archive.read_bytes())==BASE_SHA and json.loads(z.read("manifest.json"))["id"]==PARENT
            for k in files:original[k]=z.read("payloads/"+k+".bin").decode()
    src=original.copy()
    def change(k,a,b):
        assert src[k].count(a)==1,a
        src[k]=src[k].replace(a,b)
    # 4.4.1 ne connaît pas Basis.scaled_local. Multiplier à droite garde les axes locaux.
    change(scene,".scaled_local(Vector3(1.,maxf(.01,axe.length()),1.))",
           "*Basis.from_scale(Vector3(1.,maxf(.01,axe.length()),1.))")
    # Une série déjà engagée termine son ticket. Pas de nouveau travail automatique sur la plage.
    change(examen,"\tvar now=int(Time.get_unix_time_from_system())\n\tif reprise18771",'''	if get_tree().get_first_node_in_group("iska147"):
		etat="Iska • nouvelles séries en pause"
		return
	var now=int(Time.get_unix_time_from_system())
	if reprise18771''')
    for mode,suffix in (("3B"," --local"),("32B","")):
        line,=[l for l in src[modeles].splitlines() if l.startswith("const COMMANDE_"+mode+"=")]
        change(modeles,line,line.split("=",1)[0]+"="+json.dumps(COMMANDE+suffix))
    src[modeles]=src[modeles].replace(" 143"," 147").replace("alina143","alina147")
    change(modeles,'get("relais")!="143"','get("relais")!="147"')
    src[menu]=src[menu].replace("   /   145","   /   147")
    change(plage,"\tcadrer(0)","\tinstaller147()\n\tcadrer(0)")
    change(plage,"\tinterface.hide()","\tif ticket:stop147(\"Mission originale\")\n\tinterface.hide()")
    change(plage,"func _exit_tree():",'func _exit_tree():\n\tif ticket:stop147("")')
    change(plage,"func _process(dt):", """func _process(dt):
	if simulation:
		if not service.autorise() or service.suspendu or not is_instance_valid(client) or not client.auto121i:
			fin147("Création suspendue")
		elif not pause:simuler147()""")
    src[plage]+=Path(__file__).with_name("atelier.txt").read_text()
    change(mission,"\tfront.reunir(armee)","\tif p.test147:front.plan=p.plan147.duplicate(true)\n\tfront.reunir(armee)")
    change(mission,"\tissue=raison","\tissue=raison\n\tplage.bilan147(self)")
    change(mission,'if precedent!=front.numero:annoncer("Vague %d  •  Renforts adverses"%front.numero)','''if precedent!=front.numero or (front.tick==1 and front.plan):
		if front.plan:
			var ordre=front.plan.vagues[front.numero-1][0]
			var flanc="centre" if abs(ordre[0])<2 else ("gauche" if ordre[0]<0 else "droite")
			var action="Avance" if ordre[2]>0 else ("Repli" if ordre[2]<0 else "Tenue")
			annoncer("Alina • %s • %s • Tir %d/10"%[action,flanc,ordre[3]],5.)
		else:annoncer("Vague %d  •  Renforts adverses"%front.numero)''')
    change(front,"var bleus=[]","var plan={}\nvar bleus=[]")
    change(front,"horloge>=32.","horloge>=(plan.renfort if plan else 32.)")
    change(front,"\tif camp.is_empty()",'''	if plan and (tick*7)%10>=plan.vagues[numero-1][0 if allie else 1][3]:return
	if camp.is_empty()''')
    change(front,"\t\t\tif s.allie and not rouges",'''			if plan:
				var ordre=plan.vagues[numero-1][0 if s.allie else 1]
				var aile=-1. if s.corps.get_index()%2==0 else 1.
				var repli=ordre[5] if (pertes>45 if s.allie else rouges.size()<38) else 0
				but.x=clampf(s.initiale.x*ordre[1]/100.+ordre[0]+aile*ordre[4],-32.,32.)
				but.z=clampf(but.z+(-1. if s.allie else 1.)*(ordre[2]-repli),-36.,21.)
			if s.allie and not rouges''')
    # Les tireurs privilégient la voie demandée, sans augmenter la portée.
    change(front,"var dist=47.*47.","var dist=47.*47.\n\tvar biais=plan.vagues[numero-1][0 if allie else 1][0] if plan else 0")
    change(front,"\t\tif d<dist:", """		if plan:
			if d>=47.*47.:continue
			d+=absf(cible.pos.x-biais)*3.
		if d<dist:""")
    change(hud,'txt(c+Vector2(-330,-145),"ISKA    /    PLAGE DE NACRE",18,MENTHE,660)',
           'txt(c+Vector2(-330,-145),("ALINA   /   "+m.front.plan.nom) if m.front.plan else "ISKA    /    PLAGE DE NACRE",18,MENTHE,660)')
    change(hud,'\tradar()','''	if f.plan:
		var ordre=f.plan.vagues[f.numero-1][0]
		var positionnement="Repli" if f.pertes>45 and ordre[5]>0 else ("Ailes" if ordre[4]>=4 else "Formation")
		fond(Rect2(22,333,255,86),MER)
		txt(Vector2(36,358),"ALINA   /   "+f.plan.nom.left(17),16,MENTHE)
		txt(Vector2(36,384),"%s • axe %+d m"%[positionnement,ordre[0]],17)
		txt(Vector2(36,407),"Tir %d/10 • %d pertes"%[ordre[3],f.pertes],16,GRIS)
	radar()''')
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
        uid = "147-iska-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="147 • Alina dirige la plage d’Iska",
                         summary="Rouvre le jeu. ISKA → Copier 120B. Ctrl+C dans Termux puis colle. Création → Test 3D.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
