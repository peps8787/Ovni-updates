extends RefCounted

# Branche consultative. Aucun accès au contrôleur, à la sauvegarde ou aux commandes.
# Les quatre sorties lisent les sept entrées du pilote, dont deux risques.
const MOUVEMENTS := {"direct":"avancer directement","prudent":"avancer prudemment","tenir":"tenir la position","deborder":"déborder"}
const ACTIONS := {"garde":"en garde","assaut":"à l’assaut","trajet":"en déplacement"}
const ZONES := ["parvis","marches","hall"]
const LIMITE := 6
var poids:={}
var vus:={}
var idees:=[]
var ecartees:={}
var comparaisons:=0
var resultats:=0
var tour:=0

func commencer(numero:int):
	tour=numero
	idees.clear()
	ecartees.clear()
	vus.clear()
	poids.clear()
	comparaisons=0
	resultats=0

func score(m:String,x:Array)->float:
	var z:float=-.35*x[5]-.15*x[6]
	if poids.has(m):
		for i in 7:z+=poids[m][i]*x[i]
	return 1./(1.+exp(-z))

# Appel uniquement à l'ouverture d'une fenêtre de mesure du contrôleur.
# La variante remplace une seule composante d'un plan réalisable à cet instant.
func proposer(zone:String,action:String,marche:String,options:Array,pilote,obstacle:=false,tir_gene:=false):
	if tour<=0 or zone not in ZONES or not ACTIONS.has(action):return
	if not MOUVEMENTS.has(marche) or marche not in options or options.size()<2:return
	var contexte:=zone+"/"+action+"/"
	var signal_jeu:="tir gêné" if tir_gene else ("passage bloqué" if obstacle else "progression normale")
	var x:Array=pilote.trace(marche)[1]
	var reference:=score(marche,x)
	var variante:=""
	var meilleur:=-INF
	var estimation:=0.
	for m in options:
		if m==marche or not MOUVEMENTS.has(m):continue
		if ecartees.has(contexte+marche+"/"+m+"/"+signal_jeu):continue
		var y:Array=pilote.trace(m)[1]
		var valeur:=score(m,y)
		# La curiosité départage les options proches sans gonfler le score affiché.
		var rang:=valeur+.08/sqrt(1.+float(vus.get(contexte+m,0)))
		if rang>meilleur:
			variante=m
			estimation=valeur
			meilleur=rang
	if variante=="":return
	comparaisons+=1
	var id:=contexte+marche+"/"+variante+"/"+signal_jeu
	for fiche in idees:
		if fiche.id==id:
			fiche.occurrences+=1
			if fiche.avis=="à examiner":
				fiche.reference=reference
				fiche.estimation=estimation
			return
	if idees.size()>=LIMITE:
		var premier:=idees.find_custom(func(f):return f.avis!="retenue")
		if premier<0:return
		idees.remove_at(premier)
	var critere:="mesurer la distance gagnée en 2 s à dégâts comparables"
	if tir_gene:critere="compter les tirs dégagés en 2 s sans augmenter les dégâts reçus"
	elif obstacle:critere="comparer le temps pour franchir le passage sans nouveau blocage"
	elif action=="garde":critere="comparer les dégâts reçus en 2 s à position équivalente"
	var plan:="Si le choix reste autorisé, %s. "%MOUVEMENTS[variante]
	plan+="Si la situation se dégrade, réévaluer les options avant de revenir au choix initial."
	idees.append({"id":id,"signal_jeu":signal_jeu,"plan":plan,"critere":critere,"zone":zone,"action":action,"observe":marche,"variante":variante,
		"reference":reference,"estimation":estimation,"occurrences":1,"avis":"à examiner"})

# Aucun crédit synthétique. Le contrôleur a déjà écarté les commandes abandonnées.
func apprendre(zone:String,action:String,traces:Array,succes:bool):
	if tour<=0 or zone not in ZONES or not ACTIONS.has(action):return
	for essai in traces:
		var m:String=essai[0]
		if not MOUVEMENTS.has(m):continue
		var x:Array=essai[1]
		var cle:=zone+"/"+action+"/"+m
		vus[cle]=int(vus.get(cle,0))+1
		var delta:=(float(succes)-score(m,x))*.04
		if not poids.has(m):poids[m]=[0.,0.,0.,0.,0.,0.,0.]
		for i in 7:
			poids[m][i]=clampf(poids[m][i]*.998+delta*x[i],-.25,.25)
		resultats+=1
		return

func avis(numero:int,id:String,retenir:bool):
	if numero!=tour:return
	for f in idees:
		if f.id==id and f.avis=="à examiner":
			f.avis="retenue" if retenir else "écartée"
			if not retenir:ecartees[id]=true
			return

func exporter()->Dictionary:
	return {"combat":tour,"comparaisons":comparaisons,"resultats_observes":resultats,
		"observations":vus.duplicate(),"propositions":idees.duplicate(true),"consultatif":true}

func texte()->String:
	var s:="Innovation · %d comparaisons · %d résultats observés\n"%[comparaisons,resultats]
	s+="Idées du dernier combat. Retenir une idée la marque pour l’export local. Aucune commande exécutée. Les scores sont des estimations, pas des taux de victoire."
	if idees.is_empty():return s+"\n\nEn attente de deux déplacements possibles en combat avec Alina."
	var i:=0
	for f in idees:
		i+=1
		var cle:String=f.zone+"/"+f.action+"/"
		s+="\n\nN°%d · %s · %s · %s\n"%[i,f.zone.capitalize(),ACTIONS[f.action],f.avis]
		s+="%s · choix initial · %s.\n"%[f.signal_jeu.capitalize(),MOUVEMENTS[f.observe]]
		s+="Variante · %s\nTest proposé · %s.\n"%[f.plan,f.critere]
		s+="Scores sur 1 · variante %.3f / choix initial %.3f\n"%[f.estimation,f.reference]
		s+="Résultats observés dans ce contexte · variante %d / choix initial %d"%[vus.get(cle+f.variante,0),vus.get(cle+f.observe,0)]
	return s
