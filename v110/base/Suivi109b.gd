extends RefCounted
# Une fiche par proposition, conservée avec la mémoire locale de la 109.
const IA=preload("res://ovni/Recherche109c.gd")
const REV := preload("res://ovni/Revision109.gd")
const OBS := preload("res://ovni/Observation109.gd")
const MAX_FICHES := 100
const FENETRE := 5
const ETATS := ["proposée","brouillon","acceptée","retirée","classée"]
const NOMS := {"ordre":"Escouade","blocage":"Obstacle","trajet":"Déplacement","defense":"Parade",
	"frappe":"Sabre","pistolet":"Pistolet","attaque":"Repli"}

static func bilan() -> Dictionary:
	return {"combats":0,"victoires":0,"pv":0,"ms":0,"cas":0}

static func compter(total: Dictionary, b: Dictionary, cle: String) -> void:
	if total.combats>=FENETRE: return
	total.combats+=1
	total.victoires+=int(b.victoire)
	total.pv+=b.pv
	total.ms+=b.ms
	total.cas+=b.compte.get(cle,0)

static func refuser(d: Dictionary, p: Dictionary) -> bool:
	# La règle de formation sur deux lignes de la 109 a un ancien identifiant.
	for id in d.decisions:
		if d.decisions[id].statut=="refusée" and (id==p.id or d.pistes.get(id,{}).get("cle")==p.cle):
			return true
	return false

static func analyser(d: Dictionary, b: Dictionary) -> Dictionary:
	for f in d.journal:
		if f.statut=="acceptée":compter(f.apres,b,f.cle)
	return {}

static func conforme(f: Dictionary, d: Dictionary) -> bool:
	if not f.has("raison"):return f.statut=="acceptée"
	if not IA.conforme(f,IA.lignes()):return false
	for h in d.journal:
		if h.statut=="acceptée" and h.ligne==f.ligne and not is_same(h,f):return false
	return true

static func decider(memoire, f: Dictionary, choix: String) -> String:
	var d: Dictionary = memoire.d
	if memoire.bloque or f.is_empty() or not d.journal.any(func(h):return is_same(h,f)) or not conforme(f,d):
		return "Proposition indisponible. Aucun changement."
	var reponse := ""
	match choix:
		"brouillon":
			if f.statut!="proposée": return "Offre déjà traitée."
			reponse="Brouillon enregistré. Le jeu reste inchangé."
		"acceptée":
			if f.statut not in ["proposée","brouillon"]: return "Offre déjà traitée."
			reponse="Correction acceptée. Elle sera active dès le prochain combat."
		"retirée":
			if f.statut!="acceptée": return "Correction inactive."
			reponse="Ligne d’origine rétablie pour le prochain combat."
		_: return "Choix inconnu."
	var ancien: Array = d.journal.duplicate(true)
	f.statut=choix
	if choix=="acceptée":
		f.debut=d.nombre
		for b in d.combats.slice(-FENETRE): compter(f.avant,b,f.cle)
	for autre in d.journal:
		if autre.ligne==f.ligne and not is_same(autre,f) and autre.statut in ["proposée","brouillon"]:
			autre.statut="classée"
	if choix!="brouillon" and IA.compiler(d.journal)==null:
		d.journal=ancien
		return "Compilation impossible. Le jeu reste inchangé."
	if not memoire.sauver():
		d.journal=ancien
		return "Enregistrement impossible. Le jeu reste inchangé."
	return reponse

static func chiffres(r: Dictionary) -> String:
	if not r.combats: return "en attente du prochain combat"
	var taux := "%.1f cas/min"%(60000.*r.cas/r.ms) if r.ms else "durée insuffisante"
	return "%d combat%s   •   %s   •   %.1f PV en moyenne   •   %d victoire%s"%[r.combats,"s" if r.combats>1 else "",taux,float(r.pv)/r.combats,r.victoires,"s" if r.victoires>1 else ""]

static func resultats(f: Dictionary) -> String:
	return "%s   •   %s   •   début du test après le combat %d\nAvant   %s\nAprès   %s"%[NOMS[f.cle]+" L"+str(int(f.ligne)),f.statut,f.debut,chiffres(f.avant),chiffres(f.apres)]

static func progres(d: Dictionary) -> String:
	var s := ""
	for f in d.journal:
		if f.statut in ["acceptée","retirée"]: s+=resultats(f)+"\n\n"
	if s=="": return "Aucune correction appliquée pour l’instant.\n\n"
	return s+"Jusqu’à cinq combats de chaque côté. Le contexte et les autres corrections peuvent aussi changer les résultats.\n\n"
