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

func commencer(h,m):
	hist=h
	initial=JSON.stringify(m.d,"",true,true).sha256_text()
	for k in hist.categories:
		scores[k]={"combats":0,"cas":0,"paires":0,"gains":0,"reculs":0,"score":0,"succes":0,"pertes":0,"morts":0,"exemple":{},"controles":0}
		resultat[k]="À étudier"

func comparer(k:String,n:int,e:Dictionary,strat:int):
	var s:Dictionary=scores[k]
	var cas:=LAB.extraire(e)
	# Même graine et même état initial, une seule variable change.
	for replica in 3:
		var graine:=1+posmod(n*65537+int(e.ms)*13+replica*997+int(s.cas),99999998)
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
			if e.pv>100 or e.energie>100 or e.groupe>5:continue
			retenu=true
			s.cas+=1
			if s.exemple.is_empty():
				s.exemple={"id":c.combat,"compte":c.bilan.compte,"erreurs":{k:e}}
			if k in NIVEAUX:comparer(k,c.combat,e,int(REV.PISTES[k][5]))
		s.combats+=int(retenu)

func controles(k:String)->bool:
	var s:Dictionary=scores[k]
	if not NIVEAUX.has(k) or s.combats<2 or s.gains<=s.reculs or s.score<=0 or s.succes<0 or s.morts>0 or s.pertes>0:return false
	var strat:=int(REV.PISTES[k][5])
	# Les trois lots indépendants du laboratoire n'utilisent aucun incident du joueur.
	for graine in [123101,123102,123103]:
		var serie:=LAB.serie(graine,6)
		for i in 96:LAB.avancer(serie)
		simulations+=384
		var controle:Dictionary=serie.lots[1]
		if controle.succes[strat]<controle.succes[0] or controle.pertes[strat]>controle.pertes[0] or controle.morts[strat]>controle.morts[0] or controle.scores[strat]<controle.scores[0]:return false
		if LAB.concluant(controle,strat):s.controles+=1
	return s.controles>=2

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
	if controles(k):
		fiche.statut="acceptée"
		fiche.debut=int(d.nombre)
		for b in d.combats.slice(-S.FENETRE):S.compter(fiche.avant,b,k)
	resultat[k]="En attente de vérification"
	a_faire.append(fiche)

func pas(m):
	if termine or annule:return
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
	var disque:Dictionary=m.lire(m.FICHIER)
	if disque.is_empty() or disque.nombre!=m.d.nombre or disque.journal!=JSON.parse_string(JSON.stringify(m.d.journal)):return "Mémoire modifiée ou indisponible sur disque. Analyse suspendue."
	# Une transaction pour tout le lot. Seuls des modèles embarqués et contrôlés sont admis.
	var copie:Dictionary=m.d.duplicate(true)
	for f in a_faire:
		if not S.conforme(f,copie) or not REV.PISTES.has(f.cle):return "Ligne réservée. Aucune correction enregistrée."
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
	return "%d combats étudiés · %d correction(s) active(s) au prochain combat · %d brouillon(s)."%[hist.ids.size(),actives.size(),ajouts.size()-actives.size()]
