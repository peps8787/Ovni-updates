extends "res://ovni/Depart.gd"
# Lancement local explicite par F6. Aucun appel réseau.
const PAQUET123="res://123-Equipage.zip"
const SHA123="__SHA123__"
const ID123="__ID123__"

func _ready() -> void:
	var fond=ColorRect.new()
	fond.color=Color("081525")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var centre=CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var ligne=VBoxContainer.new()
	ligne.add_theme_constant_override("separation",30)
	centre.add_child(ligne)
	var titre=Label.new()
	titre.text="TEMPLE    /    NAVETTES   123"
	titre.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_color_override("font_color",Color("67e7d0"))
	titre.add_theme_font_size_override("font_size",37)
	ligne.add_child(titre)
	statut.custom_minimum_size=Vector2(940,172)
	statut.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	statut.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	statut.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	statut.add_theme_font_size_override("font_size",25)
	statut.text="Vérification de la mise à jour locale…"
	ligne.add_child(statut)
	add_child(choix)
	choix.hide()
	add_child(requete)
	await get_tree().process_frame
	await get_tree().process_frame
	var bilan=installation123()
	statut.text=bilan
	print(bilan)
	if OS.get_cmdline_user_args().has("--test123"):get_tree().quit(0 if _est_installe(ID123) else 1)

func installation123()->String:
	if _est_installe(ID123):return "123 déjà installée. Ferme cette scène et relance le projet."
	if not FileAccess.file_exists(PAQUET123):return "Place 123-Equipage.zip à côté de project.godot, puis relance cette scène."
	if FileAccess.get_sha256(PAQUET123)!=SHA123:return "Archive incomplète ou différente. Aucun changement."
	var paquet:=_lire_zip(PAQUET123)
	if paquet.is_empty() or paquet.id!=ID123:return "Archive illisible. Aucun changement."
	for requis in paquet.requires:
		if not _est_installe(requis):return "Il manque la 121s. Lance Mise facile, puis réessaie."
	_installer(paquet)
	if not _est_installe(ID123):return "Installation interrompue. "+erreur
	return "123 installée. Ferme et rouvre le projet sans enregistrer les anciens scripts.\nLance une bataille pour retrouver les équipages."
