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
	j.set_physics_process(false)
	var vaisseaux=get_nodes_in_group("rear_transports")
	assert(vaisseaux.size()==2)
	for v in vaisseaux:v.set_physics_process(false)
	var s=vaisseaux[0]
	var r=vaisseaux[1]
	var n=s.manifest.size()
	var vus=[]
	for i in 1200:
		j.actions.age+=.05
		s._physics_process(.05)
		for p in s.passengers:
			if not p.unit in vus:vus.append(p.unit)
		if i==156:
			var t=s.elapsed
			var nb_tirs=s.equipe123.tirs
			j.static_enemies=true
			s._physics_process(.5)
			j.static_enemies=false
			j.actions.moving=false
			s._physics_process(.5)
			j.actions.moving=true
			assert(t==s.elapsed and nb_tirs==s.equipe123.tirs)
		if s.manifest.is_empty() and s.passengers.is_empty():break
	assert(vus.size()==n and s.equipe123.au_sol.size()==n and s.equipe123.pertes==0 and s.equipe123.tirs>0)
	assert(vus.all(func(u):return not u.deploying and not u.has_meta("a_bord123")))
	print("SANS_PERTE_OK ",n," PAUSE_OK")
	for i in 154:
		j.actions.age+=.05
		r._physics_process(.05)
	assert(r.passengers.size()>=4)
	var places=r.passengers.duplicate()
	r.capture()
	assert(places.all(func(p):return p.unit.allied))
	var avant=r.equipe123.tirs
	for i in 25:
		j.actions.age+=.05
		r._physics_process(.05)
	assert(r.equipe123.tirs==avant)
	r.burst()
	assert(places.all(func(p):return not p.unit.deploying and not p.unit.has_meta("a_bord123")))
	print("CAPTURE_OK EXPLOSION_OK")
	d.fin()
	quit()
