extends RefCounted
# Modèle 13 → 8 → 1 fourni par le joueur. Pas de service réseau.
const Poids = preload("res://ovni/PoidsAlina.gd")
const ACTIONS := ["garde", "assaut", "trajet", "repli", "veille"]
const ZONES := ["parvis", "marches", "hall"]
const Pilotage = preload("res://ovni/Pilotage121.gd")
var pilote=Pilotage.new()
var experience=preload("res://ovni/Experience121c.gd").new()
const Ecole = preload("res://ovni/EcoleRex121b.gd")
var ecole=Ecole.new()
const SAUVEGARDE := "user://neurones_alina.json"
const PAS := 0.02
const COMPARABLES := ["garde","assaut"]
const MARGE := .10
var revision:=RandomNumberGenerator.new()
const EPREUVES := 200
const LIMITE := 2000
var cerveau: Dictionary
# Compteurs de la scène en cours. Ne jamais inclure les relectures de l’historique.
var depart121e:={}
var lectures121e:=0
var dernier_appris121e:=""
var instant121e:=-5000
var trace121e:=[]
var poids_depart121e:=""

func empreinte121e()->String:
	return JSON.stringify([cerveau.W1,cerveau.b1,cerveau.W2,cerveau.b2],"",false,true).sha256_text()


func commencer121e(numero:int):
	vider()
	depart121e={"combat":numero,"consultations":consultations,"observations":observations,"changements":changements}
	lectures121e=0
	pilote.comparaisons121e=0
	pilote.influences121e=0
	pilote.dernier_ecart121e={}
	trace121e.clear()
	poids_depart121e=empreinte121e()
	dernier_appris121e=""
	instant121e=-5000

func direct121e()->Dictionary:
	if depart121e.is_empty():return {}
	return {"combat":depart121e.combat,"evaluations":lectures121e,
		"consultations":consultations-depart121e.consultations,"changements":changements-depart121e.changements,
		"apprentissages":observations-depart121e.observations,
		"comparaisons":pilote.comparaisons121e,"influences":pilote.influences121e}

func percevoir121e(s:Dictionary,distance:float,danger:bool,degats:float):
	pilote.percevoir(self,s,distance,danger,degats)
	# Une évaluation compare les cinq risques, même si une seule action est permise.
	lectures121e+=1

var consultations := 0
var changements := 0
var observations := 0
var dernier := ""
var origine := "Poids fournis"
var alerte := ""
var modifie := false
var lecture_seule := false
var generation := 0
var effectifs := [0,0,0,0,0]
var echecs := [0,0,0,0,0]
var gain := 0.0
var en_attente := []
var dernier_fichier := ""

func _nombre(v, minimum:float, maximum:float) -> bool:
	return (v is float or v is int) and is_finite(v) and v>=minimum and v<=maximum

func _vecteur(v, taille:int, borne:float) -> bool:
	if not v is Array or v.size()!=taille:return false
	for x in v:
		if not _nombre(x,-borne,borne):return false
	return true

func valide(lu) -> bool:
	if not lu is Dictionary or not lu.has_all(Poids.DONNEES.keys()):return false
	if not Pilotage.valide(lu.get("pilotage121",{})):return false
	if not Ecole.valide(lu.get("escouade_rex121b",{})):return false
	if not lu.W1 is Array or lu.W1.size()!=8 or not _vecteur(lu.W2,8,100.) or not _vecteur(lu.b1,8,100.) or not _nombre(lu.b2,-100.,100.):return false
	for ligne in lu.W1:
		if not _vecteur(ligne,13,100.):return false
	if not lu.memoire is Array or lu.memoire.size()>LIMITE or not lu.ecarts is Array or lu.ecarts.size()>EPREUVES:return false
	if not _vecteur(lu.ecarts,lu.ecarts.size(),14.):return false
	for s in lu.memoire:
		if not s is Array or s.size()!=2 or not _vecteur(s[0],13,1.5) or not _nombre(s[1],0,1) or s[1] not in [0,1,0.,1.]:return false
		var nb:=0
		for i in 5:
			if s[0][i] not in [0,1,0.,1.]:return false
			nb+=int(s[0][i])
		if nb!=1:return false
	if not _nombre(lu.get("version120",0),0,1) or lu.get("version120",0) not in [0,1,0.,1.]:return false
	for k in ["consultations","changements","observations","generation","rex_progres","rex_revers"]:
		var n=lu.get(k,0)
		if not _nombre(n,0,1e12) or int(n)!=n:return false
	return true

func _lire(nom:String) -> Dictionary:
	var f:=FileAccess.open(nom,FileAccess.READ)
	if not f or f.get_length()>1048576:return {}
	var parseur:=JSON.new()
	if parseur.parse(f.get_as_text())!=OK or not valide(parseur.data):return {}
	return parseur.data

func _init() -> void:
	cerveau=Poids.DONNEES.duplicate(true)
	if FileAccess.file_exists(SAUVEGARDE):
		var lu:=_lire(SAUVEGARDE)
		if lu.is_empty():
			lecture_seule=true
			alerte="Fichier incompatible conservé. Apprentissage en mémoire uniquement."
		else:
			dernier_fichier=FileAccess.get_sha256(SAUVEGARDE)
			origine="Sauvegarde locale"
			cerveau=lu
			consultations=int(lu.get("consultations",0))
			changements=int(lu.get("changements",0))
			observations=int(lu.get("observations",0))
			generation=int(lu.get("generation",0))
			if not lu.has("version120"):
				# Les anciennes étiquettes mêlaient changements d’état et échecs.
				# Conserver les poids, ne pas rejouer ces données pour les tests.
				cerveau.ecarts=[]
				cerveau.memoire=[]
				origine="Poids locaux hérités"
	pilote.poids=cerveau.get("pilotage121",{})
	cerveau.pilotage121=pilote.poids
	ecole.memoire=cerveau.get("escouade_rex121b",{})
	cerveau.escouade_rex121b=ecole.memoire
	for s in cerveau.memoire:_compter(s,1)
	for e in cerveau.ecarts:gain+=e

func _compter(s:Array,signe:int):
	for i in ACTIONS.size():
		if s[0][i]>0.5:
			effectifs[i]+=signe
			echecs[i]+=signe*int(s[1])

func sauver() -> bool:
	vider()
	if lecture_seule:return false
	if not modifie:return true
	var tmp:=SAUVEGARDE+".tmp"
	alerte="Enregistrement des neurones en attente."
	if FileAccess.file_exists(SAUVEGARDE):
		if dernier_fichier=="" or FileAccess.get_sha256(SAUVEGARDE)!=dernier_fichier:
			alerte="Poids modifiés ailleurs. Fichier conservé."
			return false
		if not cerveau.has("version120"):
			var ancien:=SAUVEGARDE+".avant120"
			if not FileAccess.file_exists(ancien):
				if DirAccess.copy_absolute(ProjectSettings.globalize_path(SAUVEGARDE),ProjectSettings.globalize_path(ancien))!=OK:return false
			if FileAccess.get_sha256(ancien)!=dernier_fichier:return false
	elif dernier_fichier!="":return false
	cerveau.merge({"version120":1,"consultations":consultations,"changements":changements,"observations":observations,"generation":generation+1},true)
	if not valide(cerveau):return false
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	var texte:=JSON.stringify(cerveau,"",false,true)
	f.store_string(texte)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	if not ok or FileAccess.get_sha256(tmp)!=texte.sha256_text():return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(SAUVEGARDE))!=OK:return false
	dernier_fichier=texte.sha256_text()
	generation+=1
	modifie=false
	alerte=""
	return true

func bilan() -> String:
	var mode:="Pilotage 121e • réseau 13 → 8 → 1 et expérience locale"
	var s:="Réseau neuronal actif   •   "+mode+"\n"+origine+"   •   %d consultations en direct   •   %d actions modifiées\n"%[consultations,changements]
	s+="%d résultats appris en direct   •   %d / %d épreuves récentes   •   gain moyen %.4f"%[observations,cerveau.ecarts.size(),EPREUVES,gain/maxi(1,cerveau.ecarts.size())]
	var direct:=direct121e()
	if direct:
		s+="\nDernier passage en combat · %d évaluations des risques · %d décisions · %d changements · %d apprentissages"%[direct.evaluations,direct.consultations,direct.changements,direct.apprentissages]
	if direct:
		s+="\nRisques du réseau et de l’historique · %d choix différents sur %d comparaisons"%[direct.influences,direct.comparaisons]
		if not pilote.dernier_ecart121e.is_empty():
			var e:Dictionary=pilote.dernier_ecart121e
			s+="\n%s · sans risques %s · avec risques %s"%[e.domaine,e.sans_risques,e.avec_risques]
	if consultations==0:s+="\nAucune décision du pilote enregistrée en direct. Lance une bataille avec Menu IA activé."
	if dernier!="":s+="\n"+dernier
	s+="\n"+experience.bilan()+"\n"+bilan_rex121()+"\n"+pilote.bilan()
	if alerte!="":s+="\n"+alerte
	return s

# situation : {zone, energie, pv, amis, ennemis, groupe}
func _entree(situation: Dictionary, action: String) -> Array:
	var x: Array = []
	for a in ACTIONS:
		x.append(1.0 if action == a else 0.0)
	for z in ZONES:
		x.append(1.0 if situation.get("zone", "") == z else 0.0)
	x.append(float(situation.get("energie", 100)) / 100.0)
	x.append(float(situation.get("pv", 100)) / 100.0)
	x.append(minf(float(situation.get("amis", 0)) / 50.0, 1.5))
	x.append(minf(float(situation.get("ennemis", 0)) / 50.0, 1.5))
	x.append(1.0 if float(situation.get("groupe", 0)) > 0.0 else 0.0)
	return x

func _caches(x: Array) -> Array:
	var h: Array = []
	for j in cerveau.W1.size():
		var z: float = cerveau.b1[j]
		for i in x.size():
			z += cerveau.W1[j][i] * x[i]
		h.append(tanh(z))
	return h

func _sortie(h: Array) -> float:
	var z: float = cerveau.b2
	for j in h.size():
		z += cerveau.W2[j] * h[j]
	return 1.0 / (1.0 + exp(-z))

func exporter121c() -> Dictionary:
	vider()
	var etat:=cerveau.duplicate(true)
	etat.merge({"version120":1,"consultations":consultations,"changements":changements,
		"observations":observations,"generation":generation},true)
	var preuve:=direct121e()
	if preuve:
		preuve["poids_debut"]=poids_depart121e
		preuve["poids_actuels"]=empreinte121e()
		preuve["dernier_ecart"]=pilote.dernier_ecart121e.duplicate(true)
		preuve["derniers_apprentissages"]=trace121e.duplicate(true)
	return {"direct121e":preuve,"reseau":etat,"experience":experience.exporter(),"origine":origine,"lecture_seule":lecture_seule}

func risque(situation: Dictionary, action: String) -> float:
	return experience.ajuster(situation,action,risque_direct(situation,action))

func risque_direct(situation: Dictionary, action: String) -> float:
	return _sortie(_caches(_entree(situation, action)))

# L'avis initial garde ses seuils. Les nouvelles sorties adaptent ensuite
# l'action et son exécution sans attendre 200 résultats.
func fiable()->bool:
	return cerveau.ecarts.size()==EPREUVES and gain/EPREUVES>.02 and mini(effectifs[0],effectifs[1])>=20

func conseiller(situation:Dictionary,prevue:String)->String:
	if prevue not in COMPARABLES or not fiable():return prevue
	var autre:="garde" if prevue=="assaut" else "assaut"
	return autre if risque_direct(situation,autre)+MARGE<risque_direct(situation,prevue) else prevue

func decider(domaine:String,options:Dictionary)->String:
	var choix:String=pilote.choisir(domaine,options)
	# Autonomie107 compte déjà les arbitrages Action à plusieurs options.
	# Inclure les autres appels réels sans compter deux fois cet arbitrage.
	if choix!="" and (domaine!="Action" or options.size()==1):consultations+=1
	modifie=true
	return choix

func resultat121(essai:Array,succes:bool):
	pilote.apprendre(essai,succes)
	modifie=true

func programmer(situation:Dictionary,action:String,echec:bool):
	if action not in ACTIONS or en_attente.size()>=16:return
	en_attente.append([situation,action,echec])
	if en_attente.size()==1:vider.call_deferred()

func vider():
	while not en_attente.is_empty():
		var s:Array=en_attente.pop_front()
		apprendre(s[0],s[1],s[2])

func apprendre(situation: Dictionary, action: String, echec: bool) -> void:
	if action not in ACTIONS:return
	var x:=_entree(situation,action)
	var t:=float(echec)
	var avant121e:=_sortie(_caches(x))
	var i:=ACTIONS.find(action)
	if action in COMPARABLES:
		var base:float=(echecs[i]+1.)/(effectifs[i]+2.)
		var ecart:=_perte(base,t)-_perte(avant121e,t)
		cerveau.ecarts.append(ecart)
		gain+=ecart
		if cerveau.ecarts.size()>EPREUVES:gain-=float(cerveau.ecarts.pop_front())
	var s:=[x,t]
	cerveau.memoire.append(s)
	_compter(s,1)
	if cerveau.memoire.size()>LIMITE:_compter(cerveau.memoire.pop_front(),-1)
	_corriger(x,t)
	# Rejouer au plus sept souvenirs locaux, sans modifier le hasard du jeu.
	for j in mini(7,cerveau.memoire.size()-1):
		var souvenir:Array=cerveau.memoire[revision.randi_range(0,cerveau.memoire.size()-2)]
		_corriger(souvenir[0],souvenir[1])
	if not depart121e.is_empty():
		trace121e.append({"action":action,"echec":echec,"risque_avant":avant121e,"risque_apres":_sortie(_caches(x))})
		if trace121e.size()>12:trace121e.pop_front()
	observations+=1
	dernier_appris121e=action+(" · échec" if echec else " · succès")
	instant121e=Time.get_ticks_msec()
	modifie=true

func _perte(p: float, t: float) -> float:
	var q := clampf(p, 0.000001, 0.999999)
	return -(t * log(q) + (1.0 - t) * log(1.0 - q))

func _corriger(x: Array, t: float) -> void:
	var h := _caches(x)
	var d: float = _sortie(h) - t
	for j in h.size():
		var dh: float = d * cerveau.W2[j] * (1.0 - h[j] * h[j])
		cerveau.W2[j] -= PAS * d * h[j]
		cerveau.b1[j] -= PAS * dh
		for i in x.size():
			cerveau.W1[j][i] -= PAS * dh * x[i]
	cerveau.b2 -= PAS * d


# Les observations de Rex adaptent les gestes associés. Elles n'entrent
# jamais dans le bilan des tirs, des combats ou des victoires d'Alina.
const MANOEUVRES={
	"advance":["direct"],"cover":["prudent","couverture"],"back":["reculer","couverture"],
	"flank":["deborder","flancs"],"spread":["espacer"],"escort":["protection"]
}
const LIBELLES={"advance":"avance","cover":"mise à couvert","back":"repli","flank":"flancs","spread":"dispersion","escort":"escorte"}
var dernier_rex:=""

func lecon_rex121(ordre:String,traces:Array,succes:bool):
	for essai in traces:pilote.apprendre(essai,succes,.35)
	var cle:="rex_progres" if succes else "rex_revers"
	cerveau[cle]=mini(1000000000,int(cerveau.get(cle,0))+1)
	dernier_rex=LIBELLES[ordre]+(" • progression sans perte de PV" if succes else " • recul avec perte de PV")
	modifie=true

func bilan_rex121()->String:
	var texte:="Rex • Progressions %d • Revers %d"%[cerveau.get("rex_progres",0),cerveau.get("rex_revers",0)]
	return texte+(" • "+dernier_rex if dernier_rex!="" else "")+"\n"+ecole.bilan(LIBELLES)
