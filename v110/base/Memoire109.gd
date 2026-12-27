extends RefCounted
# Pas de dépendance native. Deux générations validées, un temporaire et un export.
const FICHIER := "user://alina109.dat"
const EXPORT := "user://relais_alina109.json"
const MAX_OCTETS := 524288
const VERSION := 3
const SUIVI := preload("res://ovni/Suivi109b.gd")
const IA=preload("res://ovni/Recherche109c.gd")
const REV := preload("res://ovni/Revision109.gd")
var offre := {}
const OBS := preload("res://ovni/Observation109.gd")
const LAB := preload("res://ovni/Simulation109.gd")
var d := {"version":VERSION,"combats":[],"nombre":0,"victoires":0,"essais":0,"succes":0,
	"us":0,"series":[],"travail":{},"pistes":{},"decisions":{},"lecons":{},"creations":[],"revisions":0,"journal":[]}
var alerte := ""
var recuperation := false
var bloque := false
var incompatible := false

func _init() -> void:
	var courant := lire(FICHIER)
	if incompatible:
		bloque = true
		alerte = "Version de mémoire non prise en charge. Aucune écriture."
	elif not courant.is_empty():
		d = courant
	elif FileAccess.file_exists(FICHIER) or FileAccess.file_exists(FICHIER+".bak"):
		var precedent := lire(FICHIER+".bak")
		if not precedent.is_empty():
			d = precedent
			recuperation = true
			alerte = "Dernière génération illisible. Sauvegarde précédente chargée."
		else:
			bloque = true
			alerte = "Mémoire illisible ou version incompatible. Fichiers conservés, écriture suspendue."

static func nombre(v, maximum := 9e14) -> bool:
	return typeof(v) in [TYPE_FLOAT,TYPE_INT] and is_finite(v) and v>=0 and v<=maximum and floor(v)==v

static func liste(v, limite: int) -> bool:
	return v is Array and v.size()<=limite

static func structure(v, champs: Array) -> bool:
	return v is Dictionary and v.has_all(champs) and v.size()==champs.size()

static func valide_fait(f) -> bool:
	if not structure(f,["type","zone","ms","pv","action","energie","amis","ennemis","groupe","details"]): return false
	if not (f.action is String and f.type is String and f.zone is String and f.details is Dictionary): return false
	for k in ["ms","pv","energie","amis","ennemis","groupe"]:
		if not nombre(f[k]): return false
	for k in ["avant","attendus"]:
		if f.details.has(k) and not nombre(f.details[k]): return false
	return f.pv<=100 and f.energie<=100 and f.groupe<=5

static func valide_serie(t) -> bool:
	if not structure(t,LAB.serie(1,3).keys()): return false
	for k in ["graine","reps","index","combat","candidat","retenu","us","max_us"]:
		if not nombre(t[k]): return false
	if t.graine>99999999 or t.reps<3 or t.reps>192 or t.index>t.reps*16 or t.candidat>3 or t.retenu>3: return false
	if not liste(t.exemple,4) or not liste(t.lots,2) or t.lots.size()!=2 or not t.cas is Dictionary: return false
	if t.index>0 and t.exemple.size()!=4: return false
	for r in t.exemple:
		if not structure(r,["score","ok","pv","pertes","protege","reserve","parades","tirs","blocages","tours"]): return false
		if not r.ok is bool or typeof(r.score) not in [TYPE_INT,TYPE_FLOAT] or not nombre(absf(r.score),100): return false
		for k in ["pv","pertes","protege","reserve","parades","tirs","blocages","tours"]:
			if not nombre(r[k],100): return false
	if t.cas:
		if not structure(t.cas,["vie","reserve","menaces","allies","tir","attente","mur"]): return false
		for k in ["vie","reserve","menaces","allies","attente"]:
			if not nombre(t.cas[k],100): return false
		if t.cas.vie<1 or t.cas.allies>5 or t.cas.menaces<1 or t.cas.menaces>6 or t.cas.attente>6: return false
		if not (t.cas.tir is bool and t.cas.mur is bool): return false
	for p in 2:
		var lot = t.lots[p]
		if not structure(lot,["n","scores","succes","gains","reculs","domaines","pertes","morts"]): return false
		if lot.n!=clampi(int(t.index-t.reps*8*p),0,int(t.reps*8)): return false
		for k in lot:
			if k=="n": continue
			if not liste(lot[k],4) or lot[k].size()!=4: return false
			for n in lot[k]:
				if not typeof(n) in [TYPE_FLOAT,TYPE_INT] or not nombre(absf(n),200000): return false
	return true

func journal_valide(x: Dictionary) -> bool:
	if not liste(x.journal,SUIVI.MAX_FICHES): return false
	var reserves := {}
	var src:=IA.lignes()
	for f in x.journal:
		if not f is Dictionary:return false
		var champs:=["cle","id","combat","ms","zone","occurrences","statut","debut",
			"avant","apres","ligne","original","propose"]
		if f.has("raison"):champs.append_array(["raison","risque"])
		if not structure(f,champs):return false
		if not f.cle is String or f.cle not in OBS.INDICES or not f.zone is String: return false
		if not f.statut is String or f.statut not in SUIVI.ETATS: return false
		for k in ["combat","ms","occurrences","debut","ligne"]:
			if not nombre(f[k]): return false
		if f.combat<1 or f.combat>x.nombre or f.debut>x.nombre or f.occurrences<1: return false
		if f.has("raison"):
			if not f.raison is String or not f.risque is String or not IA.conforme(f,src):return false
		else:
			var regle: Array = REV.PISTES[f.cle]
			if f.original!="\t"+regle[1] or f.propose!="\t"+regle[2]: return false
			if f.id!=(REV.SOURCE+"\n"+regle[0]+"\n"+regle[1]+"\n"+regle[2]).sha256_text(): return false
		if f.statut in ["acceptée","brouillon"]:
			if reserves.has(int(f.ligne)): return false
			reserves[int(f.ligne)]=true
		if f.statut in ["acceptée","retirée"]:
			if f.debut<f.combat or (not f.has("raison") and f.statut=="acceptée" and SUIVI.refuser(x,f)): return false
		elif f.debut!=0: return false
		for r in [f.avant,f.apres]:
			if not structure(r,SUIVI.bilan().keys()): return false
			for n in r.values():
				if not nombre(n): return false
			if r.combats>SUIVI.FENETRE or r.victoires>r.combats or r.pv>100*r.combats: return false
	return true

func valide(x) -> bool:
	if not structure(x,d.keys()) or x.version!=VERSION: return false
	for k in ["nombre","victoires","essais","succes","us","revisions"]:
		if not nombre(x[k]): return false
	if not liste(x.combats,16) or not liste(x.series,8) or not liste(x.creations,12): return false
	if not x.pistes is Dictionary or not x.decisions is Dictionary or not x.lecons is Dictionary or not x.travail is Dictionary: return false
	if x.travail:
		if not valide_serie(x.travail) or x.travail.index>=x.travail.reps*16: return false
	for t in x.series:
		if not valide_serie(t) or t.index!=t.reps*16: return false
	for b in x.combats:
		if not structure(b,["id","victoire","pv","minimum","pertes","choix","ms","faits","compte","erreurs","fps","mesures","phys_us","mio","max_groupe"]): return false
		if not b.victoire is bool or not b.compte is Dictionary or not b.erreurs is Dictionary or not liste(b.faits,48): return false
		for k in ["id","pv","minimum","pertes","choix","ms","mesures","phys_us","mio","max_groupe"]:
			if not nombre(b[k]): return false
		if not nombre(b.fps) and b.fps!=-1: return false
		for n in b.compte.values():
			if not nombre(n): return false
		for f in b.faits:
			if not valide_fait(f): return false
		for k in b.erreurs:
			if k not in OBS.INDICES or not valide_fait(b.erreurs[k]) or b.erreurs[k].type!=k: return false
	for k in x.pistes:
		var piste = x.pistes[k]
		if not structure(piste,["cle","combat","graine","ligne","fonction","fichier","original","propose","tests","confiance","fait"]): return false
		if not nombre(piste.combat) or not nombre(piste.graine) or not nombre(piste.ligne) or not valide_fait(piste.fait): return false
		for champ in ["cle","fonction","fichier","original","propose","tests","confiance"]:
			if not piste[champ] is String: return false
	for k in x.decisions:
		var choix = x.decisions[k]
		if not structure(choix,["statut","combat","graine"]) or choix.statut not in ["validée","refusée"] or not nombre(choix.combat) or not nombre(choix.graine): return false
	if not journal_valide(x): return false
	for l in x.lecons.values():
		if not structure(l,["essais","ok","suite","derniere"]): return false
		for n in l.values():
			if not nombre(n): return false
	for c in x.creations:
		if not nombre(c,4): return false
	return true

func lire(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin): return {}
	var f := FileAccess.open(chemin,FileAccess.READ)
	if not f or f.get_length()>MAX_OCTETS: return {}
	var somme := f.get_line()
	var texte := f.get_buffer(f.get_length()-f.get_position()).get_string_from_utf8()
	f.close()
	if texte.sha256_text()!=somme: return {}
	var json := JSON.new()
	if json.parse(texte)!=OK: return {}
	# Migration à la première sauvegarde. Les anciens avis ne deviennent jamais actifs.
	if json.data is Dictionary and json.data.get("version")==1 and not json.data.has("journal"):
		json.data.journal=[]
		json.data.version=VERSION
	if json.data is Dictionary and json.data.get("version")==2:json.data.version=VERSION
	if json.data is Dictionary and json.data.get("version")!=VERSION:
		if chemin==FICHIER: incompatible=true
		return {}
	if not valide(json.data): return {}
	return json.data

func ecrire(chemin: String, texte: String) -> bool:
	if bloque or texte.to_utf8_buffer().size()>MAX_OCTETS: return false
	var tmp := chemin+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	f.store_string(texte)
	f.flush()
	var ok := f.get_error()==OK
	f.close()
	if not ok: return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(chemin))==OK

func sauver() -> bool:
	if bloque: return false
	var texte := JSON.stringify(d)
	var ok := valide(d) and texte.to_utf8_buffer().size()+65<=MAX_OCTETS
	if ok and not recuperation and FileAccess.file_exists(FICHIER):
		var ancien := lire(FICHIER)
		if ancien.is_empty():
			ok = false
		else:
			var brut := JSON.stringify(ancien)
			ok = ecrire(FICHIER+".bak",brut.sha256_text()+"\n"+brut)
	if ok: ok = ecrire(FICHIER,texte.sha256_text()+"\n"+texte)
	if ok:
		recuperation = false
		alerte = ""
	else: alerte = "Écriture impossible. État courant en mémoire seulement."
	return ok

func restaurer() -> bool:
	var ancien := lire(FICHIER+".bak")
	if bloque or ancien.is_empty(): return false
	# Un retour arrière ne peut jamais annuler un refus ni ressusciter une approbation.
	ancien.decisions = d.decisions.duplicate(true)
	# Garder la chronologie des essais réels en restaurant le laboratoire.
	for champ in ["journal","combats","nombre","victoires"]:
		ancien[champ]=d[champ]
	for id in d.decisions:
		if d.pistes.has(id): ancien.pistes[id] = d.pistes[id].duplicate(true)
	var avant := d
	d = ancien
	if sauver(): return true
	d = avant
	return false

func ajouter(b: Dictionary) -> bool:
	offre={}
	if bloque or b.has("id"): return false
	var avant := d.duplicate(true)
	d.nombre += 1
	b.id = d.nombre
	d.victoires += int(b.victoire)
	d.combats.append(b)
	if d.combats.size()>16: d.combats.pop_front()
	offre=SUIVI.analyser(d,b)
	if sauver(): return true
	offre={}
	d=avant
	b.erase("id")
	alerte="Combat non enregistré. Vérifie le stockage."
	return false

func retenir(p: Dictionary) -> bool:
	if bloque or p.is_empty() or d.decisions.has(p.id): return false
	var copie := {}
	for k in ["cle","combat","graine","ligne","fonction","fichier","original","propose","tests","confiance","fait"]:
		copie[k] = p[k]
	if d.pistes.get(p.id)==copie: return true
	d.pistes[p.id] = copie
	return sauver()

func classement(limite := 10) -> Array:
	var compte := {}
	for b in d.combats.slice(-limite):
		for cle in b.erreurs:
			if not compte.has(cle): compte[cle] = {"cle":cle,"nombre":0,"combats":0}
			compte[cle].nombre += b.compte.get(cle,0)
			compte[cle].combats += 1
	var tri := compte.values()
	tri.sort_custom(func(a,b): return a.nombre>b.nombre if a.nombre!=b.nombre else a.cle<b.cle)
	return tri

func analyser(limite := 10) -> String:
	var s := "%d derniers combats étudiés sur %d au total."%[mini(limite,d.combats.size()),d.nombre]
	for r in classement(limite):
		s += "\n%s   •   %d occurrences dans %d combats\n%s"%[r.cle,r.nombre,r.combats,OBS.MOTIFS[r.cle]]
	return s if not d.combats.is_empty() else "Aucun combat terminé depuis la mise à jour 109."

func contexte(question: String) -> String:
	if d.combats.is_empty(): return ""
	var mots := {"defense":["parade","défense","sabre"],"ordre":["escouade","flanc","renfort"],
		"attaque":["assaut","attaque"],"blocage":["obstacle","navigation"],"trajet":["trajet","déplacement"],
		"frappe":["sabre","frappe"],"pistolet":["tir","pistolet"]}
	for r in classement():
		for mot in mots[r.cle]:
			if mot in question.to_lower():
				var piste := int({"defense":1,"ordre":2,"blocage":3}.get(r.cle,0))
				var ajout := ""
				if piste and not d.series.is_empty():
					var synthese := LAB.consolider(d.series,piste)
					ajout = " Simulation • "+LAB.POLITIQUES[piste]+" "+synthese.avis+"."
				return "\nObservation 109 (%d cas dans %d combats). "%[r.nombre,r.combats]+OBS.MOTIFS[r.cle]+" Cause à tester."+ajout
	return ""

func exporter(proposition: Dictionary, composants: Array) -> bool:
	var relais := {"memoire":d,"proposition_non_executee":proposition,"composants":composants,
		"moteur":Engine.get_version_info().string,"suite":"Comparer les combats avant et après dans memoire.journal. Les avis pour examen restent séparés."}
	return ecrire(EXPORT,JSON.stringify(relais))
