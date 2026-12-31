extends SceneTree
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux") or FileAccess.file_exists("user://alina109.dat"):
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	for i in 36:await process_frame
	var s=root.get_node("ExamenLibre127")
	assert(s.g.get("studio131") and s.autorise())
	s.ouvrir()
	assert(s.vue.visible and s.vue.lancer131.text=="Créer de zéro")
	s.vue.section(1)
	s.vue.changer131()
	assert(not s.g.studio131.actif)
	s.vue.changer131()
	assert(s.g.studio131.actif)
	s.vue.lancer131.pressed.emit()
	assert(not s.req)
	s.vue.locale130k()
	assert(s.g.active.fini)
	s.vue.fermer()
	for i in 8:await process_frame
	assert(d.verifier68())
	d.urgence()
	for i in 30:await process_frame
	assert(not s.autorise() and not is_instance_valid(s.req))
	print("MENU_OK • Guardian • ON / OFF • carte locale • arrêt")
	d.fin()
	quit()
