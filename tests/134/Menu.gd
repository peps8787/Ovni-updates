extends SceneTree
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	for i in 35:await process_frame
	var a=d.atelier109
	d.ouvrir109()
	a.duo117.ouvrir()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 20:await process_frame
	assert(e.programmes.size()==3 and e.autorise())
	print("GALERIE ",a.vue_s," ",e.acces)
	assert(e.acces.is_visible_in_tree() and e.acces.get_parent()==a.vue_s.get_child(0))
	e.acces.pressed.emit()
	var panneau=e.panneau
	for nom in ["Ahsoka","B2","212"]:
		panneau.boutons[nom].pressed.emit()
		for i in 6:await process_frame
		assert(is_instance_valid(panneau.modele) and panneau.source and "Au Temple" in panneau.texte.text)
		print("APERÇU ",nom," ",panneau.titre.text," ",panneau.size)
		if DisplayServer.get_name()!="headless" and OS.has_environment("PHOTOS"):
			root.get_texture().get_image().save_png(OS.get_environment("PHOTOS").path_join("Labo"+nom+".png"))
	panneau.pause.pressed.emit()
	assert(not e.actif and not e.code("B2"))
	panneau.pause.pressed.emit()
	assert(e.actif and e.code("Ahsoka"))
	var avant=e.programmes.duplicate(true)
	assert(not e.evaluer("Ahsoka",{"pas":9999},"refus"))
	assert(e.programmes==avant)
	panneau.fermer()
	await process_frame
	assert(e.acces.is_visible_in_tree())
	e.sauver()
	var test=preload("res://auto134/Ecole.gd").new()
	test.charger()
	assert(not test.verrou and test.programmes.size()==3)
	test.free()
	d.stop()
	assert(not e.autorise())
	print("MENU_OK")
	quit()
