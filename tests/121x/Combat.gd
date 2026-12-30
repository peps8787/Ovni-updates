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
	op.entered=true
	op.stage=5
	j.walker.position=Vector3(0,0,34)
	op.mission_step(.1)
	var duel=op.duel121l
	assert(duel)
	for i in 55:duel.avancer(.1)
	var b=duel.boss
	print("BOSS ",b.position," ",b.entree121l)
	var depart=b.position
	for i in 40:duel.avancer(.05)
	assert(b.position.distance_to(depart)>.1)
	print("MOUVEMENT ",b.position.distance_to(depart))
	b.position=Vector3(0,0,41)
	var s=op.spawn(Vector3(1,0,41),true)
	var v=op.spawn(Vector3(-1,0,41),true)
	duel.preparation=0.
	duel.suite=0.
	duel.encercle121t=0.
	duel.combattre(.05)
	assert(duel.bouclier121s>0.)
	print("BULLE ",duel.bouclier121s)
	for i in 13:duel.combattre(.05)
	print("PRISES ",duel.prises121t.size())
	for i in 14:duel.combattre(.05)
	assert(duel.projections121x>0)
	print("PROJECTION ",duel.projections121x)
	for u in op.units:
		if u.allied:u.health=0.
	j.walker.position=Vector3(0,0,31)
	c.global_position=Vector3(0,0,42)
	var compte=j.actions.fired_count
	var pv=c.vie
	seed(149)
	for i in 12:
		var u=op.spawn(Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)*3.+c.global_position,false)
		u.delay=0.
		u.tick(.01)
	print("TIRS ",j.actions.fired_count-compte," PV ",pv," -> ",c.vie)
	assert(j.actions.fired_count-compte==12 and c.vie<pv)
	print("EQUIPE_OK")
	quit()
