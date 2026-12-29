extends RefCounted
# Une sortie logistique par action et zone. Reconstruction depuis le journal
# validé, sans rejouer les faits dans le compteur des épreuves en direct.
const ACTIONS := ["garde","assaut"]
const ZONES := ["hall","marches","parvis"]
const DELAI_MS := 600
const LIMITE := 0.06
var poids := {}
var effectifs := {}
var consultations := 0
var erreur_totale := 0.
var exemples := 0
var combats := 0

static func entrees(s:Dictionary) -> Array:
	return [1.,clampf((s.pv-50.)/50.,-1.,1.),clampf((s.energie-50.)/50.,-1.,1.),
		tanh((s.ennemis-s.amis*.32)/7.),clampf(s.groupe/5.,0.,1.)]

static func predire(w:Array,x:Array) -> float:
	var z:=0.
	for i in w.size():z+=w[i]*x[i]
	return 1./(1.+exp(-z))

func retenir(s:Dictionary,perte:bool,reseau) -> void:
	# Évaluer le réseau de base sans ajouter de résultats aux essais en direct.
	if reseau:
		var estimation:float=reseau.risque_direct(s,s.action)
		erreur_totale+=absf(estimation-float(perte))
		consultations+=1
	var cle:String=s.zone+"/"+s.action
	var x:=entrees(s)
	var w:Array=poids.get(cle,[0.,0.,0.,0.,0.])
	var erreur:=float(perte)-predire(w,x)
	for i in w.size():w[i]=clampf(.995*w[i]+.10*erreur*x[i],-1.,1.)
	poids[cle]=w
	effectifs[cle]=int(effectifs.get(cle,0))+1
	exemples+=1

func relire(bilans:Array,reseau=null) -> void:
	consultations=0
	erreur_totale=0.
	poids.clear()
	effectifs.clear()
	exemples=0
	combats=0
	var vus:={}
	for b in bilans:
		if vus.has(int(b.id)):continue
		vus[int(b.id)]=true
		var avant:=exemples
		var choix:Dictionary={}
		for f in b.faits:
			if f.type=="decision":
				choix=f if f.action in ACTIONS and f.zone in ZONES else {}
				continue
			if choix.is_empty():continue
			if f.zone!=choix.zone or f.action!=choix.action or f.ms<choix.ms or f.ms-choix.ms>DELAI_MS:
				choix={}
				continue
			if f.type=="impact":
				if f.details.get("apres")==f.pv and f.details.get("avant",0)>f.pv:
					retenir(choix,true,reseau)
			elif f.type in ["parade","frappe_ok","pistolet_ok"]:
				retenir(choix,false,reseau)
			else:continue
			choix={}
		if exemples>avant:combats+=1

# Le journal n'indique pas l'identité de la cible. Son estimation ne
# déplace le risque que de six points au maximum dans le même contexte.
func ajuster(s:Dictionary,action:String,risque:float) -> float:
	var cle:String=str(s.get("zone",""))+"/"+action
	var n:int=effectifs.get(cle,0)
	if n<3 or not s.has_all(["pv","energie","amis","ennemis","groupe"]):return risque
	var local:=predire(poids[cle],entrees(s))
	var signal_local:=(local-.5)*.24*n/(n+5.)
	return clampf(risque+clampf(signal_local,-LIMITE,LIMITE),0.,1.)

func bilan() -> String:
	return ("%d consultations sur historique\n"%consultations)+"Expérience de combat • %d observations tirées de %d combats récents"%[exemples,combats]

func exporter() -> Dictionary:
	return {"consultations":consultations,"erreur_absolue_moyenne":erreur_totale/consultations if consultations else null,"combats":combats,"observations":exemples,"effectifs":effectifs,"poids":poids,"limite":LIMITE}
