extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	var bouton=current_scene.find_child(mode,true,false)
	assert(bouton)
	bouton.pressed.emit()
	for i in 16:await physics_frame
	var j=current_scene
	var op=j.manual
	var h=op.hud
	print("MODE ",mode," ",j.scene_file_path," ",h.get_script().resource_path)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 6:await physics_frame
	var auto=root.get_node("AnalyseCombat123m")
	var a=d.atelier109
	print("Suivi ", get_meta("operation")," IA ",d.presence70()," tour ",op.tour," visite ",op.visite92)
	for i in 55:await physics_frame
	assert(not auto.bilans and not auto.tache)
	if op.get("choix22"):op.decider22(true)
	op.end(false)
	for i in 10:await process_frame
	print("BILANS ",auto.bilans," OBS ",a.memoire.d.nombre)
	assert(op.finished)
	assert(auto.bilans.filter(func(b):return b.type=="partie").size()==1)
	assert(auto.bilans.filter(func(b):return b.type=="alina").size()==a.memoire.d.nombre)
	assert(d.integre())
	print("OK partie ",mode)
	d.stop()
	quit()
