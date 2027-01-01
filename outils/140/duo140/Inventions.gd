extends RefCounted

# Une partition décrit des poses absolues. Aucun nom de fonction, script ou chemin
# n'est fourni par le modèle. Le lecteur convertit les canaux en articulations.
const FICHIER="user://inventions_duo140.json"
const NOMS=["B2","212"]
const SUJETS=["B2","212","B2","212"]
const USAGES=["abri","abri","libre","libre"]
const CANAUX="Temps, flexion, buste, rotation, regard, puis bras G et D (élévation, ouverture, coude, poignet)"
var rng=RandomNumberGenerator.new()
var liste=[]
var prochain=0.
var numero=0
var tour=0
var sale=false
var verrou=false
var statut="Prêt à inventer"
var abris={}

func _init():
	rng.randomize()

static func entier(v,bas,haut):
	return (v is int or v is float) and is_finite(v) and v==floor(v) and v>=bas and v<=haut

static func valide(nom,fiche):
	if nom not in NOMS or not fiche is Dictionary:return false
	if fiche.get("usage") not in ["libre","abri"]:return false
	if not entier(fiche.get("cote"),-1,1) or fiche.cote==0 or not entier(fiche.get("rayon"),1,3):return false
	var poses=fiche.get("poses")
	if not poses is Array or poses.size()<3 or poses.size()>7:return false
	var amplitude=0
	for p in poses:
		if not p is Array or p.size()!=13:return false
		for j in 13:
			var mini_canal=1 if j==0 else ((5 if fiche.usage=="abri" else 0) if j==1 else -8)
			if not entier(p[j],mini_canal,8):return false
			if j>1:amplitude=maxf(amplitude,absf(p[j]-poses[0][j]))
	return amplitude>=3

static func duree(f):
	var t=.28
	for p in f.poses:t+=.20+.05*p[0]
	return t

# Entrée et sortie progressives. Pas d'interpolation à travers la fin du clip.
static func lire(f,t):
	if not f or t<0.:return []
	var precedent=f.poses[0]
	for i in f.poses.size():
		var p=f.poses[i]
		var d=.20+.05*p[0]
		if t<d:
			var u=smoothstep(0.,d,t)
			var r=[u if i==0 else 1.]
			for j in range(1,13):r.append(lerpf(precedent[j],p[j],u)*.125)
			return r
		t-=d
		precedent=p
	if t>=.28:return []
	var fin=[1.-smoothstep(0.,.28,t)]
	for j in range(1,13):fin.append(precedent[j]*.125)
	return fin

func catalogue(nom,usage=""):
	var resultat=[]
	for f in liste:
		if f.nom==nom and (usage=="" or f.usage==usage):resultat.append(f)
	return resultat

func courante(nom,usage):
	for f in liste:
		if f.nom==nom and f.usage==usage:return f
	return {}

# À nombre de lancements égal, faire découvrir le mouvement le plus récent.
func choisir(nom,usage):
	var choix={}
	for f in liste:
		if f.nom==nom and f.usage==usage and (not choix or f.lectures<choix.lectures):choix=f
	return choix

func bilan(nom):
	if not abris.has(nom):abris[nom]={"essais":0,"atteints":0,"gauche":[0,0],"droite":[0,0]}
	return abris[nom]

func inscrire(nom,fiche,origine):
	if verrou:return false
	if not valide(nom,fiche):
		statut=nom+" • partition refusée, format ou amplitude"
		return false
	var precedent=catalogue(nom,fiche.usage)
	for v in precedent:
		if v.poses==fiche.poses:
			statut="Mouvement déjà connu"
			return false
	numero+=1
	var f={"nom":nom,"usage":fiche.usage,"poses":fiche.poses.duplicate(true),"cote":fiche.cote,"rayon":fiche.rayon,
		"id":numero,"origine":origine,"lectures":0,"date":Time.get_datetime_string_from_system()}
	liste.push_front(f)
	if precedent.size()>=4:liste.erase(precedent.back())
	statut="%s • %s n°%d • %d poses"%[nom,f.usage,numero,f.poses.size()]
	sale=true
	return true

func jouer(f):
	if f:
		f.lectures+=1
		sale=true

# Recherche locale sans clip de départ. Le côté préféré dépend des trajets
# ayant effectivement placé le compagnon hors de la ligne de tir.
func composer(nom,usage):
	var b=bilan(nom)
	var gauche=(b.gauche[1]+1.)/(b.gauche[0]+2.)
	var droite=(b.droite[1]+1.)/(b.droite[0]+2.)
	var sens=1 if rng.randf()<droite/(gauche+droite) else -1
	var precedent=courante(nom,usage)
	var meilleur={}
	var record=-INF
	for essai in 5:
		var poses=[]
		var note=0.
		var actif=rng.randi_range(5,12)
		var total=rng.randi_range(3,7)
		for i in total:
			var p=[rng.randi_range(3,8),rng.randi_range(5,8) if usage=="abri" else rng.randi_range(0,4)]
			for j in range(2,13):
				var limite=8 if j==actif else (4 if j<5 or usage=="abri" else 6)
				var val=rng.randi_range(-limite,limite)
				if i>0:
					var ecart=val-poses[-1][j]
					val=poses[-1][j]+clampi(ecart,-p[0]-2,p[0]+2)
					note-=absf(val-poses[-1][j])*.02
				if precedent:note+=absf(val-precedent.poses[i%precedent.poses.size()][j])*.016
				p.append(val)
			poses.append(p)
		for p in poses:note+=absf(p[actif]-poses[0][actif])/total
		var f={"usage":usage,"poses":poses,"cote":sens,"rayon":rng.randi_range(1,3)}
		if note>record and valide(nom,f):
			meilleur=f
			record=note
	return meilleur

func avancer(e):
	if verrou or e.maintenant<prochain:return
	var i=tour%SUJETS.size()
	tour+=1
	var nom=SUJETS[i]
	var usage=USAGES[i]
	inscrire(nom,composer(nom,usage),"Alina locale")
	prochain=e.maintenant+(1. if tour<4 else 45.)
	sauver()

func sauver():
	if verrou or not sale:return
	var f=FileAccess.open(FICHIER+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify({"liste":liste,"abris":abris,"numero":numero,"tour":tour}))
	f.flush()
	if f.get_error()!=OK:return
	f.close()
	var dest=ProjectSettings.globalize_path(FICHIER)
	if DirAccess.rename_absolute(dest+".tmp",dest)==OK:sale=false

func charger():
	if not FileAccess.file_exists(FICHIER):return
	verrou=true
	statut="Carnet des mouvements illisible • original conservé"
	var f=FileAccess.open(FICHIER,FileAccess.READ)
	if not f or f.get_length()>200000:return
	var x=JSON.parse_string(f.get_as_text())
	if not x is Dictionary or not x.get("liste") is Array or x.liste.size()>16 or not x.get("abris") is Dictionary:return
	if not entier(x.get("numero"),0,1e9) or not entier(x.get("tour"),0,1e9):return
	var dernier=x.numero+1
	var comptes={}
	for v in x.liste:
		if not v is Dictionary or not valide(v.get("nom"),v) or not entier(v.get("id"),1,dernier-1):return
		if not entier(v.get("lectures"),0,1e9) or not v.get("date") is String or v.get("origine") not in ["Alina locale"]:return
		var famille=v.nom+v.usage
		comptes[famille]=comptes.get(famille,0)+1
		if comptes[famille]>4:return
		dernier=v.id
	for k in x.abris:
		var b=x.abris[k]
		if k not in NOMS or not b is Dictionary or not entier(b.get("essais"),0,1e9) or not entier(b.get("atteints"),0,b.essais):return
		for cote in ["gauche","droite"]:
			var v=b.get(cote)
			if not v is Array or v.size()!=2 or not entier(v[0],0,1e9) or not entier(v[1],0,v[0]):return
	liste=x.liste
	abris=x.abris
	numero=int(x.numero)
	tour=int(x.tour)
	verrou=false
	statut="%d mouvements en mémoire"%liste.size()
	prochain=15. if tour>=4 else 0.
