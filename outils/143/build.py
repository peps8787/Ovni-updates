"""143 : horloge libre sur les ressources existantes de la 142."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "143-Duree-libre.zip"
PARENT = "142-alina-0f83202e4582"
BASE_SHA = "187372b653723ddca186a254ddd41dd7786f92adeb8d0c1b6f653086c895f82d"
REVISION = "e8b06dcde17a6a48165ff48e5d103558c1b6a1a5"
SHA = "f07a1456af1b54360a260f203d135ac81e4ce547923a8c69a4aad55cde588643"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina143.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina143.sh.part && "
    f"echo '{SHA}  alina143.sh.part' | sha256sum -c - && "
    "mv alina143.sh.part alina143.sh && bash ~/alina143.sh"
)


def digest(data):
    return sha256(data).hexdigest()


def sources():
    assert digest((ROOT/"docs/alina143.sh").read_bytes()) == SHA
    profils, labo = "auto134/Modeles.gd", "auto134/Labo.gd"
    partition, banc = "auto134/PartitionLibre.gd", "auto134/BancLibre.gd"
    actrice = "ahsoka133/Alliee.gd"
    original = {}
    for version, fichiers in (("142", [profils, labo, "atelier128/Extension.gd", "atelier128/Vue.gd", "temple130k/Cartes.gd"]),
                             ("139", [partition, banc]), ("138", [actrice])):
        archive, = PACKS.glob(version+"-*.zip")
        with ZipFile(archive) as z:
            m=json.loads(z.read("manifest.json"))
            if version == "142":
                assert digest(archive.read_bytes())==BASE_SHA and m["id"]==PARENT
            for k in fichiers:
                e, = (e for e in m["entries"] if e["path"]==k)
                data=z.read("payloads/"+k+".bin")
                assert digest(data)==e.get("new",e.get("sha256"))
                original[k]=data.decode()
    src={k:t.replace(" 142"," 143").replace("alina142.sh","alina143.sh") for k,t in original.items()}
    def patch(k, a, b):
        assert src[k].count(a)==1, (k, a)
        src[k]=src[k].replace(a,b)

    for mode,suffixe in (("3B"," --local"),("32B","")):
        ligne, = (l for l in src[profils].splitlines() if l.startswith("const COMMANDE_"+mode+"="))
        patch(profils,ligne,ligne.split("=",1)[0]+"="+json.dumps(COMMANDE+suffixe))
    patch(profils,'!="142"', '!="143"')
    patch(partition,'return {"pistes_vierges":true,','return {"duree143":true,"pistes_vierges":true,')
    patch(partition,'if not x is Dictionary or x.size()!=PISTES.size()+2:return {}',
          'if not x is Dictionary or x.size()!=PISTES.size()+2+int(x.has("duree")):return {}')
    patch(partition,'var p={"saut":int(saut)}','''var p={"saut":int(saut)}
	if x.has("duree"):
		var secondes=x.duree
		if not (secondes is int or secondes is float) or not is_finite(secondes) or secondes<=0.:return {}
		p.duree=float(secondes)''')
    patch(partition,'var facteur=maxf(1.,limite/(court*intervalles.size()))','''var minimum=limite/(court*intervalles.size())
	if p.has("duree"):
		# La consigne inclut les transitions. Les écarts angulaires imposent
		# seulement une durée minimale. Les anciens gestes gardent leur horloge.
		var corps=maxf(total*minimum,p.duree-2.*BORD)
		for i in intervalles.size():intervalles[i]=(intervalles[i]/total)*corps
		return {"dt":intervalles,"duree":corps+2.*BORD}
	var facteur=maxf(1.,minimum)''')
    patch(partition,'texte+="\\n%d départs au Temple', '''if p.has("duree"):
		texte+="\\nDurée choisie par Alina • %.2f s"%p.duree
		if horloge(p).duree>p.duree+.001:texte+=" • allongée pour respecter la vitesse des articulations"
	texte+="\\n%d départs au Temple''')
    patch(banc,'	if h.duree>3.9:return {"motif":"rotations trop rapides pour ce rythme"}\n','')
    patch(banc,'''	var n=maxi(28,ceili(24.*h.duree))
	for i in n+1:
		var f=float(i)/n''','''	# Les courbes ont au plus six clés. Pour un geste long, échantillonner
	# chaque intervalle, les fondus et le saut sans boucler sur les secondes.
	var phases=[]
	if h.duree<=4.:
		var n=maxi(28,ceili(24.*h.duree))
		for i in n+1:phases.append(float(i)/n)
	else:
		var bord=Libre.BORD/h.duree
		for i in 6:
			phases.append(bord*i/6.)
			phases.append(1.-bord*i/6.)
		var t=bord
		var pas=ceili(96./h.dt.size())
		for intervalle in h.dt:
			var duree=intervalle/h.duree
			for i in pas:phases.append(clampf(t+duree*i/pas,0.,1.))
			t+=duree
		phases.append(1.-bord)
		if p.saut:
			var centre=bord+(1.-2.*bord)*(.10+.16*p.saut)
			for i in range(-8,9):phases.append(centre+i*.04/h.duree)
		phases.sort()
	for f in phases:''')
    # Un geste abandonné ne doit jamais conserver des minutes de recharge.
    patch(actrice,'func penser(c,_ami):','''func interrompre_libre():
	if not horloge:return
	geste=-1.
	horloge={}
	geste_appris={}
	cadence=minf(cadence,.08)

func penser(c,_ami):''')
    patch(actrice,'	if cible!=u:\n		geste=-1.', '	if cible!=u:\n		interrompre_libre()\n		geste=-1.')
    patch(actrice,'	var hauteur=-.1\n	if contact:', '''	var hauteur=-.1
	if not contact or not programme:interrompre_libre()
	if contact:''')
    patch(actrice,'if cadence<=0. and global_position.distance_to(cible.global_position)', 'if cadence<=0. and (not horloge or geste<0.) and global_position.distance_to(cible.global_position)')
    patch(labo,'Gestes de Qwen','Gestes d’Alina')
    patch(labo,'Alina compare chaque nouvelle proposition aux gestes connus.', 'Avec le relais 143, Alina choisit la durée totale. Les gestes antérieurs gardent leur rythme. Alina compare chaque nouvelle proposition aux gestes connus.')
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
        uid = "143-duree-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="143 • Durée libre des gestes d’Alina",
                         summary="Rouvre Godot puis Mes compagnons → Ahsoka • Auto → Gestes → Copier 120B. Dans Termux, remplace le relais après la série en cours. Les anciens gestes sont conservés.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
