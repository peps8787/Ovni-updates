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
	j.walker.position=Vector3(0,0,43)
	j.refresh_view()
	if mode=="Test188Bis":
		op.entered=true
		op.stage=5
		op.gallery.ouvrir()
	op.mission_step(.1)
	op.mission_step(.1)
	op.mission_step(6.1)
	var r=op.renforts130k
	var soldats=j.guards.filter(func(u):return u.has_meta("assaut130k"))
	assert(r.vols==2 and soldats.size()==24 and not op.securise121k())
	if mode=="Test188":
		for i in 200:
			if op.flux.avancer(j.walker.position,.1):break
		op.flux.avancer(Vector3(0,0,46),.1)
		assert(not op.flux.reserves.has(op.parvis123g.boss))
	print("VOLS ",r.vols," SOLDATS ",soldats.size()," FIN ",op.securise121k())
	var navs=get_nodes_in_group("rear_transports").filter(func(v):return not v.passengers.is_empty() and v.passengers[0].unit in soldats)
	for i in 760:
		j.actions.age+=.06
		for v in navs:
			if not v.is_queued_for_deletion():v._physics_process(.06)
		for u in soldats:
			if not u.deploying and u.position.z>48.:j.actions.move_guard(u,u.get_meta("assaut130k")-u.position,.06)
	assert(navs.size()==2)
	for v in navs:
		print("TIRS ",v.equipe123.tirs," RESTE ",v.passengers.size())
		assert(v.equipe123.tirs>0 and v.passengers.is_empty())
	for u in soldats:
		if u.position.z>48.:print("LOIN ",u.position," ",u.deploying)
	print("MONTES ",soldats.filter(func(u):return u.position.z<=48.).size()," SOL ",op.battle.landed)
	assert(soldats.all(func(u):return u.position.z<=48.))
	var duel=op.duel121l if mode=="Test188Bis" else op.parvis123g
	duel.boss.impact121l=true
	duel.boss.health=0
	for u in op.units+j.guards:
		if not u.allied:u.health=0.
	if mode=="Test188":
		op.battle.flotte126h.resultat="Extraction achevée"
		op.battle.charge=45
		op.battle.flank=26
	soldats[2].health=5.
	op.mission_step(.1)
	print("GARDE ",op.finished," ",op.objective)
	assert(not op.finished and not r.terminee)
	soldats[2].health=0.
	op.mission_step(.1)
	if mode=="Test188":
		print("PARVIS ",op.gagne123g)
		op.entered=true
		j.walker.position=Vector3(30,5.75,-27)
		for i in 200:
			if op.flux.avancer(j.walker.position,.1):break
		print("IA ",op.flux.ia_active)
		op.siege93.tick(.1)
		op.mission_step(.1)
		print("HANGAR ",op.defense121k()," ",op.finished)
		assert(op.defense121k().reste>=36 and not op.finished)
		for u in op.units:
			if not u.allied:u.health=0.
		op.mission_step(.1)
		for appel in 6:
			op.siege93.tick(2.3)
			for renfort in op.units:
				if not renfort.allied:renfort.health=0.
			op.mission_step(.1)
		assert(op.siege93.reserve130l==0)
	print("VICTOIRE ",op.finished," ",op.won)
	assert(op.won and op.finished)
	quit()
