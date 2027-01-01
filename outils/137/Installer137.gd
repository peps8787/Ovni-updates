extends "res://ovni/Depart.gd"
# Scène facultative, hors du correctif diffusé par Mise facile.
const SOMME="__SHA256__"
const ARCHIVE="res://Installation137/137-Tactiques-Alina.zip"
var installer=Button.new()

func _ready() -> void:
	# Le lanceur crée ces deux nœuds, même sans téléchargement.
	choix.hide()
	add_child(choix)
	add_child(requete)
	var fond=ColorRect.new()
	fond.color=Color("081423")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var centre=CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var ligne=VBoxContainer.new()
	ligne.add_theme_constant_override("separation",24)
	centre.add_child(ligne)
	var titre=Label.new()
	titre.text="CHRONOS   /   137"
	titre.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size",42)
	titre.modulate=Color("ffbf78")
	ligne.add_child(titre)
	statut.custom_minimum_size=Vector2(780,100)
	statut.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	statut.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	statut.add_theme_font_size_override("font_size",25)
	ligne.add_child(statut)
	installer.custom_minimum_size.y=74
	installer.text="Installer la 137 sur ce projet"
	installer.add_theme_font_size_override("font_size",24)
	installer.pressed.connect(appliquer)
	ligne.add_child(installer)
	if verifier():
		statut.text="Tactiques d’Alina pour Ahsoka, B2 et 212\nLe lanceur sauvegardera les cinq scripts avant leur remplacement."

func verifier():
	installer.disabled=true
	if not OS.has_feature("editor"):
		statut.text="Lance cette scène dans l’éditeur Godot du projet."
		return {}
	if not FileAccess.file_exists(ARCHIVE) or FileAccess.get_sha256(ARCHIVE)!=SOMME:
		statut.text="Archive 137 absente ou modifiée. Extrais le dossier Installation137 en entier."
		return {}
	var paquet=_lire_zip(ARCHIVE)
	if not paquet:
		statut.text="Archive de mise à jour illisible."
		return {}
	if _est_installe(paquet.id):
		statut.text="137 déjà installée. Rouvre le projet sans enregistrer les anciens scripts."
		return {}
	for dep in paquet.requires:
		if not _est_installe(dep):
			statut.text="Installe d’abord la 136c avec Mise facile, puis rouvre le projet."
			return {}
	installer.disabled=false
	return paquet

func appliquer():
	var paquet=verifier()
	if not paquet:return
	installer.disabled=true
	_installer(paquet)
	if _est_installe(paquet.id):
		statut.text="137 installée. Arrête la scène puis rouvre le projet sans enregistrer les anciens scripts."
	else:
		statut.text=erreur if erreur else "Installation non confirmée. Vérifie le journal de Godot."
