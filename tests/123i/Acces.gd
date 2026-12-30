extends SceneTree
func _initialize():Engine.physics_ticks_per_second=30;run.call_deferred()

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
	var vols=get_nodes_in_group("rear_transports")
	assert(vols.size()==2)
	var jet=j.pilot.cabine123e
	if mode=="Test188Bis":
		assert(j.scene_file_path=="res://v188bis/Parvis.tscn" and not op.original123i and op.fuel==4.)
		assert(jet.get_script().resource_path=="res://renfort123/Jet123e.gd")
		for s in vols:
			assert(not s.equipe123.has_method("vol") and is_equal_approx(s.equipe123.coque.scale.x,1.22))
		print("VALIDÉ BIS • commandes et transports historiques")
		d.fin()
		quit()
		return
	j.set_physics_process(false)
	var w=j.walker
	for s in vols:
		s.set_physics_process(false)
		s._physics_process(8.6)
	await physics_frame
	await physics_frame
	for s in vols:
		var n=s.equipe123.coque
		for locale in [Vector3.ZERO,Vector3(3.,0.,1.5),Vector3(-3.,0.,-1.5),Vector3(.1,0.,4.),Vector3(-.2,0.,-4.)]:
			jet.libre()
			w.position=n.to_global(locale)
			w.position.y=s.landing.y
			j.player_height=0.
			j.jet_on=false
			j.refresh_view()
			j.camera.look_at(n.global_position+Vector3.RIGHT*.02)
			op.use("Jet")
			for i in 150:
				j.pilot.move(j,Vector2.ZERO,1./30.)
				if jet.dedans or (jet.verrou and jet.etape==0):break
			print("ACCÈS ",n.name," ",locale," ",jet.dedans," ",op.note)
			assert(jet.dedans and jet.nav==n and w.test_move(w.global_transform,Vector3.DOWN*.2))
		# La capsule est protégée par la cloison du fond et le plafond.
		assert(w.test_move(w.global_transform,n.global_basis.z*3.))
		assert(w.test_move(w.global_transform,Vector3.UP*4.))
		# Vérifier la rétention, même une fois la soute vide.
		for p in s.passengers:p.unit.take_damage(9999.,-1,"Blaster")
		for i in 240:s._physics_process(.05)
		assert(s.passengers.is_empty() and not s.has_meta("depart123g") and jet.dedans)
		op.use("Jet")
		for i in 30:
			j.pilot.move(j,Vector2.ZERO,.04)
			if not jet.dedans:break
		s._physics_process(.05)
		assert(s.has_meta("depart123g") and not jet.dedans and j.jet_on)
		print("ATTENTE ET DÉPART ",n.name)
	for i in 250:j.pilot.move(j,Vector2.ZERO,.04)
	print("VOL LIBRE ",j.player_height)
	assert(j.player_height>8.)
	d.fin()
	print("VALIDÉ ACCÈS")
	quit()
