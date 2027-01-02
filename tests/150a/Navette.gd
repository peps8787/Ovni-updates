extends SceneTree
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 22:await physics_frame
	var jeu=current_scene
	var op=jeu.manual
	var h=op.hud
	var a=op.soutien188
	var nav=a.vol150
	if jeu.enemies_static():jeu.toggle_static_enemies()
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	print("TEST ",mode," ",jeu.scene_file_path," ",jeu.battle_deployed," ",jeu.actions.moving," ",op.temple121k())
	assert(op.temple121k() and not op.entered)
	for i in 3:await process_frame
	print("HUD ",h.get_script().resource_path," ",h.buttons.get("Bord"))
	assert(h.buttons.has("Bord") and h.buttons.Bord.size==Vector2(210,60))
	h.press(7,h.buttons.Bord.get_center())
	h.release(7)
	print("NAVETTE_OK ",mode)
	assert(a.pilote and a.vue.current)
	var base=nav.position
	var centre=Vector2(157,h.size.y-159)
	h.press(2,centre)
	h.drag(2,centre+Vector2(65,-50),Vector2(65,-50))
	for i in 20:a.orbite(op,.05)
	h.release(2)
	assert(nav.axe==Vector2.ZERO and nav.position.distance_to(base)>4.)
	h.tap("Monter150")
	assert(nav.altitude==18.)
	h.tap("Descendre150")
	assert(nav.altitude==15.)
	var avant=jeu.guards.size()
	a.vise.y=.1
	a.orbite(op,.02)
	h.tap("Deposer150")
	assert(not nav.possible and nav.reserve==12 and jeu.guards.size()==avant)
	a.vise.y=-.95
	for x in [-12.,0.,12.]:
		nav.position=Vector3(x,7.,91.)
		nav.vitesse=Vector3.ZERO
		a.orbite(op,.02)
		h.tap("Deposer150")
		print("TEST DEPOT ",nav.sol," ",nav.message)
		if nav.reserve==8:break
	var soldats=jeu.guards.filter(func(u):return u.has_meta("depose150"))
	assert(soldats.size()==4 and nav.reserve==8)
	for u in soldats:assert(u.allied and u.position.distance_to(nav.sol)<4.)
	h.tap("Deposer150")
	h.tap("Bord")
	h.tap("Bord")
	assert(nav.reserve==8 and jeu.guards.size()==avant+4)
	h.tap("Bord")
	assert(not a.pilote and jeu.camera.current and not nav.viseur.visible)
	print("PILOTE_OK • ",mode," • déplacement, altitude, refus, 4 alliés, réserve, caméra")
	var bis=mode=="Test188Bis"
	op.stage=5 if bis else 2
	jeu.walker.position=Vector3(0,0,45)
	op.mission_step(.1)
	var duel=op.duel121l if bis else op.parvis123g
	assert(duel and not duel.vaincu())
	# Sur V188 bis 121y, avancer() passe directement à la fin de l'entrée.
	var direct=bis and duel.has_method("protection121x")
	if direct:
		assert(not duel.boss.entree121l)
	else:
		assert(duel.boss.entree121l)
		duel.boss.take_damage(5000.,-1,"Sabre")
		assert(not duel.boss.impact121l)
	var depart=duel.boss.position
	for i in 95:op.mission_step(.07)
	print("TEST BOSS ",duel.boss.position," ",op.objective)
	assert(not duel.boss.entree121l and depart.distance_to(duel.boss.position)>(.1 if direct else 4.))
	assert(not op.finished and op.renforts130k.vols==0 and duel.garde121s.size()==4)
	duel.boss.take_damage(5000.,-1,"Sabre")
	op.mission_step(.1)
	assert(duel.boss.impact121l and duel.fini and duel.hostiles121s().is_empty())
	if bis:assert(op.finished and op.won)
	else:assert(op.gagne123g and op.renforts130k.terminee)
	print("DUEL_OK • ",mode," • zéro navette, fin sans attente de l’escorte")
	quit()
