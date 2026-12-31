extends SceneTree
func _initialize():run.call_deferred()
func run():
	await process_frame
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 12:await physics_frame
	var j=current_scene
	var op=j.manual
	j.set_physics_process(false)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	# Sur profil temporaire, isoler la séquence du hangar et simuler les pertes.
	op.entered=true
	op.gagne123g=true
	op.renforts130k.terminee=true
	j.walker.position=Vector3(30,5.75,-23)
	for i in 200:
		if op.flux.avancer(j.walker.position,.1):break
	assert(op.flux.ia_active)
	var siege=op.siege93
	siege.tick(.1)
	var groupe:Array=siege.zones.Hangar[0]
	assert(groupe.size()==36 and siege.reserve130l==48)
	for u in j.guards+op.units:
		if not u.allied:u.health=0.
	op.mission_step(.1)
	assert(not op.finished and not op.securise121k())
	for i in 6:
		siege.tick(2.3)
		print("VAGUE ",i+1," EFFECTIF ",groupe.size()," RESERVE ",siege.reserve130l)
		assert(groupe.size()==36+8*(i+1) and not op.securise121k())
		for u in groupe.slice(-8):
			assert(u.has_meta("fond130l") and op.zone121k(u.position))
			u.tick(.05)
			u.health=0.
		op.mission_step(.1)
		assert(op.finished==(i==5))
	assert(op.won and siege.reserve130l==0)
	print("VICTOIRE OK")
	quit()
