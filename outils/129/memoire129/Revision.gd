extends RefCounted
const S=preload("res://ovni/Suivi109b.gd")
const REV=preload("res://ovni/Revision109.gd")
const IA=preload("res://ovni/Recherche109c.gd")
const LAB=preload("res://ovni/Simulation109.gd")
const NIVEAUX={"blocage":5,"defense":0,"ordre":2}
var hist
var cursor:=0
var scores:={}
var resultat:={}
var a_faire:=[]
var initial:=""
var termine:=false
var annule:=false
var valide:=false
var ajouts:=[]
var actives:=[]
var simulations:=0
var empreinte_disque:=""
var exclusions:={}
var file:=[]
var serie:={}
var controle_cle:=""
var tour:=0
const GRAINES=[123101,123102,123103]
const JOURNAL=preload("res://ovni/Journal109s.gd")

func commencer(h,m,observations:=[]):
	empreinte_disque=FileAccess.get_sha256(m.FICHIER) if FileAccess.file_exists(m.FICHIER) else ""
	# Conserver les exclusions connues de l’analyse en direct.
	for obs in observations:
		if not obs is Dictionary or obs.get("type")!="alina" or not JOURNAL.entier(obs.get("id")):continue
		var n=int(obs.id)
		if not h.parties.has(n):continue
		var b=h.parties[n].bilan
		if b.ms==obs.get("ms") and b.pv==obs.get("pv") and b.victoire==obs.get("victoire") and obs.get("valide")!=true:exclusions[n]=true
	hist=h
	initial=JSON.stringify(m.d,"",true,true).sha256_text()
	for k in hist.categories:
		scores[k]={"combats":0,"cas":0,"paires":0,"gains":0,"reculs":0,"score":0,"succes":0,"pertes":0,"morts":0,"exemple":{},"controles":0}
		resultat[k]="À étudier"

func comparer(k:String,n:int,e:Dictionary,strat:int,numero:int):
	var s:Dictionary=scores[k]
	var cas:=LAB.extraire(e)
	# Même graine et même état initial, une seule variable change.
	for replica in 3:
		var graine:=1+posmod(n*65537+int(e.ms)*13+replica*997+numero,99999998)
		var a:=LAB.essai(NIVEAUX[k],graine,0,cas)
		var b:=LAB.essai(NIVEAUX[k],graine,strat,cas)
		s.paires+=1
		simulations+=2
		s.score+=b.score-a.score
		s.gains+=int(b.score>a.score)
		s.reculs+=int(b.score<a.score)
		s.succes+=int(b.ok)-int(a.ok)
		s.pertes+=b.pertes-a.pertes
		s.morts+=int(b.pv==0)-int(a.pv==0)

func etudier(c:Dictionary):
	if exclusions.has(c.combat) or c.bilan.ms<=0:return
	if hist.traces.has(c.combat) and hist.traces[c.combat].get("choix",0)<=0:return
	for k in c.exemples:
		var s:Dictionary=scores[k]
		var retenu:=false
		for e in c.exemples[k]:
			if k=="attaque" and int(e.details.get("avant",e.pv)) not in range(23,29):continue
			if k=="defense" and (e.action!="assaut" or e.energie<8 or not e.details.get("sabre_visible",false) or not e.details.get("combat_permis",false)):continue
			if k=="ordre" and e.details.get("attendus",0)<1:continue
			if k=="blocage" and e.details.get("blocage_ms",0)<=360 and e.details.get("detour_ms",0)<=5000:continue
			if k=="pistolet" and e.details.get("issue","")!="PV inchangés":continue
			if k=="trajet" and e.details.get("but","")=="detour":continue
			if e.pv<0 or e.energie<0 or e.groupe<0 or e.ennemis<0 or e.pv>100 or e.energie>100 or e.groupe>5:continue
			retenu=true
			s.cas+=1
			if s.exemple.is_empty():
				s.exemple={"id":c.combat,"compte":c.bilan.compte,"erreurs":{k:e}}
			if k in NIVEAUX:file.append([k,c.combat,e,int(REV.PISTES[k][5]),s.cas])
		s.combats+=int(retenu)

# Un pas exécute un cas ou un bloc de quatre essais, sans boucle longue sur mobile.
func controler():
	var s:Dictionary=scores[controle_cle]
	var strat:=int(REV.PISTES[controle_cle][5])
	LAB.avancer(serie)
	simulations+=4
	if serie.index<96:return
	var lot:Dictionary=serie.lots[1]
	var echec=lot.succes[strat]<lot.succes[0] or lot.pertes[strat]>lot.pertes[0] or lot.morts[strat]>lot.morts[0] or lot.scores[strat]<lot.scores[0]
	if LAB.concluant(lot,strat):s.controles+=1
	tour+=1
	if not echec and tour<GRAINES.size():
		serie=LAB.serie(GRAINES[tour],6)
		return
	if not echec and s.controles>=2:a_faire.back().statut="acceptée"
	serie={}

func preparer(k:String,m):
	var s:Dictionary=scores[k]
	var d:Dictionary=m.d
	var p:=REV.modele(k)
	if p.is_empty():
		resultat[k]="Aucune règle compatible avec cette version"
		return
	if S.refuser(d,p) or d.decisions.has(p.id):
		resultat[k]="Décision existante conservée"
		return
	for f in d.journal:
		if f.id==p.id or (f.ligne==p.ligne and f.statut in ["proposée","brouillon","acceptée"]):
			resultat[k]="Ligne %d déjà traitée · %s"%[f.ligne,f.statut]
			return
	if s.combats<2 or s.exemple.is_empty():
		resultat[k]="Indices insuffisants pour modifier une règle"
		return
	var fiche:=S.idee_r(d,s.exemple,k)
	if fiche.is_empty() or not S.conforme(fiche,d):
		resultat[k]="Règle indisponible ou réservée"
		return
	if d.journal.size()+a_faire.size()>=S.MAX_FICHES:
		resultat[k]="Journal plein, anciennes décisions conservées"
		return
	fiche.statut="brouillon"
	if k in NIVEAUX and s.gains>s.reculs and s.score>0 and s.succes>=0 and s.morts<=0 and s.pertes<=0:
		controle_cle=k
		tour=0
		serie=LAB.serie(GRAINES[0],6)
	resultat[k]="En attente de vérification"
	a_faire.append(fiche)

func pas(m):
	if termine or annule:return
	if file:
		comparer.callv(file.pop_back())
		return
	if serie:
		controler()
		return
	if cursor<hist.ids.size():
		etudier(hist.parties[hist.ids[cursor]])
	elif cursor<hist.ids.size()+scores.size():
		preparer(scores.keys()[cursor-hist.ids.size()],m)
	else:
		termine=true
		return
	cursor+=1

func enregistrer(m)->String:
	if valide:return "Analyse déjà enregistrée."
	if not termine or annule or m.bloque or m.recuperation or hist.conflit or hist.ids.is_empty():return "Aucun changement. Vérifie la mémoire."
	if JSON.stringify(m.d,"",true,true).sha256_text()!=initial:return "La mémoire a changé. Rouvre l’historique avant de recommencer."
	if a_faire.is_empty():
		valide=true
		return "%d combats étudiés. Aucune nouvelle correction admissible."%hist.ids.size()
	if empreinte_disque=="" or FileAccess.get_sha256(m.FICHIER)!=empreinte_disque:return "La sauvegarde a changé. Relance la lecture."
	var disque:Dictionary=m.lire(m.FICHIER)
	if disque.is_empty() or disque!=JSON.parse_string(JSON.stringify(m.d)):return "Mémoire modifiée ou indisponible sur disque. Analyse suspendue."
	# Une transaction pour tout le lot. Seuls des modèles embarqués et contrôlés sont admis.
	var copie:Dictionary=m.d.duplicate(true)
	for f in a_faire:
		if not S.conforme(f,copie) or not REV.PISTES.has(f.cle):return "Ligne réservée. Aucune correction enregistrée."
		if f.statut=="acceptée":
			f.debut=int(m.d.nombre)
			for b in m.d.combats.slice(-S.FENETRE):S.compter(f.avant,b,f.cle)
			if f.avant.combats<2 or f.avant.ms<=0 or not marquer(m,f):
				f.statut="brouillon"
				f.debut=0
				f.avant=S.bilan()
		copie.journal.append(f)
	if not m.valide(copie) or IA.compiler(copie.journal)==null:return "Échec de validation. Journal d’origine conservé."
	var ancien:Array=m.d.journal
	m.d.journal=copie.journal
	if not m.sauver():
		m.d.journal=ancien
		return "Échec de sauvegarde. Journal d’origine conservé."
	var relu:Dictionary=m.lire(m.FICHIER)
	if relu.is_empty() or relu.journal!=JSON.parse_string(JSON.stringify(copie.journal)) or IA.compiler(relu.journal)==null:
		m.d.journal=ancien
		var retour:bool=m.sauver()
		return "Vérification impossible. "+("Journal précédent restauré." if retour else "Vérifie le stockage et la sauvegarde de secours.")
	for f in a_faire:
		ajouts.append(f.id)
		if f.statut=="acceptée":actives.append(f.id)
		resultat[f.cle]=("Active au prochain combat" if f.statut=="acceptée" else "Brouillon à examiner")+" · L%d"%f.ligne
	valide=true
	return "%d combats étudiés   •   %d activation%s au prochain combat   •   %d brouillon%s"%[hist.ids.size(),actives.size(),"s" if actives.size()>1 else "",ajouts.size()-actives.size(),"s" if ajouts.size()-actives.size()>1 else ""]

# Les tests de la 127 exigent combat == debut. Une correction d’archive garde
# son vrai numéro d’origine, son propre repère et les mesures du journal officiel.
static func marque(f:Dictionary)->String:
	var x=f.avant
	return JSON.stringify([f.id,int(f.combat),int(f.debut),int(f.ms),int(f.ligne),int(x.combats),int(x.victoires),int(x.cas),int(x.pv),int(x.ms)]).sha256_text()

static func marquer(m,f:Dictionary)->bool:
	var code:=marque(f)
	return m.ecrire("user://suivi129-"+code+".dat",code)

static func surveiller(m):
	for f in m.d.journal:
		if f.statut!="acceptée" or not f.cle in NIVEAUX or f.has("raison"):continue
		var x=f.avant
		var y=f.apres
		if y.combats<2 or x.combats<2 or x.ms<=0 or y.ms<=0:continue
		var code:=marque(f)
		var path="user://suivi129-"+code+".dat"
		if not FileAccess.file_exists(path) or FileAccess.get_file_as_string(path)!=code:continue
		if y.cas*x.ms>x.cas*y.ms or y.victoires*x.combats<x.victoires*y.combats or y.pv*x.combats<x.pv*y.combats:
			S.decider(m,f,"retirée")
			if f.statut!="retirée":return false
	return true
