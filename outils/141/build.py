"""Recomposer les sources installées 140d. Aucun projet privé requis."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "141-Cartes-3D.zip"
PARENT = "140d-gestes-32d0586abe05"
BASE_SHA = "d4bda30fba89ea2cc50030ea0a5421169b456e371043b66901c643f6c13ec3d0"
REVISION = "c286fd13bc17b1cf76b33a94468a3811bb243f56"
SHA = "4a5bb07258a9256428503704bd070a89385d34df9e2780952c23791a31bbb5bd"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina141.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina141.sh.part && "
    f"echo '{SHA}  alina141.sh.part' | sha256sum -c - && "
    "mv alina141.sh.part alina141.sh && bash ~/alina141.sh"
)


def digest(data):
    return sha256(data).hexdigest()


def sources():
    assert digest((ROOT / "docs/alina141.sh").read_bytes()) == SHA
    profils, labo = "auto134/Modeles.gd", "auto134/Labo.gd"
    menu, vue = "atelier128/Extension.gd", "atelier128/Vue.gd"
    service, cartes = "examen127/Examen.gd", "temple130k/Cartes.gd"
    serie, terrain = "auto134/ProgrammeTermux.gd", "libre130/Terrain.gd"
    original = {}
    for version in ("128","130","130a","130c","130k","131","132","133","137b","140b","140d"):
        fichier, = PACKS.glob(version+"-*.zip")
        if version=="140d":
            assert digest(fichier.read_bytes())==BASE_SHA
        with ZipFile(fichier) as z:
            m=json.loads(z.read("manifest.json"))
            if version=="140d":
                assert m["id"]==PARENT
            for e in m["entries"]:
                k=e["path"]
                if k not in [profils,labo,menu,vue,service,cartes,serie,terrain]:
                    continue
                if e["op"]=="anchor":
                    if k!=vue:continue
                    assert original[k].count(e["anchor"])==1
                    original[k]=original[k].replace(e["anchor"],e["replacement"])
                else:
                    data=z.read("payloads/"+k+".bin")
                    assert digest(data)==e.get("new",e.get("sha256"))
                    original[k]=data.decode()
    assert digest(original[vue].encode())=="9c17737fed794c7fd459f4177024962205b690ffa1585d2f168812e6add6ba57"
    src=original.copy()

    def patch(k, avant, apres, n=1):
        assert src[k].count(avant)==n, (k,avant)
        src[k]=src[k].replace(avant,apres)

    def bloc(k,debut,fin,texte):
        a=src[k].index(debut)
        b=src[k].index(fin,a)
        patch(k,src[k][a:b],texte)

    for nom,valeur in (("COMMANDE_32B",COMMANDE),("COMMANDE_3B",COMMANDE+" --local")):
        debut=f"const {nom}="
        ligne,=(l for l in src[profils].splitlines() if l.startswith(debut))
        patch(profils,ligne,debut+json.dumps(valeur,ensure_ascii=False))
    patch(profils,"140d","141",4)
    patch(labo,"installe le relais 140d","installe le relais 141")
    patch(menu,"CHRONOS   /   140d","CHRONOS   /   141",2)
    src[cartes]=Path(__file__).with_name("Cartes.gd").read_text()
    # Une série déjà signée se termine avant la première carte. Ecole.pret()
    # empêche tout nouveau départ de série tant que la galerie est ouverte.
    patch(serie,'\tif s.vue.visible:return "vue des cartes ouverte"\n','')
    patch(serie,'func depart(s,a):','func depart(s,a):\n\tif s.get("cartes141") and s.a==a and s.cartes141.ticket:s.annuler()')
    patch(service,'var requete_ecole=false','var requete_ecole=false\nvar cartes141=preload("res://temple130k/Cartes.gd").new()')
    patch(service,'func annuler():','func annuler():\n\tcartes141.annuler(self)')
    patch(service,'\t\tserie.cycle(self,ecole)\n\t\treturn','''		serie.cycle(self,ecole)
		if vue.visible:etat="Fin de série des compagnons • "+serie.etat
		return
	if vue.visible and g.get("studio131"):
		if requete_ecole:annuler()
		cartes141.cycle(self)
		return
	if cartes141.ticket:annuler()''')
    bloc(service,'func demander130():','func pause():','''func demander130():
	if not autorise() or not diag.verifier68() or g.pause or cartes141.ticket:return
	if vue.retour.text.is_empty():vue.suivi=true
	cartes141.prochain=0
	cycle()

''')
    bloc(vue,'func locale130k():','func initialiser(s):','''var copie141=0
func copier141():
	if not service.autorise() or not service.diag.verifier68():return
	DisplayServer.clipboard_set(preload("res://auto134/Modeles.gd").COMMANDE_32B)
	copie141=Time.get_ticks_msec()+9000
	actualiser_etat()

func derniere():
	super.derniere()
	if visible and not partie and not relief and version and version.has("volumes141"):basculer_vue()

''')
    patch(vue,'"Carte locale",locale130k','"Copier 32B",copier141')
    patch(vue,'func fermer():','func fermer():\n\tif service.cartes141.ticket:service.annuler()')
    patch(vue,'lancer131.text="Créer de zéro" if g.studio131.actif else "Demander une carte"', '''lancer131.text="Création 3D…" if service.cartes141.ticket else "Créer de zéro"
	lancer131.disabled=lancer131.disabled or service.cartes141.ticket!="" or service.serie.ticket!=""
	if Time.get_ticks_msec()<copie141:etat.text="Commande 141 copiée • Ctrl+C dans Termux puis colle une fois • Association conservée"''')
    patch(vue,'if onglet==1 and not partie and g.cartes.has(p.id)', '''if not partie and p.has("volumes141"):
		alerte.text=p.note+" • %d volumes • Test libre 3D"%p.volumes141.size()
	if onglet==1 and not partie and g.cartes.has(p.id)''')
    patch(terrain,'\tvolume("sol",centre-','\tif p.has("volumes141"):ambiance141(p,env,lampe)\n\telse:volume("sol",centre-')
    src[terrain]+="\n"+Path(__file__).with_name("Terrain.gdpart").read_text()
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
        uid = "141-cartes-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="141 • Alina invente des cartes 3D avec Qwen",
                         summary="Rouvre Godot. test map à Lina → Copier 32B. Dans Termux, arrête l’ancien relais avec Ctrl+C "
                                 "puis colle la commande. Reste sur la galerie pour créer en 3D. Secours 3B.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
