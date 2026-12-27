extends RefCounted
# Les seuls remplacements permis sont les constantes ci-dessous. Aucun texte du carnet ou du modèle.
const OBS := preload("res://ovni/Observation109.gd")
const LAB := preload("res://ovni/Simulation109.gd")
const EMPREINTE := "bc8ab0157711c058074c0ebe4edba69329d2e64f0d6dc145f7ef67e136d78437"
const SOURCE := "res://ovni/Autonomie107.gd"
# fonction, ancre unique, remplacement, justification, risque, indice dans le modèle
const PISTES := {
	"defense": ["intercepter107",'if action=="garde" and lame.visible and energie>=8. and permis():',
		'if action in ["garde","assaut"] and lame.visible and energie>=8. and permis():',
		"Autoriser une interception géométriquement valide pendant l’assaut.",
		"Consommation supplémentaire et changement de l’équilibre du sabre.",1],
	"ordre": ["commander108",'plan108="couverture" if action=="repli" or vie<35. else ("flancs" if action=="assaut" else "protection")',
		'plan108="couverture" if action=="repli" or vie<35. else ("flancs" if action=="assaut" and not (effectif108<5 and appui!=null and is_instance_valid(appui.navette) and not appui.navette.is_queued_for_deletion() and appui.livres<6) else "protection")',
		"Conserver la protection pendant une arrivée de renforts avec une escouade incomplète.",
		"Retard à la prise de position et poste temporairement exposé.",2],
	"blocage": ["chemin","if blocage>.48 or detour>7.:","if blocage>.36 or detour>5.:",
		"Essayer une inversion de direction plus tôt.","Oscillations près des portes, contrôles supplémentaires.",3],
	"attaque": ["choisir","elif vie<=22. and menace and autonomie!=\"Défendre\":",
		"elif vie<=28. and menace and autonomie!=\"Défendre\":",
		"Comparer un repli plus précoce quand les PV sont bas.","Abandon prématuré d’un allié.",0],
	"pistolet": ["viser107","prochain_contact=(.28 if veteran else .64)*(1.5 if epargne else 1.)",
		"prochain_contact=(.28 if veteran else .70)*(1.5 if epargne else 1.)",
		"Comparer une cadence légèrement réduite hors bonus. Le tirage des ratés est déterministe.",
		"Moins de tirs sans gain de précision garanti.",0],
	"trajet": ["choisir","direction*=minf(1.,(longueur-rayon*.75)/maxf(.1,decision*2.45))",
		"direction*=minf(1.,(longueur-rayon*.60)/maxf(.1,decision*2.45))",
		"Freiner un peu plus tard à l’approche du but pour éviter de ralentir trop tôt.",
		"Risque de dépasser le point visé.",0],
	"frappe": ["avancer_pose","if vec.length()<=1.93 and axe.dot(vec.normalized())>.72 and energie>=13. and prochain_contact<=0. and degage(menace) and lame.swing():",
		"if vec.length()<=1.80 and axe.dot(vec.normalized())>.76 and energie>=13. and prochain_contact<=0. and degage(menace) and lame.swing():",
		"Mesurer l’effet d’un déclenchement plus proche et mieux aligné.","Moins d’occasions de frapper.",0]
}

static func modele(cle: String, texte := "") -> Dictionary:
	if not PISTES.has(cle): return {}
	var p: Array = PISTES[cle]
	if texte=="": texte=FileAccess.get_file_as_string(SOURCE)
	if texte.sha256_text()!=EMPREINTE: return {}
	var ligne := "\t"+str(p[1])+"\n"
	if texte.count(ligne)!=1: return {}
	var avant := texte.left(texte.find(ligne))
	if not avant.substr(avant.rfind("\nfunc ")+1).begins_with("func "+str(p[0])+"("): return {}
	var id: String = (SOURCE+"\n"+p[0]+"\n"+p[1]+"\n"+p[2]).sha256_text()
	return {"id":id,"cle":cle,"fichier":SOURCE,"fonction":p[0],"ligne":avant.count("\n")+1,
		"original":"\t"+p[1],"propose":"\t"+p[2],"raison":p[3],"risque":p[4],"strategie":p[5]}

static func correspond(p: Dictionary) -> bool:
	var attendu := modele(str(p.get("cle","")))
	if attendu.is_empty(): return false
	for k in attendu:
		if attendu[k]!=p.get(k): return false
	return true

static func proposer(d: Dictionary, b: Dictionary, cle: String) -> Dictionary:
	if b.is_empty() or not b.erreurs.has(cle): return {}
	var p := modele(cle)
	if p.is_empty() or d.decisions.has(p.id) or p.id in actifs(d.journal): return {}
	var f: Dictionary = b.erreurs[cle]
	if cle=="attaque" and int(f.details.get("avant",f.pv)) not in range(23,29): return {}
	p.combat = b.id
	p.fait = f
	p.graine = 0
	p.diagnostic = OBS.MOTIFS[cle]
	p.confiance = "Faible, effet en jeu inconnu."
	p.tests = "Aucun test lié. Utilise le laboratoire puis le projet de développement."
	p.references = ""
	for i in range(d.series.size()-1,-1,-1):
		var t: Dictionary = d.series[i]
		if t.combat!=b.id or t.cas!=LAB.extraire(f) or p.strategie==0: continue
		p.graine = t.graine
		p.tests = "Analogie simulée uniquement • "+LAB.POLITIQUES[int(p.strategie)]+"\n"+LAB.comparer(t)
		var consensus := LAB.consolider(d.series,p.strategie)
		p.tests+="\nSéries indépendantes • %d favorables, %d défavorables."%[consensus.favorables,consensus.defavorables]
		if not consensus.defavorables and consensus.favorables>=2 and int(t.retenu)==int(p.strategie):
			p.confiance = "Moyenne dans le modèle. Effet en jeu inconnu."
		break
	return p

static func decrire(p: Dictionary) -> String:
	if p.is_empty(): return "Aucune piste inédite suffisamment documentée pour ce combat."
	return ("HYPOTHÈSE    /    combat %d à %d ms\n%s\n%s  •  %s  •  ligne %d\n\nOriginal\n%s\n\nProposition non exécutée\n%s\n\n%s\nRisque • %s\nConfiance • %s\n%s\n%s\n\nValidation pour examen externe uniquement."%
		[p.combat,p.fait.ms,p.diagnostic,p.fichier,p.fonction,p.ligne,p.original,p.propose,p.raison,p.risque,p.confiance,p.tests,p.references])

static func decider(memoire, p: Dictionary, oui: bool) -> bool:
	if not correspond(p) or p.id in actifs(memoire.d.journal) or memoire.d.decisions.has(p.id) or not p.has_all(["combat","graine","fait"]): return false
	var preuve := false
	for b in memoire.d.combats:
		if b.id==p.combat and b.erreurs.get(p.cle)==p.fait: preuve=true
	if not preuve: return false
	memoire.d.decisions[p.id] = {"statut":"validée" if oui else "refusée","combat":p.combat,"graine":p.graine}
	if memoire.sauver(): return true
	memoire.d.decisions.erase(p.id)
	return false

# 109b • Le script installé et son empreinte Guardian restent inchangés.
# Une partie reçoit soit le script de base, soit une copie corrigée en mémoire.
static func actifs(journal: Array) -> Array:
	var ids := []
	for fiche in journal:
		if fiche.statut=="acceptée": ids.append(fiche.id)
	return ids

static func compiler(ids: Array) -> GDScript:
	var base := load(SOURCE) as GDScript
	if not base or base.source_code.sha256_text()!=EMPREINTE or FileAccess.get_sha256(SOURCE)!=EMPREINTE:
		return null
	if ids.is_empty(): return base
	var code := base.source_code
	var n := 0
	# La sauvegarde ne fournit que des identifiants. On reconstruit tout depuis
	# les modèles vérifiés, sans importer une ligne, un fichier ou un chemin externe.
	for cle in PISTES:
		var p := modele(cle,base.source_code)
		if p.is_empty() or p.id not in ids: continue
		var ancre: String = "\n"+p.original+"\n"
		if code.count(ancre)!=1 or "\n" in p.propose or "\r" in p.propose: return null
		code=code.replace(ancre,"\n"+p.propose+"\n")
		n+=1
	if n!=ids.size(): return null
	var variante := GDScript.new()
	variante.source_code=code
	if variante.reload()!=OK or not variante.can_instantiate(): return null
	return variante
