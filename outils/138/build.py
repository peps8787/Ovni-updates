"""Repartir des scripts réellement diffusés en 137b. Aucun geste préenregistré."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
PARENT = "137b-programme-eea6fe19f1b9"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def sources():
    with ZipFile(PACKS / "137b-Programme-Termux.zip") as archive:
        manifest = json.loads(archive.read("manifest.json"))
        assert manifest["id"] == PARENT
        base = {}
        for entry in manifest["entries"]:
            path = entry["path"]
            data = archive.read("payloads/" + path + ".bin")
            assert digest(data) == entry.get("new", entry.get("sha256"))
            base[path] = data.decode()
    src = base.copy()

    def patch(path, before, after, count=1):
        assert src[path].count(before) == count, (path, before)
        src[path] = src[path].replace(before, after)

    def fragment(name):
        return (HERE / (name + ".gdpart")).read_text()

    A, C = "ahsoka133/Alliee.gd", "ahsoka133/Corps.gd"
    E, L, G = "auto134/Ecole.gd", "auto134/Labo.gd", "auto134/Geste.gd"
    libre = 'const Libre=preload("res://auto134/PartitionLibre.gd")'
    for name in ["PartitionLibre.gd", "BancLibre.gd"]:
        src["auto134/" + name] = (HERE / name).read_text()
    patch("atelier128/Extension.gd", "CHRONOS   /   137b", "CHRONOS   /   138", 2)
    patch("auto134/ProgrammeTermux.gd", "question=e.Geste.demande(e.gestes,e.retour)",
          'question=e.Libre.demande(e.gestes,e.retour) if modele=="Qwen 3B" else e.Geste.demande(e.gestes,e.retour)')
    # Conserver l'ordre des pistes dans le schéma soumis au moteur de grammaire.
    patch("auto134/ProgrammeTermux.gd", "var corps=JSON.stringify(envoi)",
          'var corps=JSON.stringify(envoi,"",false)')
    patch(G, '	if gestes:', '	if gestes and not gestes.back().poses.has("rythme"):')
    patch(G, 'static func source(g):', '''static func source(g):
	if g.poses.has("rythme"):return preload("res://auto134/PartitionLibre.gd").source(g)''')
    patch(G, 'Geste %d • %s • %d départs', 'Geste %d • %s • variante • %d départs')
    patch("auto134/BancGestes.gd", '		var autre=[]', '''		if g.poses.has("rythme"):continue
		var autre=[]''')
    patch(E, 'var gestes=[]', libre + '''
const BancLibre=preload("res://auto134/BancLibre.gd")
var gestes=[]''')
    patch(E, '		if not g is Dictionary or not Geste.lire(g.get("poses")):return false', '''		if not g is Dictionary:return false
		var poses=Libre.lire(g.get("poses"))
		if poses:
			if g.get("modele")!="Qwen 3B" or not g.get("contact") is bool:return false
		else:
			poses=Geste.lire(g.get("poses"))
			if not poses:return false''')
    patch(E, '"poses":Geste.lire(g.poses)', '"poses":poses')
    patch(E, '	gestes=lus', '''		if poses.has("rythme"):lus.back().contact=g.contact
	gestes=lus''')
    patch(E, base[E][base[E].index("func debut_geste"):base[E].index("func cible_serie")], fragment("Selection") + "\n")
    patch(E, '''		var poses=Geste.lire(candidat)
		var motif=BancGestes.tester(self,poses) if poses else "pose ou valeur invalide"''', '''		var libre=modele=="Qwen 3B"
		var poses=Libre.lire(candidat) if libre else Geste.lire(candidat)
		var test={"motif":"pose ou valeur invalide"}
		if poses:
			if libre:test=BancLibre.tester(self,poses)
			else:test.motif=BancGestes.tester(self,poses)
		var motif=test.motif''')
    patch(E, '			rotation_geste=0', '''			if libre:gestes.back().contact=test.contact
			rotation_geste=0
			rotation_repos=0''')
    patch(E, '			ok=true', '''			if libre:
				retour="v%d • geste %d • création libre • "%[v.version,id]+("contact au banc 3D" if test.contact else "hors combat")
			ok=true''')
    patch(C, 'var moteur\n', libre + '\nvar moteur\n')
    patch(C, '	rig.reset_bone_poses()', '	get_child(0).rotation.y=0.\n	rig.reset_bone_poses()')
    patch(C, '	var attaque=sin(PI*clampf(f,0.,1.))', '''	var libre=f>=0. and f<=1. and etat.get("poses",{}).has("rythme")
	var attaque=0. if libre else sin(PI*clampf(f,0.,1.))''')
    patch(C, '	if f>=0. and f<=1. and etat.get("poses",{}):', '''	var racine=Vector3.ZERO
	if libre:
		var h=etat.get("horloge",{})
		if not h:h=Libre.horloge(etat.poses)
		racine=Libre.appliquer(v,etat.poses,f,h)
	elif f>=0. and f<=1. and etat.get("poses",{}):''')
    patch(C, '	for n in v:', '''	get_child(0).rotation.y=racine.x
	for n in v:''')
    patch(C, '.32*signaux["flex"+s]*mouvement', '.32*signaux["flex"+s]*mouvement*(1.-racine.z)')
    patch(C, '		var force=attaque', '''		if libre:
			bras(i,bassin*buste,v["haut"+s],v["avant"+s],v["lame"+s])
			continue
		var force=attaque''')
    patch(C, '	position.y=.001-sol*ECHELLE', '	position.y=.001-sol*ECHELLE+racine.y')
    patch(A, 'var geste_appris={}', libre+'''
var geste_appris={}
var horloge={}
var horloge_repos={}
var repos={}
var temps_repos=0.
var delai_repos=0.''')
    patch(A, '			cadence=programme.get("tempo",6.3)*.1', '''			horloge=Libre.horloge(geste_appris.poses) if geste_appris.get("poses",{}).has("rythme") else {}
			cadence=horloge.duree+.08 if horloge else programme.get("tempo",6.3)*.1''')
    patch(A, '		if not programme:geste_appris={}', '''		if not programme:
			if horloge:geste=-1.
			horloge={}
			geste_appris={}''')
    patch(A, '		geste+=minf(dt,.04)/(programme.get("coupe",46)*.01)', '''		if geste>=0.:geste+=minf(dt,.04)/(horloge.duree if horloge else programme.get("coupe",46)*.01)''')
    patch(A, base[A][base[A].index('	aspect.animer(dt,marche,'):], fragment("Combat"))
    patch(L, "Chaque geste doit changer la trajectoire des sabres et atteindre les six cibles du banc 3D.",
          "Le 3B écrit une animation libre. Le 1,5B crée une variante en trois poses.")
    patch(L, '	texte.text+="\\n\\nLes poses se lisent', r'''	if g.poses.has("rythme"):
		texte.text+="\n\nChaque chiffre est une position de 0 à 8. Lis chaque ligne de gauche à droite sur toute la durée. Le 3B choisit aussi le rythme et le saut.\nLes gestes qui touchent la cible au banc servent au combat. Les autres se jouent au repos près d’Alina."
		return
	texte.text+="\n\nLes poses se lisent''')
    patch(L, 'Au Temple, les gestes alternent à chaque attaque, en commençant par le plus récent.',
          'Au Temple, les attaques libres ont priorité sur les variantes.')
    patch(L, '	var periode=2.7 if ralenti else 1.65', '''	if g.poses.has("rythme"):
		var h=ecole.Libre.horloge(g.poses)
		var duree_libre=h.duree*(2. if ralenti else 1.)
		var f=fposmod(temps,duree_libre+.42)/duree_libre
		modele.animer(dt,false,{"code":source,"geste":f if f<=1. else -1.,"cible":g.contact,"poses":g.poses,"horloge":h})
		mesure.text="%s • création libre %d • %.2f s"%[g.modele,g.id,h.duree]+(" • ralenti ×½" if ralenti else "")
		return
	var periode=2.7 if ralenti else 1.65''')
    return base, {k: v for k, v in src.items() if v != base.get(k)}


def construire():
    base, src = sources()
    entries = []
    dest = PACKS / "138-Mouvements-Libres.zip"
    with ZipFile(dest, "w") as archive:
        def write(path, data):
            archive.writestr(ZipInfo(path), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            if k in base:
                old = digest(base[k].encode())
                entry = dict(path=k, op="legacy", old=old, normalized=old, new=digest(data))
            else:
                entry = dict(path=k, op="write", sha256=digest(data))
            entries.append(entry)
            write("payloads/" + k + ".bin", data)
        uid = "138-libre-" + digest(json.dumps(entries).encode())[:12]
        manifest = dict(id=uid, requires=[PARENT], entries=entries,
                        title="138 • Ahsoka • Mouvements libres de Qwen 3B",
                        summary="Ferme et rouvre le projet. Active Auto avec le 3B. Mes compagnons → Ahsoka → Gestes. Les anciennes variantes restent lisibles.")
        write("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
