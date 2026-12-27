extends Control

const API := "https://api.github.com/repos/peps8787/Ovni-updates/releases"
const SOURCE := "https://github.com/peps8787/Ovni-updates/releases/download/"
const MODULES := ".temple_modules"
const CONFIG := "user://ovni-depart.cfg"
var cible := ProjectSettings.globalize_path("res://").trim_suffix("/")
var prefs := ConfigFile.new()
var statut := Label.new()
var choix := CheckButton.new()
var requete := HTTPRequest.new()
var fin := false
var depart := Time.get_ticks_msec()
var erreur := ""
var nombre := 0

func _ready() -> void:
	prefs.load(CONFIG)
	var fond := ColorRect.new()
	fond.color = Color("081423")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var ligne := VBoxContainer.new()
	ligne.add_theme_constant_override("separation",24)
	centre.add_child(ligne)
	var titre := Label.new()
	titre.text = "TEMPLE   /   ASSAUT"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size",46)
	titre.modulate = Color("ffbf78")
	ligne.add_child(titre)
	statut.custom_minimum_size = Vector2(740,88)
	statut.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	statut.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	statut.add_theme_font_size_override("font_size",26)
	ligne.add_child(statut)
	choix.text = "Mise facile • vérifier maintenant"
	choix.button_pressed = false
	choix.toggled.connect(_changer)
	var jouer := Button.new()
	jouer.text = "Jouer maintenant"
	jouer.pressed.connect(_menu)
	for bouton in [choix,jouer]:
		bouton.custom_minimum_size.y = 78
		bouton.add_theme_font_size_override("font_size",28)
		ligne.add_child(bouton)
	add_child(requete)
	requete.body_size_limit = 33554432
	if not OS.has_feature("editor"):
		choix.disabled = true
		_finir("Version exportée • mises à jour disponibles dans le projet Godot")
	elif choix.button_pressed:
		_verifier()
	else:
		_finir("Mises à jour désactivées")

func _changer(oui: bool) -> void:
	prefs.set_value(cible,"auto",oui)
	if prefs.save(CONFIG) != OK:
		statut.text = "Préférence non enregistrée"
		return
	if oui:
		compteur += 1
		depart = Time.get_ticks_msec()
		_verifier()
	else:
		requete.cancel_request()
		_finir("Mises à jour désactivées")

func _menu() -> void:
	if fin:
		return
	fin = true
	requete.cancel_request()
	print("OVNI • ",statut.text)
	get_tree().change_scene_to_file("res://ui/MainMenu.tscn")

var compteur := 0
func _finir(message: String) -> void:
	compteur += 1
	var id := compteur
	statut.text = message
	await get_tree().create_timer(2.5).timeout
	if compteur == id:
		_menu()

func _telecharger(url: String) -> PackedByteArray:
	var reste := 20.0 - (Time.get_ticks_msec()-depart)/1000.0
	if reste <= 0 or fin or not choix.button_pressed:
		return []
	requete.timeout = minf(reste,7.0)
	if requete.request(url,["User-Agent: Ovni-Godot"]) != OK:
		return []
	var r = await requete.request_completed
	if r[0] != OK or r[1] != 200:
		return []
	return r[3]

func _verifier() -> void:
	statut.text = "Recherche des mises à jour…"
	var versions := []
	var page := 1
	while true:
		var brut := await _telecharger(API+"?per_page=100&page="+str(page))
		var json := JSON.new()
		if brut.is_empty() or json.parse(brut.get_string_from_utf8()) != OK or not json.data is Array:
			_finir("GitHub indisponible • lancement hors ligne")
			return
		versions.append_array(json.data)
		if json.data.size() < 100:
			break
		page += 1
	versions.sort_custom(func(a,b): return a.published_at < b.published_at)
	var paquets := []
	var vus := {}
	for v in versions:
		if v.draft or v.prerelease:
			continue
		for a in v.assets:
			var nom := str(a.name)
			if not nom.to_lower().ends_with(".zip") or nom == "05-Demarrage-Auto.zip":
				continue
			var sha := str(a.get("digest","")).trim_prefix("sha256:")
			if sha.length()!=64 or not sha.is_valid_hex_number(false) or a.size > 33554432 or not str(a.browser_download_url).begins_with(SOURCE):
				_finir("Archive refusée • " + nom)
				return
			var connu := str(prefs.get_value(cible,sha,""))
			if vus.has(sha) or not connu.is_empty():
				continue
			vus[sha] = true
			statut.text = "Téléchargement • " + nom
			var chemin := "user://ovni-" + sha + ".zip"
			if not FileAccess.file_exists(chemin) or FileAccess.get_sha256(chemin) != sha:
				var donnees := await _telecharger(a.browser_download_url)
				if donnees.is_empty() or donnees.size()!=a.size or _sha(donnees)!=sha:
					_finir("Téléchargement interrompu ou invalide • nouvel essai au prochain lancement")
					return
				var f := FileAccess.open(chemin,FileAccess.WRITE)
				if not f:
					_finir("Stockage inaccessible")
					return
				f.store_buffer(donnees)
				f.close()
			if FileAccess.get_sha256(chemin)!=sha:
				_finir("Archive incomplète")
				return
			var p := _lire_zip(chemin)
			if p.is_empty():
				_finir("Archive incompatible • "+nom)
				return
			p.sha = sha
			paquets.append(p)
	if fin or not choix.button_pressed:
		return
	_appliquer50(paquets)

func _appliquer50(paquets: Array) -> void:
	var attente := {}
	var reserves := {}
	for p in paquets:
		erreur = ""
		if not _est_installe(p.id):
			for dep in p.get("requires",[]):
				if not _est_installe(dep):
					erreur = "Prérequis en attente • " + str(dep)
					break
			var chemins := []
			for entree in p.entrees:
				var chemin := str(entree.get("path","")).trim_prefix("res://").simplify_path().to_lower()
				chemins.append(chemin)
				if entree.get("op") == "autoload": chemins.append("project.godot")
			for chemin in chemins:
				if reserves.has(chemin) and reserves[chemin] != p.id:
					erreur = "Fichier en attente • " + str(chemin)
					break
			if erreur.is_empty(): _installer(p)
			if not _est_installe(p.id):
				attente[p.id] = str(p.titre) + " • " + erreur.trim_suffix(" Aucun fichier modifié.")
				print("Mise facile • ",p.titre," • ",erreur)
				for chemin in chemins: reserves[chemin] = p.id
				continue
			nombre += 1
		attente.erase(p.id)
		for chemin in reserves.keys():
			if reserves[chemin] == p.id: reserves.erase(chemin)
		prefs.set_value(cible,p.sha,p.id)
		if prefs.save(CONFIG)==OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p.chemin))
	if not attente.is_empty():
		_finir("%d installé(s) • %d à réessayer automatiquement • %s" % [nombre,attente.size(),attente.values()[0]])
	else:
		_finir("Jeu à jour" if nombre == 0 else "%d correctif(s) installé(s) • relance le projet si nécessaire" % nombre)

func _dire(message: String, e := false) -> void:
	print(message)
	if e:
		erreur = message
func _est_installe(id: String) -> bool:
	if cible.is_empty() or id == "":
		return false
	if id in ["79c-duo-grace-64a0ed83", "82-chronos-stable-8e51aaf0", "83-chronos-brut-41cf08d2", "84-chronos-memoire-79e2bdb2", "85-lecon-0a25d801", "86-lecon-directe-a27b5331", "87-enregistrer-0fa407c9", "88-carnet-b972b55a", "89-collage-93dd08b1", "90-lecons-97839deb", "91-bases-1b9f4adc", "92-chronos-f264247d8338", "93-chronos-42d34b2ccf48", "94-chronos-a74cd5bfaf00", "95-chronos-4bf3fc527960", "96-chronos-97f31d4a1d93", "97-chronos-4302bcd5cf54", "98-chronos-d506150baaaa", "99-alina-palais-4mains"] and FileAccess.file_exists(cible.path_join(MODULES).path_join("99-direct-79-chronos-v1").path_join("journal.json")):
		return true
	return FileAccess.file_exists(cible.path_join(MODULES).path_join(id).path_join("journal.json"))

func _lire_zip(chemin: String) -> Dictionary:
	var lecteur := ZIPReader.new()
	if lecteur.open(chemin) != OK:
		return {}
	var noms := lecteur.get_files()
	var manifeste := ""
	for nom in noms:
		if nom.get_file() == "manifest.json":
			manifeste = nom
			break
	if manifeste == "":
		lecteur.close()
		return {}
	var brut: Variant = JSON.parse_string(lecteur.read_file(manifeste).get_string_from_utf8())
	var titre := chemin.get_file().get_basename()
	var resume := ""
	var id := titre
	var entrees: Array = []
	if brut is Array:
		for item in brut:
			if not item is Dictionary or not item.has("path") or not item.has("new"):
				lecteur.close()
				return {}
			var copie: Dictionary = item.duplicate(true)
			copie["op"] = "legacy"
			if not _attacher_payload(lecteur, noms, copie):
				lecteur.close()
				return {}
			entrees.append(copie)
		resume = "Archive historique : remplace des scripts entiers, seulement si l'empreinte actuelle correspond."
	elif brut is Dictionary:
		id = str(brut.get("id", id))
		titre = str(brut.get("title", titre))
		resume = str(brut.get("summary", ""))
		var liste: Variant = brut.get("entries", [])
		if not liste is Array:
			lecteur.close()
			return {}
		for item in liste:
			if not item is Dictionary or not item.has("op"):
				lecteur.close()
				return {}
			var copie: Dictionary = item.duplicate(true)
			var op := str(copie["op"])
			if op == "write" or op == "legacy":
				if not _attacher_payload(lecteur, noms, copie):
					lecteur.close()
					return {}
			entrees.append(copie)
	else:
		lecteur.close()
		return {}
	lecteur.close()
	if not id.is_valid_filename() or entrees.is_empty() or id.contains("..") or id.contains("/") or id.contains("\\"):
		return {}
	var requis: Variant = brut.get("requires",[]) if brut is Dictionary else []
	if not requis is Array:
		return {}
	for dep in requis:
		if not dep is String or not dep.is_valid_filename() or dep.contains(".."):
			return {}
	return {"requires": requis, "id": id, "titre": titre, "resume": resume, "fichier": chemin.get_file(), "chemin": chemin, "entrees": entrees}

func _attacher_payload(lecteur: ZIPReader, noms: PackedStringArray, entree: Dictionary) -> bool:
	var rel := str(entree.get("path", "")).replace("\\", "/")
	if rel.is_empty() or rel.begins_with("/") or rel.contains("..") or rel.contains(":"):
		return false
	var payload := ""
	for nom in noms:
		if nom.ends_with(rel + ".bin") or nom == "payloads/" + rel or nom.ends_with("/" + rel):
			payload = nom
			break
	if payload == "":
		return false
	var octets: PackedByteArray = lecteur.read_file(payload)
	if octets.is_empty() or _sha(octets) != str(entree.get("sha256", entree.get("new", ""))):
		return false
	entree["path"] = rel
	entree["octets"] = octets
	return true

func _sha(octets: PackedByteArray) -> String:
	var contexte := HashingContext.new()
	if contexte.start(HashingContext.HASH_SHA256) != OK:
		return ""
	if contexte.update(octets) != OK:
		return ""
	return contexte.finish().hex_encode()

func _installer(paquet: Dictionary) -> void:
	if cible.is_empty():
		_dire("Choisis d'abord le dossier du jeu.", true)
		return
	if _est_installe(str(paquet["id"])):
		_dire("Cette case est déjà installée. Désinstalle-la avant de la reposer.")
		return
	var fichiers := {}
	var autoloads: Array[String] = []
	for entree in paquet["entrees"]:
		var op := str(entree.get("op", "legacy"))
		if not _sur(str(entree.get("path", "")).trim_prefix("res://") if op == "autoload" else str(entree.get("path", ""))):
			_dire("Chemin refusé.", true)
			return
		if op == "autoload":
			var nom := str(entree.get("name", ""))
			var script_path := str(entree.get("path", ""))
			if nom == "" or not script_path.begins_with("res://") or script_path.contains(".."):
				_dire("Autoload invalide. Aucun fichier modifié.", true)
				return
			autoloads.append(nom + "\t" + script_path)
			continue
		if op == "anchor":
			var ancre := str(entree.get("anchor", ""))
			var remplacement := str(entree.get("replacement", ""))
			if ancre == "" or remplacement == "" or ancre == remplacement:
				_dire("Correctif vide. Aucun fichier modifié.", true)
				return
			var trouve := _trouver_script(str(entree.get("path", "")), ancre, remplacement)
			if trouve.begins_with("AMBIGU"):
				_dire("Plusieurs scripts contiennent le même passage : " + trouve.trim_prefix("AMBIGU"), true)
				return
			if trouve == "":
				_dire("Passage introuvable, installation annulée : " + str(entree.get("path", "")) + ". Aucun fichier modifié.", true)
				return
			if not fichiers.has(trouve):
				fichiers[trouve] = {"rel": _relatif(trouve), "abs": trouve, "existed": true, "texte": FileAccess.get_file_as_string(trouve).replace("\r\n", "\n")}
			if str(fichiers[trouve]["texte"]).contains(remplacement):
				continue
			if str(fichiers[trouve]["texte"]).count(ancre) != 1:
				_dire("Ancrage ambigu dans " + trouve + ". Aucun fichier modifié.", true)
				return
			fichiers[trouve]["texte"] = str(fichiers[trouve]["texte"]).replace(ancre, remplacement)
		elif op == "write":
			var rel := str(entree["path"])
			var fichier_cible := cible.path_join(rel)
			if FileAccess.file_exists(fichier_cible):
				_dire("Le script existe déjà, case annulée pour ne rien écraser : " + rel, true)
				return
			fichiers[fichier_cible] = {"rel": rel, "abs": fichier_cible, "existed": false, "octets": entree["octets"]}
		elif op == "legacy":
			var rel_legacy := str(entree["path"])
			var abs_legacy := cible.path_join(rel_legacy)
			var existe := FileAccess.file_exists(abs_legacy)
			var actuel := FileAccess.get_sha256(abs_legacy) if existe else ""
			if actuel == str(entree["new"]):
				continue
			var normalise := ""
			if existe and str(entree.get("normalized", "")) != "":
				normalise = FileAccess.get_file_as_string(abs_legacy).replace("\r\n", "\n").sha256_text()
			if actuel != str(entree.get("old", "")) and (normalise.is_empty() or normalise != str(entree.get("normalized", ""))):
				_dire("Version incompatible pour " + rel_legacy + ". Aucun fichier modifié. Empreinte actuelle : " + actuel, true)
				return
			fichiers[abs_legacy] = {"rel": rel_legacy, "abs": abs_legacy, "existed": existe, "octets": entree["octets"]}
		else:
			_dire("Opération inconnue : " + op, true)
			return
	var plan: Array[Dictionary] = []
	for cle in fichiers:
		var item: Dictionary = fichiers[cle]
		if item.has("texte") and FileAccess.file_exists(str(item["abs"])) and item["texte"] == FileAccess.get_file_as_string(str(item["abs"])).replace("\r\n", "\n"):
			continue
		plan.append(item)
	if plan.is_empty() and autoloads.is_empty():
		_dire("Cette mise à jour est déjà en place.")
		return
	var sauvegarde := cible.path_join(MODULES).path_join(str(paquet["id"]))
	if DirAccess.dir_exists_absolute(sauvegarde):
		_dire("Un dossier de sauvegarde existe déjà pour cette case. Désinstalle-la d'abord.", true)
		return
	if DirAccess.make_dir_recursive_absolute(sauvegarde) != OK:
		_dire("Sauvegarde impossible. Aucun fichier modifié.", true)
		return
	var faits: Array[Dictionary] = []
	var lignes_journal: Array[Dictionary] = []
	for item in plan:
		if item["existed"]:
			var copie := sauvegarde.path_join(str(item["rel"]))
			if DirAccess.make_dir_recursive_absolute(copie.get_base_dir()) != OK or DirAccess.copy_absolute(str(item["abs"]), copie) != OK:
				_retour(faits, sauvegarde)
				_dire("Sauvegarde impossible : " + str(item["rel"]) + ". Retour arrière.", true)
				return
		var temp := str(item["abs"]) + ".temple_tmp"
		if DirAccess.make_dir_recursive_absolute(str(item["abs"]).get_base_dir()) != OK:
			_retour(faits, sauvegarde)
			_dire("Dossier impossible à créer. Retour arrière.", true)
			return
		var sortie := FileAccess.open(temp, FileAccess.WRITE)
		if sortie == null:
			_retour(faits, sauvegarde)
			_dire("Écriture impossible. Retour arrière.", true)
			return
		if item.has("texte"):
			sortie.store_string(str(item["texte"]))
		else:
			sortie.store_buffer(item["octets"])
		sortie.close()
		if DirAccess.rename_absolute(temp, str(item["abs"])) != OK:
			DirAccess.remove_absolute(temp)
			_retour(faits, sauvegarde)
			_dire("Remplacement impossible : " + str(item["rel"]) + ". Retour arrière.", true)
			return
		faits.append(item)
		lignes_journal.append({"path": item["rel"], "existed": item["existed"], "after_sha": FileAccess.get_sha256(str(item["abs"]))})
	if not _ecrire_autoloads(autoloads, true):
		_retour(faits, sauvegarde)
		_dire("project.godot illisible. Retour arrière.", true)
		return
	var note := {"id": paquet["id"], "files": lignes_journal, "autoloads": autoloads}
	var fichier := FileAccess.open(sauvegarde.path_join("journal.json"), FileAccess.WRITE)
	if fichier == null:
		_ecrire_autoloads(autoloads, false)
		_retour(faits, sauvegarde)
		_dire("Journal impossible. Retour arrière.", true)
		return
	fichier.store_string(JSON.stringify(note, "\t"))
	fichier.close()
func _retour(faits: Array[Dictionary], sauvegarde: String) -> void:
	for item in faits:
		var dest := str(item["abs"])
		if item["existed"]:
			DirAccess.copy_absolute(sauvegarde.path_join(str(item["rel"])), dest)
		else:
			DirAccess.remove_absolute(dest)
	_effacer_dossier(sauvegarde)

func _ecrire_autoloads(lignes: Array, ajouter: bool) -> bool:
	if lignes.is_empty():
		return true
	var projet := cible.path_join("project.godot")
	var texte := FileAccess.get_file_as_string(projet).replace("\r\n", "\n")
	if texte == "":
		return false
	for brute in lignes:
		var parts := str(brute).split("\t")
		if parts.size() != 2:
			return false
		var ligne := parts[0] + "=\"*" + parts[1] + "\""
		if ajouter:
			if texte.contains(ligne):
				continue
			if texte.contains("[autoload]"):
				texte = texte.replace("[autoload]\n", "[autoload]\n" + ligne + "\n")
			else:
				if not texte.ends_with("\n"):
					texte += "\n"
				texte += "\n[autoload]\n" + ligne + "\n"
		else:
			var gardes: PackedStringArray = []
			for morceau in texte.split("\n"):
				if morceau.strip_edges() == ligne:
					continue
				gardes.append(morceau)
			texte = "\n".join(gardes)
			if not texte.ends_with("\n"):
				texte += "\n"
	var temp := projet + ".temple_tmp"
	var sortie := FileAccess.open(temp, FileAccess.WRITE)
	if sortie == null:
		return false
	sortie.store_string(texte)
	sortie.close()
	return DirAccess.rename_absolute(temp, projet) == OK

func _trouver_script(rel: String, ancre: String, remplacement: String) -> String:
	var direct := cible.path_join(rel)
	if FileAccess.file_exists(direct):
		var texte := FileAccess.get_file_as_string(direct).replace("\r\n", "\n")
		if texte.contains(ancre) or texte.contains(remplacement):
			return direct
	return ""
func _relatif(absolu: String) -> String:
	var base := cible.rstrip("/").rstrip("\\")
	var chemin := absolu.replace("\\", "/")
	var depart := base.replace("\\", "/")
	if chemin.begins_with(depart + "/"):
		return chemin.substr(depart.length() + 1)
	return chemin.get_file()

func _effacer_dossier(chemin: String) -> void:
	var dir := DirAccess.open(chemin)
	if dir == null:
		return
	var noms: Array[String] = []
	dir.list_dir_begin()
	var nom := dir.get_next()
	while nom != "":
		if nom != "." and nom != "..":
			noms.append(nom)
		nom = dir.get_next()
	dir.list_dir_end()
	for element in noms:
		var sous := chemin.path_join(element)
		if DirAccess.dir_exists_absolute(sous):
			_effacer_dossier(sous)
		else:
			DirAccess.remove_absolute(sous)
	DirAccess.remove_absolute(chemin)

func _sur(rel: String) -> bool:
	if rel.is_empty() or rel.contains(":") or rel.contains("\\") or rel.begins_with("."):
		return false
	var base := cible
	for part in rel.split("/"):
		if not part.is_valid_filename() or part in [".", ".."]:
			return false
		var d := DirAccess.open(base)
		if d and d.is_link(part):
			return false
		base = base.path_join(part)
	return true

