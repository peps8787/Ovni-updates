extends Label
# Lancer cette scène une seule fois depuis l’éditeur Godot d’Ovni.
func _ready():
	text="Ahsoka et Alina • Vérification du projet…"
	await get_tree().process_frame
	if not OS.has_feature("editor") or not FileAccess.file_exists("res://ovni/Depart.gd"):
		text="Ouvre cette scène depuis le projet Ovni 132a dans l’éditeur Godot."
		return
	var lanceur=load("res://ovni/Depart.gd").new()
	var chemin=get_script().resource_path.get_base_dir().path_join("Ahsoka.pak")
	var paquet=lanceur._lire_zip(chemin)
	if paquet.is_empty() or not paquet.id.begins_with("133-ahsoka-"):
		text="Fichier Ahsoka.pak incomplet. Extrais à nouveau le dossier."
	elif lanceur._est_installe(paquet.id):
		text="Ahsoka est déjà installée."
	elif not lanceur._est_installe(paquet.requires[0]):
		text="Installe d’abord la version 132a avec Mise facile, puis relance cette scène."
	else:
		lanceur._installer(paquet)
		if lanceur._est_installe(paquet.id):
			text="Ahsoka est installée.\nFerme puis rouvre Ovni sans enregistrer les anciens scripts.\nDans le Temple, active Alina en Libre ou Menaces."
		else:text="Installation interrompue.\n"+lanceur.erreur
	print(text)
	for node in [lanceur.choix,lanceur.statut,lanceur.requete,lanceur]:node.free()
