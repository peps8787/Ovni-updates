extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child("Test188Bis",true,false).pressed.emit()
	for i in 14:await physics_frame
	var j=current_scene
	var op=j.manual
	var c=d.corps70
	assert(op.temple121k() and op.entered and not op.dev and not op.siege93)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 6:await physics_frame
	assert(op.amis==22 and op.effectif==56 and op.file.size()==206)
	assert(c.global_position.z<27. and c.sur_carte(Vector3(0,5.75,-148)))
	assert(j.get_rex() in op.units)
	assert(op.units.filter(func(u):return u.is_rex).size()==1)
	assert(j.guards.all(func(u):return u.escaped))
	assert(op.stage==0 and not op.gallery.ouvert)
	var profil:=ConfigFile.new()
	profil.set_value("cubes","temoin",33)
	profil.set_value("missions","hangars121k",3)
	assert(profil.save(op.SAVE)==OK)
	j.set_physics_process(false)
	op.end(true)
	assert(not op.finished)
	for u in op.ennemis():u.take_damage(999.,-1,"Sabre")
	op.mission_step(.1)
	assert(op.stage==1 and op.arriere.size()==12)
	j.walker.position=Vector3(0,0,-13)
	for i in 5:op.mission_step(5.)
	assert(op.lot==3 and op.ennemis().size()==12)
	var total:=8
	var actifs=op.ennemis()
	var debut:Vector3=actifs[0].position
	var derniere:float=debut.distance_to(j.walker.position)
	for i in 90:
		op.elapsed+=.05
		for u in actifs:u.marcher(.05)
	assert(actifs[0].position.distance_to(j.walker.position)<derniere-5.)
	print("AVANCE ",debut," -> ",actifs[0].position)
	for i in 90:
		var liste=op.ennemis()
		assert(liste.size()<=12 and not op.gallery.ouvert)
		for u in liste:
			total+=1
			if u.rank==1:
				u.take_damage(999.,-1,"Tir")
				u.tick(.05)
				assert(u.escaped)
			else:u.health=0.
		if i==0:
			op.frozen=true
			op.mission_step(20.)
			assert(op.lot==3)
			op.frozen=false
			j.static_enemies=true
			op.mission_step(20.)
			assert(op.lot==3)
			j.static_enemies=false
		op.mission_step(5.)
		if op.stage==3:break
	print("VAGUES ",op.lot," DEFENSEURS ",total," RENFORTS ",op.renfort)
	assert(total==214 and op.lot==52 and op.renfort==2 and op.gallery.ouvert)
	assert(not op.finished and not op.duel121l)
	j.walker.position=Vector3(0,5.75,-125)
	op.mission_step(.1)
	var duel=op.duel121l
	assert(op.stage==4 and duel and duel.modele.arme and op.ennemis().size()==6)
	assert(duel.boss.position.z< -156 and op.zone121k(duel.boss.position) and c.global_position.z< -136.)
	duel.boss.take_damage(999.,-1,"Sabre")
	assert(duel.boss.health==650.)
	j.walker.position=Vector3(0,5.75,-142)
	for i in 57:op.mission_step(.1)
	assert(not duel.boss.entree121l and op.zone121k(duel.boss.position))
	if "defaite" in OS.get_cmdline_user_args():
		j.pro_hp=0.
		op.mission_step(.1)
		assert(op.finished and not op.won)
		print("DEFAITE_BIS_OK")
		quit()
		return
	duel.boss.take_damage(999.,-1,"Sabre")
	op.mission_step(.1)
	op.end(true)
	assert(duel.vaincu() and not op.finished)
	for u in op.ennemis():u.take_damage(999.,-1,"Sabre")
	op.mission_step(.1)
	assert(op.finished and op.won and not j.actions.moving)
	assert(profil.load(op.SAVE)==OK and profil.get_value("missions","v188bis")==1)
	assert(profil.get_value("missions","hangars121k")==3 and profil.get_value("cubes","temoin")==33)
	for i in 3:await process_frame
	print("VICTOIRE_BIS_OK ",duel.boss.position)
	quit()
