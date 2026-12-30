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
	# Les navettes sont déjà accessibles avant le signal du combat.
	var vols=get_nodes_in_group("rear_transports")
	assert(vols.size()==2 and not j.battle_deployed and h.buttons.has("Jet"))
	var jet=j.pilot.cabine123e
	var s=vols[int(OS.get_cmdline_user_args()[1])]
	var n=s.equipe123.coque
	var w=j.walker
	j.camera.look_at(n.global_position)
	j.yaw=j.camera.rotation.y
	j.camera_pitch=j.camera.rotation.x
	h.press(222,h.buttons["Jet"].get_center())
	var origin=w.get_instance_id()
	var att=-1.
	var part=false
	var retour=false
	var depart=Vector3.ZERO
	var vitesse_min=12.
	for i in 510:
		j.pro_hp=100.
		await physics_frame
		vitesse_min=minf(vitesse_min,op.fuel)
		if i%45==0:print("T ",snappedf(s.elapsed,.01)," ",jet.etape," local ",n.to_local(w.position)," note ",op.note," fuel ",op.fuel)
		if jet.dedans and att<0.:
			print("ATTERRISSAGE ",jet.duree," s • avant le départ ",not j.battle_deployed," ",n.name)
			assert(jet.nav==n and w.get_instance_id()==origin and not j.battle_deployed and jet.duree<4.)
			att=op.elapsed
			depart=jet.place
		if att>=0. and jet.dedans:
			assert(j.camera.current and not j.actions.spectator and w.get_instance_id()==origin)
			if not part:assert(absf(n.to_local(w.position).y)<.005 and w.test_move(w.global_transform,Vector3.DOWN*.2))
			if op.elapsed-att<.52:
				var dir=n.global_basis.x.normalized().rotated(Vector3.UP,-j.yaw)*-jet.cote
				j.move_axis=Vector2(dir.x,dir.z)
			else:j.move_axis=Vector2.ZERO
			if s.elapsed>3. and not part:
				assert(depart.distance_to(jet.place)>1. and j.battle_deployed and get_nodes_in_group("rear_transports").size()==2)
				h.press(333,h.buttons["Jet"].get_center())
				part=true
			elif retour:
				print("RETOUR À BORD ",n.name," ",n.to_local(w.position)," carburant minimum ",vitesse_min)
				assert(jet.nav==n and vitesse_min<11. and vitesse_min>0. and not j.jet_on)
				break
		if part and not jet.dedans and not retour:
			print("DÉCOLLAGE ",n.to_local(w.position)," jet ",j.jet_on)
			assert(j.jet_on and absf(n.to_local(w.position).x)>2.3)
			h.press(334,h.buttons["Jet"].get_center())
			await physics_frame
			assert(not j.jet_on)
			h.press(335,h.buttons["Jet"].get_center())
			retour=true
	assert(retour and jet.dedans)
	d.fin()
	print("VALIDÉ VOL CONTINU")
	quit()
