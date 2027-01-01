extends SceneTree
func _initialize():run.call_deferred()

func vol(j,v,dt:float):
	if v.has_meta("vol126"):
		var f=j.manual.battle.flotte126h
		f.t+=dt
		f.equipage(v,dt)
	else:v._physics_process(dt)
	j.actions.age+=dt

func trajet(j,v,point:Vector3,dt:float):
	var jet=j.pilot.cabine123e
	var n=v.equipe123.coque
	j.walker.position=point
	j.player_height=0.
	j.camera.position=point+Vector3.UP*1.68
	j.camera.look_at(n.global_position+Vector3.UP)
	j.jet_on=true
	jet.demander()
	for i in ceili(10./dt):
		vol(j,v,dt)
		j.pilot.move(j,Vector2.ZERO,dt)
		if jet.dedans or not jet.etape:break
	print("MOBILE ",n.name," ",jet.etape," ",jet.nav==n," ",jet.duree," ",j.walker.position)
	assert(jet.dedans and jet.nav==n)
	for i in 12:
		vol(j,v,dt)
		j.pilot.move(j,Vector2.ZERO,dt)
		assert(jet.dedans and n.to_local(j.walker.position).distance_to(jet.place)<.01)
	j.jet_on=true
	for i in 60:
		vol(j,v,dt)
		j.pilot.move(j,Vector2.ZERO,dt)
		if not jet.dedans:break
	assert(not jet.dedans and jet.nav==null)
	j.jet_on=false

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
	var navs=get_nodes_in_group("rear_transports")
	trajet(j,navs[0],Vector3(0.,-10.8,107.),.033)
	for i in 185:vol(j,navs[1],.05)
	print("OCCUPANTS ",navs[1].passengers.size())
	trajet(j,navs[1],Vector3(0.,-10.8,94.),.066)
	if op.original123i:
		j.walker.position=Vector3(0.,-9.,75.)
		var f=op.battle.flotte126h
		f.installer(op)
		assert(f.monte and f.appui.passengers.size()==4 and f.sortie.passengers.size()==12)
		trajet(j,f.sortie,Vector3(-5.,-3.24,58.),.05)
		trajet(j,f.appui,Vector3(5.,-8.,72.),.05)
		for p in f.appui.passengers:p.unit.health=0.
		for p in f.sortie.passengers:p.unit.health=0.
		for i in 36:
			f.t+=.05
			for v in [f.appui,f.sortie]:
				f.equipage(v,.05)
				v._physics_process(.05)
		print("EXTRACTION ",f.appui.has_meta("depart123g")," ",f.sortie.has_meta("vol126"))
		assert(f.appui.has_meta("depart123g") and f.sortie.has_meta("vol126") and not f.sortie.has_meta("depart123g"))
	print("MOUVEMENTS_OK ",mode)
	quit()
