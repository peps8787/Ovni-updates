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
	j.set_physics_process(false)
	var vols=get_nodes_in_group("rear_transports")
	var jet=j.pilot.cabine123e
	var w=j.walker
	var init=w.position
	print("DÉBUT ",op.original123i," ",jet.get_script().resource_path," ",op.fuel," ",w.position," ",h.size)
	assert(op.original123i and j.camera.current and op.fuel==12. and not j.actions.spectator)
	assert(vols.size()==2 and get_nodes_in_group("renfort123").size()==2)
	var modeles=[]
	var bord={}
	var morts=[]
	for s in vols:
		s.set_physics_process(false)
		var n=s.equipe123.coque
		assert(is_equal_approx(n.scale.x,1.22*1.5) and n.get_child(0) is MeshInstance3D)
		assert(n.has_node("Pont123i/Plancher") and n.has_node("Pont123i/Ventre"))
		assert(s.passengers.size()==16 and s.manifest.is_empty() and s.elapsed<1.)
		modeles.append(n.get_meta("modele123"))
		var tenues=[]
		var lourd=false
		for p in s.passengers:
			var u=p.unit
			assert(u.visible and u.is_visible_in_tree() and u.deploying and j.guards.has(u))
			assert(u.parts.any(func(piece):return piece.visible) or u.silhouette.visible)
			assert(u.position.distance_to(n.to_global(p.place123i))<.01 and not bord.has(u))
			bord[u]=s
			if u.role=="heavy":lourd=true
			tenues.append(u.get_meta("tenue_renfort"))
		assert(lourd and "501" in tenues and "212" in tenues and "Blanc" in tenues)
		print("VOL ",n.name," ",s.elapsed," ",s.passengers.size()," ",n.scale," 212=",tenues.count("212")," 501=",tenues.count("501"))
	assert(1 in modeles and 2 in modeles and bord.size()==32)
	for taille in [Vector2(1800,810),Vector2(1440,1080)]:
		for epure in [false,true]:
			h.size=taille
			h.epure=epure
			h.queue_redraw()
			await process_frame
			await process_frame
			assert(h.buttons.has("Jet") and Rect2(Vector2.ZERO,h.size).encloses(h.buttons["Jet"]))
			for nom in h.buttons:
				if nom!="Jet":assert(not h.buttons[nom].intersects(h.buttons["Jet"]),nom)
			h.press(222,h.buttons["Jet"].get_center())
			assert(op.action=="Jet")
			op.action=""
			print("TACTILE ",h.size," épuré=",epure," ",h.buttons["Jet"])
	for s in vols:
		var n=s.equipe123.coque
		var sens=s.equipe123.cote
		j.camera.look_at(n.global_position)
		j.yaw=j.camera.rotation.y
		j.camera_pitch=j.camera.rotation.x
		assert(s.elapsed<5.)
		h.press(222,h.buttons["Jet"].get_center())
		op.frame(.016)
		assert(j.jet_on and jet.nav==n)
		for i in 200:
			avancer(j,vols,.04)
			j.pilot.move(j,Vector2.ZERO,.04)
			j.refresh_view(.04)
			if jet.dedans or (jet.verrou and jet.etape==0):break
		await physics_frame
		await physics_frame
		print("POSÉ ",n.name," ",jet.dedans," ",s.elapsed," ",n.to_local(w.position)," sol ",w.test_move(w.global_transform,Vector3.DOWN*.2))
		assert(jet.dedans and jet.nav==n and w==j.walker and j.camera.current and not j.actions.spectator)
		assert(absf(n.to_local(w.position).y)<.001 and w.test_move(w.global_transform,Vector3.DOWN*.2))
		var depart=w.position
		var ancien=j.yaw
		j.pilot.drag_left=Vector2(.6,-.15)
		j.pilot.look(j,.04)
		assert(j.yaw!=ancien)
		for i in 10:pas(j,n,-sens)
		assert(depart.distance_to(w.position)>1.5 and jet.dedans)
		j.refresh_view(.04)
		var cible=s.passengers[8].unit
		j.camera.look_at(cible.centre())
		var pv=s.hull_hp
		op.gun=true
		for i in 10:
			op.attack_delay=0.
			op.use("Attaque")
			if cible.health<=0.:break
		print("BLASTER ",cible.health," coque ",s.hull_hp)
		assert(cible.health==0 and s.hull_hp==pv)
		var second=s.passengers[9].unit
		var vie=second.health
		j.camera.look_at(second.centre())
		op.energy=150.
		op.use("Éclairs")
		print("ÉCLAIRS ",vie," -> ",second.health," énergie ",op.energy," ",op.note)
		assert(second.health<vie)
		for p in s.passengers:
			if p.unit.health<=0.:morts.append(p.unit)
		avancer(j,vols,.02)
		if s==vols[0]:
			op.use("Jet")
			for i in 50:
				j.pilot.move(j,Vector2.ZERO,.04)
				if not jet.dedans:break
			assert(not jet.dedans and j.jet_on)
		else:
			for i in 40:
				pas(j,n,sens)
				if not jet.dedans:break
			assert(not jet.dedans and not j.jet_on)
		print("SORTIE ",n.name," jet=",j.jet_on," ",n.to_local(w.position))
		j.jet_on=false
		w.position=init
		j.player_height=0.
		j.refresh_view()
	while vols[0].elapsed<18.4:
		avancer(j,vols,.05)
		for s in vols:
			for p in s.passengers:
				assert(not p.sorti and p.unit.position.distance_to(s.equipe123.coque.to_global(p.place123i))<.01)
			if s.elapsed>8.6:assert(s.position.distance_to(s.equipe123.horizon)<.01)
	print("STATIONNAIRE ",vols[0].elapsed," morts à bord ",morts.size())
	var au_sol=[]
	var cordes=[]
	for i in 1600:
		avancer(j,vols,.05)
		for s in vols:
			for p in s.passengers:
				if p.sorti and is_instance_valid(p.rope) and not p.unit in cordes:cordes.append(p.unit)
			for u in s.equipe123.au_sol:
				if u in au_sol:continue
				assert(not u.deploying and not u.has_meta("a_bord123") and u.health>0. and bord[u]==s and not u in morts)
				au_sol.append(u)
		if vols.all(func(v):return v.get_meta("depart123g",false)):break
	for s in vols:
		var oranges=au_sol.filter(func(u):return bord[u]==s and u.get_meta("tenue_renfort")=="212")
		print("BILAN ",s.equipe123.coque.name," tirs=",s.equipe123.tirs," en soute=",s.passengers.size()," 212 au sol=",oranges.size()," départ=",s.elapsed)
		assert(not oranges.is_empty() and s.passengers.is_empty() and s.equipe123.tirs>0 and s.get_meta("depart123g",false))
	assert(au_sol.size()+morts.size()==32 and cordes.size()==au_sol.size())
	for u in morts:assert(u.health<=0. and not u in au_sol and not u.deploying)
	print("RAPPEL ",cordes.size()," arrivés ",au_sol.size()," éliminés ",morts.size())
	j.walker.position=Vector3(0,0,45)
	op.stage=2
	op.mission_step(.016)
	var duel=op.parvis123g
	for i in 299:duel.avancer(1./60.)
	assert(absf(duel.boss.position.x)<.01 and absf(duel.boss.position.z-42.6)<1.)
	for i in 2:duel.avancer(1./60.)
	print("ANAKIN ",duel.modele.os," ",duel.boss.position," ",duel.garde121s.size()," ",duel.boss.health)
	assert(duel.modele.os and duel.garde121s.size()==4 and duel.boss.health==650.)
	assert(op.zone121k(duel.boss.position) and not duel.boss.entree121l)
	duel.boss.take_damage(12.,-1,"Sabre")
	assert(duel.boss.health<650. and not duel.vaincu())
	var journal=root.get_node("AlinaJournal123h")
	assert(journal.permis() and d.integre())
	journal.signaler("Vérification locale du parvis")
	var bilan=JSON.parse_string(journal.rapport())
	assert(bilan.format=="Alina-Bugs-123h" and bilan.signalements.back().motif=="Vérification locale du parvis")
	print("ALINA ",bilan.format," ",bilan.observation_alina," erreurs=",bilan.messages.size())
	d.fin()
	print("VALIDÉ TEST 188 ORIGINAL")
	quit()

func avancer(j,vols,dt):
	j.actions.age+=dt
	for v in vols:
		if not v.is_queued_for_deletion():v._physics_process(dt)

func pas(j,n,sens):
	var dir=n.global_basis.x.normalized().rotated(Vector3.UP,-j.yaw)*sens
	j.pilot.move(j,Vector2(dir.x,dir.z),.04)
