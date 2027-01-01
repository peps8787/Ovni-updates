extends SceneTree
# Uniquement sur une copie de la 136c avec le dossier Installation137 extrait.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var scene=load("res://Installation137/Installer137.tscn")
	var lanceur=scene.instantiate()
	root.add_child(lanceur)
	if "refus" in OS.get_cmdline_user_args():
		assert(lanceur.installer.disabled)
		print("REFUS_OK ",lanceur.statut.text)
		quit()
		return
	assert(not lanceur.installer.disabled,lanceur.statut.text)
	lanceur.installer.pressed.emit()
	assert("137 installée" in lanceur.statut.text,lanceur.statut.text)
	lanceur.free()
	lanceur=scene.instantiate()
	root.add_child(lanceur)
	assert(lanceur.installer.disabled and "déjà installée" in lanceur.statut.text)
	print("INSTALLATION_LOCALE_OK")
	quit()
