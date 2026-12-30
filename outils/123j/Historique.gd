extends RefCounted
# Archive complémentaire. Les schémas de la mémoire 109 et du journal du jeu restent inchangés.
const R=preload("res://ovni/Rapport109s.gd")
const J=preload("res://ovni/Journal109s.gd")
const F=preload("res://ovni/Fiche109p.gd")
const RACINE="user://Alina123j/"
const MAX_FICHE=524288
const MAX_EXPORT=33554432
var parties:={}
var ids:=[]
var remarques:=[]
var categories:={}
var total:=0
var retrouves:=0
var manquants:=0
var concernes:=0
var interrompus:=0
var nombre:=0
var victoires:=0
var conflit:=false
var traces:={}
var derniers:={}

static func empreinte(b:Dictionary)->String:
	return JSON.stringify(F.resumer(b),"",true).sha256_text()

static func chemin(b:Dictionary)->String:
	return RACINE+str(int(b.id))+"-"+empreinte(b)+".dat"

static func lire(path:String,signature:String)->Dictionary:
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>MAX_FICHE:return {}
	var contenu=J.ouvrir_ligne(f.get_as_text())
	f.close()
	if contenu.get("version")!=1 or not contenu.get("combat") is Dictionary:return {}
	var b:Dictionary=contenu.combat
	if R.bilan(b).is_empty() or empreinte(b)!=signature or not b.get("faits") is Array or not b.get("erreurs") is Dictionary:return {}
	return b

static func conserver(b:Dictionary)->bool:
	if R.bilan(b).is_empty() or not b.get("faits") is Array or not b.get("erreurs") is Dictionary:return false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RACINE))!=OK:return false
	var path:=chemin(b)
	if FileAccess.file_exists(path):return not lire(path,empreinte(b)).is_empty()
	var brut:=J.sceller({"version":1,"combat":b})
	if brut.to_utf8_buffer().size()>MAX_FICHE:return false
	var tmp:=path+".part"
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(brut)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	if not ok or FileAccess.get_sha256(tmp)!=brut.sha256_text() or FileAccess.file_exists(path):return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))==OK

func ajouter_trace(b:Dictionary):
	var n:=int(b.id)
	if n<1 or n>nombre or not parties.has(n):return
	var c:Dictionary=parties[n]
	if empreinte(b)!=empreinte(c.bilan):return
	# Une archive plus riche complète les informations sur le combat, jamais ses compteurs.
	traces[n]=b

func charger(m):
	var rapport=R.new()
	rapport.charger(m)
	assembler(m,rapport.combats.values(),rapport.interruptions.size())
	remarques.append_array(rapport.avis)
	if rapport.attendus>nombre:
		remarques.append("Un autre compteur dépasse la mémoire active. Les parties supplémentaires restent séparées.")
	for n in ids:
		if traces.has(n):continue
		var b:Dictionary=parties[n].bilan
		var path:=chemin(b)
		if not FileAccess.file_exists(path):continue
		var sauvegarde:=lire(path,empreinte(b))
		if sauvegarde.is_empty():remarques.append("Archive illisible du combat %d. Bilan du jeu conservé."%n)
		else:ajouter_trace(sauvegarde)

func assembler(m,lignes:Array,interruptions:int):
	nombre=int(m.d.nombre)
	victoires=int(m.d.victoires)
	parties.clear()
	categories.clear()
	remarques.clear()
	traces.clear()
	derniers.clear()
	total=0
	retrouves=0
	manquants=0
	concernes=0
	interrompus=interruptions
	conflit=false
	for b in m.d.combats:derniers[int(b.id)]=b
	for ligne in lignes:
		if not ligne is Dictionary or not J.entier(ligne.get("combat")):continue
		var n:=int(ligne.combat)
		if n<1 or n>nombre:continue
		var bilan:=R.bilan(ligne.get("bilan"))
		if bilan.is_empty() or bilan.id!=n:continue
		if derniers.has(n) and empreinte(derniers[n])!=empreinte(bilan):
			conflit=true
			continue
		if parties.has(n):
			if parties[n].bilan!=bilan:conflit=true
			continue
		var c:={"combat":n,"bilan":bilan,"faits":[],"erreurs":{},"categories":{},"total":0,"trouves":0,"manquants":0,"exemples":{}}
		var recus:={}
		var uniques:={}
		if ligne.get("faits") is Array:
			for brut in ligne.faits:
				var e:=J.filtrer(brut)
				if e.is_empty() or e.ms>bilan.ms+2000:continue
				var uid=str(brut.get("id",""))
				if uid!="" and uniques.has(uid):continue
				if uid!="":uniques[uid]=true
				var k:String=e.type
				if recus.get(k,0)>=bilan.compte.get(k,0):continue
				recus[k]=int(recus.get(k,0))+1
				c.faits.append(e)
				if brut.get("index_seul",false) or brut.get("exemple_fiche",false):continue
				if not e.has_all(["pv","energie","ennemis","groupe","action"]):continue
				if not e.has("details"):e.details={}
				if not c.erreurs.has(k):c.erreurs[k]=e
				if not c.exemples.has(k):c.exemples[k]=[]
				c.exemples[k].append(e)
		for k in F.CLES:
			var nb:=int(bilan.compte.get(k,0))
			if nb<=0:continue
			var recu:=int(recus.get(k,0))
			c.categories[k]={"total":nb,"retrouves":recu}
			c.total+=nb
			c.trouves+=recu
			if not categories.has(k):categories[k]={"combats":0,"total":0,"retrouves":0}
			categories[k].combats+=1
			categories[k].total+=nb
			categories[k].retrouves+=recu
		c.manquants=c.total-c.trouves
		total+=c.total
		retrouves+=c.trouves
		manquants+=c.manquants
		concernes+=int(c.total>0)
		parties[n]=c
	ids=parties.keys()
	ids.sort()
	ids.reverse()
	for b in m.d.combats:ajouter_trace(b)
	if conflit:remarques.append("Bilans contradictoires. Autocorrection suspendue.")
	if ids.size()!=nombre:remarques.append("%d bilan(s) indisponible(s). Seuls les combats retrouvés sont étudiés."%(nombre-ids.size()))

func relire_export(m,path:String)->String:
	# Lecture privée des données. Ni code, ni décisions, ni poids du JSON ne sont importés.
	var f:=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>MAX_EXPORT:return "Fichier absent ou trop volumineux."
	var obj=JSON.parse_string(f.get_as_text())
	f.close()
	if not obj is Dictionary or obj.get("format")!="Alina-115-Tel-1" or not obj.get("memoire") is Dictionary or not obj.get("incidents") is Dictionary:return "Export Alina non reconnu."
	var liste=obj.incidents.get("combats")
	var brut=obj.memoire.get("combats")
	if not liste is Array or not brut is Array or not J.entier(obj.memoire.get("nombre")):return "Historique invalide."
	# Exiger un recouvrement exact avec l'historique déjà connu du joueur.
	var liens:=0
	var vus:={}
	var donnees:=[]
	for c in liste:
		if not c is Dictionary or not J.entier(c.get("combat")):continue
		var b:=R.bilan(c.get("bilan"))
		if not b or b.id!=c.combat or b.id>nombre or b.id>obj.memoire.nombre:continue
		if vus.has(b.id):return "Doublon dans l’export."
		vus[b.id]=true
		if parties.has(b.id):
			if parties[b.id].bilan!=b:return "Ce fichier contredit le combat %d. Aucun ajout."%b.id
			liens+=1
		donnees.append(c)
	if liens<mini(3,nombre) or liens==0:return "Historique commun insuffisant. Aucun ajout."
	var nouveaux:=0
	for b in brut:
		var r:=R.bilan(b)
		if not r or not parties.has(r.id) or r!=parties[r.id].bilan or traces.has(r.id):continue
		var controle:Dictionary=m.d.duplicate()
		controle.combats=[b]
		if not m.valide(controle):continue
		if not conserver(b):return "Écriture de l’archive impossible. Les originaux sont intacts."
		ajouter_trace(b)
		nouveaux+=1
	return "%d combat(s) récupérés avec leurs observations détaillées. Compteurs inchangés."%nouveaux
