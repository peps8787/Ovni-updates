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
	var version=OS.get_environment("VERSION_BANC")
	assert(titre=="CHRONOS   /   "+(version if version in ["138","139","140","140a"] else "137b"))
	for service in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(root.get_node(service).controle().is_empty())
	assert(e.programmes.size()==3 and e.autorise())
	print("GALERIE ",a.vue_s," ",e.acces)
	assert(e.acces.is_visible_in_tree() and e.acces.get_parent()==a.vue_s.get_child(0))
	e.acces.pressed.emit()
	var panneau=e.panneau
	e.maintenant=7.
	for i in 16:
		e.reserve=0.
		e._process(.26)
	assert(e.corps.jours>=1)
	print(e.corps.carnet[0])
	for nom in ["Ahsoka","B2","212"]:
		panneau.boutons[nom].pressed.emit()
		for i in 6:await process_frame
		if nom=="Ahsoka":
			panneau.modele.garde=1.
			panneau.temps=4.4
			for i in 2:await process_frame
		assert(is_instance_valid(panneau.modele) and panneau.source and "Au Temple" in panneau.texte.text)
		print("APERÇU ",nom," ",panneau.titre.text," ",panneau.size)
		if nom=="Ahsoka":
			panneau.bouton_pose.pressed.emit()
			for i in 3:await process_frame
			assert(panneau.origine)
			panneau.bouton_zoom.pressed.emit()
			panneau.yaw=.32
			panneau.modele.rotation.y=.32
			for i in 3:await process_frame
			panneau.bouton_pose.pressed.emit()
			assert(not panneau.origine)
			panneau.bouton_zoom.pressed.emit()
			for page in ["École","Code","Os"]:
				panneau.ouvrir_etude(page)
				if page=="École":panneau.temps=1.38
				for i in 4:await process_frame
				print(page," ",panneau.texte.text.left(125))
			panneau.filtrer("")
			assert(panneau.choix_os.size()==1047)
			for os in panneau.choix_os:
				assert(panneau.modele.idx.has(os))
				panneau.avancer_os(1)
				panneau.modele.poser(os,Quaternion(Vector3.RIGHT,.045))
			panneau.journal(false)
			panneau.tourner()
			panneau.rejouer()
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
