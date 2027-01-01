extends Label
# Depuis l’éditeur Godot du jeu, exécuter la scène avec F6.
func _ready():
	text="Vérification d’Ovni 136a…"
	await get_tree().process_frame
	if not OS.has_feature("editor") or not FileAccess.file_exists("res://ovni/Depart.gd"):
		text="Ouvre cette scène dans l’éditeur Godot du projet Ovni."
		return
	var chemin=get_script().resource_path.get_base_dir().path_join("Gestes.pak")
	if FileAccess.get_sha256(chemin)!="__EMPREINTE__":
		text="Archive absente ou modifiée. Extrais à nouveau le dossier complet."
		return
	var lanceur=load("res://ovni/Depart.gd").new()
	var paquet=lanceur._lire_zip(chemin)
	if paquet.is_empty():text="Paquet illisible."
	elif lanceur._est_installe(paquet.id):text="La version 137 est déjà installée."
	elif not lanceur._est_installe(paquet.requires[0]):
		text="Installe d’abord la version 136a avec Mise facile. Ferme et rouvre le projet, puis relance cette scène."
	else:
		lanceur._installer(paquet)
		if lanceur._est_installe(paquet.id):
			text="Version 137 installée.\nFerme et rouvre Ovni sans enregistrer les anciens scripts.\nMes compagnons → Ahsoka • Auto → École"
		else:text="Installation interrompue.\n"+lanceur.erreur
	print(text)
	for objet in [lanceur.choix,lanceur.statut,lanceur.requete,lanceur]:objet.free()
