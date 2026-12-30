extends SceneTree
# Faire tourner uniquement sur un profil temporaire. Dégâts et horloge simulés.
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
	var bouton=current_scene.find_child("Test188Bis",true,false)
	assert(bouton and "V188 bis" in bouton.text)
	bouton.pressed.emit()
	for i in 12:await physics_frame
	var j=current_scene
	var op=j.manual
	var c=d.corps70
	assert(op.temple121k() and not op.entered and not op.dev and not op.siege93)
	assert(j.walker.position.z>=100. and c.global_position.z>90.)
	assert(j.get_node("Temple/Architecture").visible and j.get_node("Temple/Sol").collision_layer!=0)
	assert(op.get_node("Parvis_V9").visible)
	assert(j.guards.size()==56 and not op.battle.turret_down)
	var nb=0
	for m in op.gallery.ancien.get_children():
		if m is MultiMeshInstance3D and m.name.begins_with("OriginalHall_"):nb+=m.multimesh.instance_count
	assert(nb==JSON.parse_string(FileAccess.get_file_as_string("res://play/hall.json")).size())
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	assert(j.guards.size()==78 and get_nodes_in_group("rear_transports").size()>=2)
	assert(j.get_rex() in j.guards and op.stage==0)
	j.set_physics_process(false)
	var profil:=ConfigFile.new()
	profil.set_value("cubes","temoin",33)
	profil.set_value("missions","hangars121k",3)
	assert(profil.save(op.SAVE)==OK)
	op.end(true)
	assert(not op.finished)
	for i in 40:op.mission_step(.1)
	assert(op.ennemis().is_empty() and not op.gallery.ouvert and op.garnison.size()==100)
	assert(op.garnison.all(func(u):return u.deploying and not c.disponible(u)))
	assert(op.enemies().all(func(u):return u in j.guards))
	print("PARVIS_OK ",j.guards.size()," VOLUMES ",nb)
	j.walker.position=Vector3(0,j.RELIEF.height_at(77.),77.)
	op.mission_step(.1)
	assert(op.stage==1)
	j.walker.position=Vector3(-6,0,45)
	op.mission_step(.1)
	assert(op.stage==1)
	op.battle.set_turret(true)
	op.mission_step(.1)
	assert(op.stage==2 and not op.front_pret)
	# La percée doit dépendre des pertes avant de mobiliser les réservistes.
	j.actions.age=j.actions.command_ai.started+14.
	op.battle.waves(.1)
	assert(op.battle.charge_clock<0.)
	for u in j.guards:
		if not u.allied:u.health=0.
	op.battle.waves(.1)
	j.actions.age+=4.
	op.battle.waves(.1)
	assert(op.battle.charge_clock>=0.)
	for i in 40:
		j.actions.age+=2.
		op.battle.waves(2.)
		for u in j.guards:
			if not u.allied:u.health=0.
	assert(op.battle.charge==40)
	op.mission_step(.1)
	assert(op.front_pret)
	j.walker.position=Vector3(0,0,26)
	op.frame(.016)
	assert(op.entered and op.stage==3 and op.ennemis().size()==45)
	assert(op.enemies().size()==45 and op.enemies().all(func(u):return u.get_meta("section_bis")==0))
	if "direct" in OS.get_cmdline_user_args():
		var tete=op.ennemis()[0]
		var depart:Vector3=tete.position
		var compteur:int=j.actions.fired_count
		j.set_physics_process(true)
		for i in 180:await physics_frame
		assert(tete.position.distance_to(depart)>3. and j.actions.fired_count>compteur)
		assert(op.garnison.slice(45).all(func(u):return u.attend and u.position==u.home and u.health>0.))
		print("CONTACT_OK ",tete.position.distance_to(depart)," m • tirs ",j.actions.fired_count-compteur)
		quit()
		return
	for i in 10:op.passage121n(.45)
	assert(op.units.filter(func(u):return u.get("is_rex")==true).size()==1)
	var groupe=op.ennemis()
	var debut:Vector3=groupe[0].position
	for i in 40:
		op.elapsed+=.05
		for u in groupe:u.marcher(.05)
	assert(groupe[0].position.distance_to(j.walker.position)<debut.distance_to(j.walker.position)-3.)
	for u in groupe.slice(1):u.health=0.
	op.mission_step(.2)
	assert(op.stage==3 and op.ennemis().size()==1)
	groupe[0].take_damage(999.,-1,"Sabre")
	op.mission_step(.1)
	assert(op.stage==4 and op.ennemis().size()==50)
	assert(op.activations==[45,50])
	assert(op.enemies().size()==50 and op.enemies().all(func(u):return u.get_meta("section_bis")==1))
	for u in op.ennemis().slice(0,17):u.health=0.
	op.frozen=true
	op.mission_step(4.)
	op.frozen=false
	j.static_enemies=true
	op.mission_step(4.)
	j.static_enemies=false
	assert(op.ennemis().size()==33)
	op.mission_step(2.5)
	assert(op.ennemis().size()==50 and op.reserve_bis==op.RESERVE-17)
	for i in 10:
		if op.reserve_bis==0:break
		for u in op.ennemis().slice(0,mini(15,op.reserve_bis)):u.health=0.
		op.mission_step(2.5)
		assert(op.ennemis().size()==50)
	assert(op.reserve_bis==0 and not op.gallery.ouvert)
	var dernier=op.ennemis().back()
	dernier.set_allied(true)
	op.rallied[dernier]=100.
	for u in op.ennemis():u.health=0.
	op.mission_step(.1)
	assert(op.stage==4)
	op.rallied.clear()
	dernier.set_allied(false)
	dernier.health=0.
	op.mission_step(.1)
	assert(op.stage==5 and op.gallery.ouvert and not op.duel121l)
	print("VAGUES_OK ",op.activations," RAPPELS ",op.rappels," TOTAL ",op.effectif)
	j.walker.position=op.gallery.CABINE
	op.mission_step(.1)
	assert(j.walker.position.y==22. and op.gallery.ancien.visible)
	op.mission_step(.1)
	j.walker.position=op.gallery.HAUT+Vector3(0,0,24)
	op.mission_step(.1)
	assert(j.walker.position.y==5.75 and not op.gallery.ancien.visible and not op.duel121l)
	j.walker.position=Vector3(0,0,18)
	op.mission_step(.1)
	assert(not op.duel121l)
	j.walker.position=Vector3(0,0,34)
	op.mission_step(.1)
	var duel=op.duel121l
	assert(duel.boss.position.distance_to(j.walker.position)>1.2)
	assert(op.stage==6 and duel and duel.modele.arme and op.ennemis().is_empty())
	assert(op.zone121k(duel.boss.position) and op.zone121k(c.global_position))
	duel.boss.take_damage(999.,-1,"Sabre")
	assert(duel.boss.health==650.)
	for i in 55:op.mission_step(.1)
	assert(not duel.boss.entree121l and op.zone121k(duel.boss.position))
	assert(duel.boss in op.enemies() and absf(duel.boss.position.y)<.01)
	if "defaite" in OS.get_cmdline_user_args():
		j.pro_hp=0.
		op.mission_step(.1)
		assert(op.finished and not op.won)
		print("DEFAITE_BIS_OK")
		quit()
		return
	duel.boss.take_damage(999.,-1,"Sabre")
	op.mission_step(.1)
	for garde123 in duel.hostiles121s():garde123.take_damage(9999.,-1,"Sabre")
	op.mission_step(.1)
	op.end(true)
	assert(duel.vaincu() and op.finished and op.won and not j.actions.moving)
	assert(profil.load(op.SAVE)==OK and profil.get_value("missions","v188bis")==1)
	assert(profil.get_value("missions","hangars121k")==3 and profil.get_value("cubes","temoin")==33)
	for i in 3:await process_frame
	print("VICTOIRE_BIS_OK ",duel.boss.position)
	quit()
