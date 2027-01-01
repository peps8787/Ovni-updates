"""Rejouer les paquets publics. Les deux 137a ont la même école."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
S = "examen127/Examen.gd"
E = "auto134/Ecole.gd"
C = "ahsoka133/Corps.gd"
L = "auto134/Labo.gd"
A = "ahsoka133/Alliee.gd"
X = "atelier128/Extension.gd"
R = "atelier128/Rayon.gd"


def digest(data):
    return sha256(data).hexdigest()


def distribution():
    base = {}
    for path in sorted(PACKS.glob("1*.zip")):
        if not ("127-" <= path.name <= "137-Tactiques-Alina.zip" or path.name == "137a-Liaison-Alina.zip"):
            continue
        with ZipFile(path) as archive:
            manifest = json.loads(archive.read("manifest.json"))
            for entry in manifest["entries"]:
                p = entry["path"]
                if p not in {S,E,C,L,A,X,R}:
                    continue
                if entry["op"] == "anchor":
                    assert base[p].count(entry["anchor"]) == 1
                    base[p] = base[p].replace(entry["anchor"],entry["replacement"])
                else:
                    base[p] = archive.read("payloads/" + p + ".bin").decode()
    assert manifest["id"] == "137a-liaison-c7d5aaf349d3"
    return base, manifest["id"]


def construire():
    base, parent = distribution()
    src = base.copy()

    def patch(p, old, new, n=1):
        assert src[p].count(old)==n, old
        src[p] = src[p].replace(old,new)

    def ajouter(p,avant,fichier):
        patch(p,avant,(HERE / (fichier+".gdpart")).read_text()+"\n"+avant)

    launch = HERE.parents[1] / "docs/alina137b.sh"
    assert digest(launch.read_bytes()) in (HERE/"Modeles.gd").read_text()
    patch(R,'	# Le studio demande le profil 1,5B.','''	ui.bouton(barre,"Copier 3B",copier137b,true)''')
    patch(R,"func copier130i():",'''func copier137b():
	if not visible or not service.autorise() or not service.diag.verifier68():return
	DisplayServer.clipboard_set(preload("res://auto134/Modeles.gd").COMMANDE_3B)
	info.text=preload("res://auto134/Modeles.gd").AIDE

func copier130i():''')
    patch(S,'lancer(3 if g.get("studio131") and g.studio131.actif else 2)','lancer(3 if requete_ecole or (g.get("studio131") and g.studio131.actif) else 2)')
    patch(S,'''		if not g.studio131.profil(d):
			echec("Qwen 1,5B requis • Bibliothèque 3D → Copier 1,5B")''','''		var profil=preload("res://auto134/Modeles.gd").profil(d)
		if requete_ecole:serie.modele=profil
		if (requete_ecole and not profil) or (not requete_ecole and not g.studio131.profil(d)):
			echec("Modèle incompatible • École • Qwen 1,5B ou 3B requis" if requete_ecole else "Studio • Qwen 1,5B requis")''')
    patch(X,"CHRONOS   /   137a","CHRONOS   /   137b",2)
    patch(S,"var requete_ecole=false",'''var serie=preload("res://auto134/ProgrammeTermux.gd").new()
var requete_ecole=false

func relais_serie():
	return a.termux121h and a.source121i=="121h" and not a.duo117.ancien_relais''')
    patch(S,"		a=atelier\n",'''		a=atelier
		if is_instance_valid(a):
			a.tree_exiting.connect(serie.depart.bind(self,a),CONNECT_ONE_SHOT)
''')
    patch(S,"	var raison=attente(requete_ecole",'''	if serie.ticket=="" and is_instance_valid(ecole) and ecole.reprise_serie:
		serie.reprendre(self,ecole)
	if serie.ticket!="":
		serie.cycle(self,ecole)
		return
	var raison=attente(requete_ecole''')
    patch(S,"	lancer(0)\n\nfunc annuler():",'''	# L'association a déjà authentifié le relais. La création elle-même est signée.
	lancer(1 if relais_serie() else 0)

func annuler():
	contexte={}''')
    patch(S,"func lancer(phase):",'''func lancer(phase):
	if phase==2 and requete_ecole and relais_serie():
		var e=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
		if not is_instance_valid(e) or not e.pret():
			annuler()
			return
		serie.commencer(self,e)
		return''')
    patch(S,"			etat=formation.etat\n","")
    patch(S,"			contexte=JSON.parse_string(charge.messages[1].content)",'''			contexte=JSON.parse_string(charge.messages[1].content)
			etat=contexte.compagnon134+" • demande directe • réponse en attente"''')
    patch(S,'		etat="Essai des compagnons terminé" if contexte.fin_generation=="stop" else "Essai interrompu"', '''		if contexte.fin_generation!="stop":
			echec("Réponse du modèle tronquée ou interrompue")
			return
		etat="Essai des compagnons terminé"''')
    ajouter(E,"func _ready():","Ecole")
    patch(E,"	process_physics_priority=92","	process_priority=-1\n	process_physics_priority=92")
    start=src[E].index("	if not is_instance_valid(s) or not s.autorise():",src[E].index("func _process(dt):"))
    patch(E,src[E][start:src[E].index("	maintenant+=dt",start)],'''	# Une reconnexion réinitialise le délai de l'ancien Duo à zéro.
	# Avant son _process, laisser finir ses séries mais ne pas en créer une
	# nouvelle devant Ahsoka, même si Examen n'a pas encore retrouvé l'atelier.
	var menu_actif=get_node_or_null("/root/DiagnosticTemple47")
	if is_instance_valid(menu_actif) and is_instance_valid(menu_actif.atelier109):
		var ancien=menu_actif.atelier109.duo117
		if is_instance_valid(ancien) and ancien.initialise and ancien.carnet.etat.ticket=="" and not is_instance_valid(ancien.requete):
			ancien.delai=maxf(3.,ancien.delai)
	if not is_instance_valid(s) or not s.autorise():
		suspendre_essais(blocage())
		return
''')
    patch(E,"	actif=x.actif",'''	if not charger_gestes(x.get("gestes",[])):return
	reprise_serie=x.serie if x.get("serie") is Dictionary else {}
	actif=x.actif''')
    patch(E,'"faits":faits','"faits":faits,"gestes":gestes,"serie":reprise_serie')
    patch(E,"	var cible=eleve136(suivant)","	var cible=cible_serie() if s.relais_serie() else eleve136(suivant)")
    patch(E,"	if is_instance_valid(s.req) and s.requete_ecole:return s.etat",'''	if s.serie.ticket!="":
		var attente_serie=s.serie.motif(s,self)
		return s.serie.nom+" • "+s.serie.modele+" • "+(attente_serie if attente_serie else s.serie.etat)
	if is_instance_valid(s.req) and s.requete_ecole:return s.etat''')
    patch(E,'	var attente="Qwen • "+cible','	var attente=(s.serie.modele if s.serie.modele else "Qwen")+" • "+cible')
    patch(E,'	return "Qwen disponible • prochain essai pour "+cible','	return (s.serie.modele if s.serie.modele else "Qwen")+" disponible • prochain essai pour "+cible')
    patch(E,"	actif=not actif",'''	actif=not actif
	if not actif:
		priorite_geste=false
		s.serie.arreter(s,s.a)
		if s.requete_ecole:s.annuler()''')
    start=src[E].index("	var nom=eleve136(suivant)",src[E].index("func demande():"))
    patch(E,src[E][start:src[E].index("	return P.demande",start)],"	var nom=reserver()\n")
    patch(E,'''	var j=JSON.new()
	var candidat=j.data if j.parse(texte)==OK else null
	evaluer(nom,candidat,"Qwen")
	sauver()''','''	proposition(nom,texte,false)''')
    patch(C,'	var v=moteur.calcul(signaux)','''	var v=moteur.calcul(signaux)
	if f>=0. and f<=1. and etat.get("poses",{}):
		preload("res://auto134/Geste.gd").appliquer(v,etat.poses,f,main)''')
    patch(A,'var consigne=""','var consigne=""\nvar geste_appris={}')
    patch(A,"			geste=0.",'''			geste=0.
			geste_appris=ecole.debut_geste() if programme and is_instance_valid(ecole) else {}''')
    patch(A,'		geste+=minf(dt,.04)/(programme.get("coupe",46)*.01)','''		if not programme:geste_appris={}
		geste+=minf(dt,.04)/(programme.get("coupe",46)*.01)''')
    patch(A,'"hauteur":hauteur,"code":programme','"hauteur":hauteur,"code":programme,"poses":geste_appris.get("poses",{})')
    patch(A,'		impacts+=1','''		impacts+=1
		if geste_appris and is_instance_valid(ecole):
			geste_appris.impacts+=1
			ecole.pending=true''')
    ajouter(L,"func ouvrir(labo):","Labo")
    patch(L,'	etat=a.label(self,18,','''	bouton_gestes=a.bouton(ligne,"Gestes",ouvrir_gestes,"09685e")
	etat=a.label(self,18,''')
    patch(L,"	lecteur=ScrollContainer.new()",'''	droite.add_child(outils_gestes)
	a.bouton(outils_gestes,"‹ Geste",feuilleter.bind(-1))
	a.bouton(outils_gestes,"Geste ›",feuilleter.bind(1))
	a.bouton(outils_gestes,"Créer avec Qwen",creer,"09685e")
	a.bouton(outils_gestes,"Copier 3B",copier_3b,"26516a")
	lecteur=ScrollContainer.new()''')
    patch(L,"	selection=nom",'	selection=nom\n	bouton_gestes.visible=nom=="Ahsoka"')
    patch(L,"func journal(on):","func journal(on):\n	outils_gestes.hide()")
    patch(L,"	page=n\n","	page=n\n	outils_gestes.hide()\n")
    patch(L,'	if page!="":\n		texte_etude()','''	if page=="Gestes":
		texte_gestes()
		return
	if page!="":
		texte_etude()''')
    patch(L,'	texte.text+="\\n\\n%s\\n%s"%[type,P.source(source,selection)]',r'''	texte.text+="\n\n%s\n%s"%[type,P.source(source,selection)]
	if selection=="Ahsoka" and ecole.gestes:
		texte.text="Gestes appris avec Qwen • %d • ouvre Gestes pour les revoir\n"%ecole.gestes.size()+texte.text
	if ecole.dernier.has(selection):texte.text=ecole.dernier[selection]+"\n\n"+texte.text''')
    patch(L,'		if page=="École":\n			demonstration(dt)','''		if page=="Gestes" or (page=="" and not historique and ecole.gestes):
			if ecole.gestes:montrer_geste(dt,page=="Gestes")
			return
		if page=="École":
			demonstration(dt)''')
    patch(L,'		if source:texte.text+=P.source(source,"Ahsoka")',r'''		for g in ecole.gestes:texte.text+=ecole.Geste.source(g)+"\n\n"
		if source:texte.text+=P.source(source,"Ahsoka")''')
    for f in ["Geste.gd","BancGestes.gd","ProgrammeTermux.gd","Modeles.gd"]:
        src["auto134/"+f]=(HERE/f).read_text()
    entries=[]
    dest=PACKS/"137b-Programme-Termux.zip"
    with ZipFile(dest,"w") as archive:
        def write(path,data):
            archive.writestr(ZipInfo(path),data,compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data=texte.encode()
            if k in base:
                old=digest(base[k].encode())
                entry=dict(path=k,op="legacy",old=old,normalized=old,new=digest(data))
            else:
                entry=dict(path=k,op="write",sha256=digest(data))
            entries.append(entry)
            write("payloads/"+k+".bin",data)
        uid="137b-programme-"+digest(json.dumps(entries).encode())[:12]
        manifest=dict(id=uid,requires=[parent],entries=entries,title="137b • Alina crée les gestes d’Ahsoka",
                      summary="Ferme puis rouvre le projet. Mes compagnons → Ahsoka → Gestes. Garde le 1,5B ou touche Copier 3B pour Termux.")
        write("manifest.json",json.dumps(manifest,ensure_ascii=False).encode())
    print(uid,digest(dest.read_bytes()))


if __name__=="__main__":
    construire()
