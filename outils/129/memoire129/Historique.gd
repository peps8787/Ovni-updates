extends RefCounted
# Archive complémentaire. Les schémas de la mémoire 109 et du journal du jeu restent inchangés.
const R=preload("res://ovni/Rapport109s.gd")
const J=preload("res://ovni/Journal109s.gd")
const F=preload("res://ovni/Fiche109p.gd")
const RACINE="user://Alina129/"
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
	if not J.entier(b.get("choix")) or not J.entier(b.get("minimum")):return {}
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

# Les incidents du dossier d’origine sont prioritaires. Une archive peut compléter
# un bilan et les faits manquants sans additionner deux fois la même occurrence.
func charger(m):
	var rapport=R.new()
	rapport.charger(m)
	var avertissements:=[]
	var contradictoire:=false
	var bilan_local=rapport.combats
	for c in bilan_local.values():
		for note in c.notes:
			if note.begins_with("Bilans divergents"):contradictoire=true
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(RACINE)):
		var noms=DirAccess.get_files_at(RACINE)
		noms.reverse()
		# Une copie d’export n’est relue que si les recouvrements existent encore.
		for nom in noms:
			if not nom.begins_with("lot-") or not nom.ends_with(".dat"):continue
			var fichier=FileAccess.open(RACINE+nom,FileAccess.READ)
			var lot=J.ouvrir_ligne(fichier.get_as_text()) if fichier and fichier.get_length()<=MAX_EXPORT else {}
			if lot.get("version")!=1 or not lot.get("lignes") is Array:
				avertissements.append("Une copie d’export illisible a été ignorée.")
				continue
			var partie=filtrer_lot(lot.lignes,bilan_local,int(m.d.nombre))
			if partie.is_empty():
				avertissements.append("Une copie d’export ne correspond plus à la sauvegarde.")
				continue
			for c in partie:
				var dest=rapport.lier(c.bilan)
				R.joindre(dest,c.faits)
	var riches:=[]
	for c in bilan_local.values():
		if not c.bilan:continue
		var path:=chemin(c.bilan)
		if not FileAccess.file_exists(path):continue
		var sauvegarde:=lire(path,empreinte(c.bilan))
		if sauvegarde.is_empty():
			avertissements.append("Archive illisible du combat %d. Bilan du jeu conservé."%c.combat)
			continue
		R.joindre(c,sauvegarde.faits.map(J.filtrer))
		for e in sauvegarde.erreurs.values():R.joindre(c,[J.filtrer(e)])
		riches.append(sauvegarde)
	assembler(m,bilan_local.values(),rapport.interruptions.size())
	for b in riches:ajouter_trace(b)
	for note in rapport.avis:
		if not note.ends_with("Total partiel.") or ids.size()!=nombre:remarques.append(note)
	remarques.append_array(avertissements)
	if contradictoire:
		conflit=true
		remarques.append("Bilans contradictoires. Autocorrection suspendue.")
	if rapport.attendus>nombre:
		remarques.append("Un autre compteur dépasse la mémoire active. Les parties supplémentaires restent séparées.")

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

# Un lot contient seulement des bilans normalisés et des événements du journal.
# Il faut trois bilans identiques et aucun désaccord avec l’historique chargé.
static func filtrer_lot(liste:Array,base:Dictionary,maximum:int)->Array:
	var liens:=0
	var vus:={}
	var donnees:=[]
	for c in liste:
		if not c is Dictionary or not J.entier(c.get("combat")):return []
		var b:=R.bilan(c.get("bilan"))
		if not b:continue
		if b.id!=c.combat or b.id>maximum or vus.has(b.id):return []
		vus[b.id]=true
		if base.has(b.id) and base[b.id].bilan:
			if base[b.id].bilan!=b:return []
			liens+=1
		var faits:=[]
		var recus:={}
		var uniques:={}
		if c.get("faits") is Array:
			for brut in c.faits:
				var e=J.filtrer(brut)
				if not e or e.ms>b.ms+2000 or recus.get(e.type,0)>=b.compte.get(e.type,0):continue
				var uid=brut.get("id","")
				if uid is String and uid!="":
					if uniques.has(uid):continue
					uniques[uid]=true
				if brut.get("index_seul",false) or brut.get("exemple_fiche",false):e.index_seul=true
				recus[e.type]=int(recus.get(e.type,0))+1
				faits.append(e)
		donnees.append({"combat":b.id,"bilan":b,"faits":faits})
	if liens<mini(3,maximum) or liens==0:return []
	return donnees

func relire_export(m,path:String)->String:
	if m.bloque or m.recuperation or conflit or m.d.nombre!=nombre:return "Vérifie la mémoire avant l’import."
	var f:=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>MAX_EXPORT:return "Fichier absent ou trop volumineux."
	var obj=JSON.parse_string(f.get_as_text())
	f.close()
	if not obj is Dictionary or obj.get("format")!="Alina-115-Tel-1" or not obj.get("memoire") is Dictionary or not obj.get("incidents") is Dictionary:return "Export Alina non reconnu."
	var liste=obj.incidents.get("combats")
	var brut=obj.memoire.get("combats")
	if not liste is Array or not brut is Array or brut.size()>16 or not J.entier(obj.memoire.get("nombre")) or obj.memoire.nombre>nombre:return "Historique invalide ou plus récent que la sauvegarde."
	var lot=filtrer_lot(liste,parties,int(obj.memoire.nombre))
	if lot.is_empty():return "Bilans en conflit, en double ou sans historique commun. Aucun ajout."
	var avant=ids.size()
	var details=traces.size()
	var contenu=J.sceller({"version":1,"lignes":lot})
	if contenu.to_utf8_buffer().size()>MAX_EXPORT:return "Export trop volumineux."
	var dossier=ProjectSettings.globalize_path(RACINE)
	if DirAccess.make_dir_recursive_absolute(dossier)!=OK:return "Stockage indisponible."
	var cible=dossier.path_join("lot-%015d-"%int(obj.memoire.nombre)+contenu.sha256_text()+".dat")
	if not FileAccess.file_exists(cible):
		var tmp=cible+".part"
		var fic=FileAccess.open(tmp,FileAccess.WRITE)
		if not fic:return "Écriture impossible."
		fic.store_string(contenu)
		fic.close()
		if FileAccess.get_sha256(tmp)!=contenu.sha256_text() or DirAccess.rename_absolute(tmp,cible)!=OK:return "Échec de vérification de la copie."
	if FileAccess.get_sha256(cible)!=contenu.sha256_text():return "Copie locale illisible. Original conservé."
	var par_id:={}
	for c in lot:par_id[c.combat]=c.bilan
	var incomplet:=false
	for b in brut:
		var r:=R.bilan(b)
		if not r or par_id.get(r.id)!=r or traces.has(r.id):continue
		var controle:Dictionary=m.d.duplicate()
		controle.combats=[b]
		if m.valide(controle) and not conserver(b):incomplet=true
	charger(m)
	return "%d bilans et %d fiches détaillées ajoutés. Compteurs inchangés."%[ids.size()-avant,traces.size()-details]+(" Stockage incomplet." if incomplet else "")
