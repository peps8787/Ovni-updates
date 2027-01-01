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
	var titre=d.bouton114.get_parent().get_child(0).text
	print(titre)
	assert(titre=="CHRONOS   /   137b")
	for service in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(root.get_node(service).controle().is_empty())
	assert(e.programmes.size()==3 and e.autorise())
	print("GALERIE ",a.vue_s," ",e.acces)
	assert(e.acces.is_visible_in_tree() and e.acces.get_parent()==a.vue_s.get_child(0))
	e.acces.pressed.emit()
	var panneau=e.panneau
	assert(e.charger_gestes(JSON.parse_string(FileAccess.get_file_as_string("/workspace/scratch/visual/mouvement.json"))))
	panneau.bouton_gestes.pressed.emit()
	panneau.set_process(false)
	panneau.modele.garde=1.
	for i in 9:
		panneau.temps=2.7*.78*i/8.
		panneau._process(0.)
		await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.save_png("/workspace/scratch/visual/frame%d.png"%i)
	print("VISUEL_OK")
	quit()
