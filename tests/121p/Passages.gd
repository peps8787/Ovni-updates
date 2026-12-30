extends SceneTree
var erreurs:=0
var controles:=0
var j
var op
func _initialize():run.call_deferred()

func tester(a:Vector3,b:Vector3,joueur:=false):
	var u=op.units[1]
	var q:Vector3=a
	if joueur:
		j.walker.position=a
		j.walker.velocity=Vector3.ZERO
		j.player_height=0.
		j.yaw=0.
		j.jet_on=false
	else:
		u.position=a
		u.prendre_poste(b)
	var bloque:=0
	for i in 1300:
		if joueur:
			var axe:Vector3=(b-q).slide(Vector3.UP).normalized()
			j.pilot.move(j,Vector2(axe.x,axe.z),1./60.)
		else:u.marcher(.05)
		var nouveau:Vector3=j.walker.position if joueur else u.position
		bloque=bloque+1 if q.distance_to(nouveau)<.0001 else 0
		q=nouveau
		if q.distance_to(b)<.55:break
		if bloque>30:break
	controles+=1
	if q.distance_to(b)>.55:
		print("BLOQUE ", "joueur " if joueur else "soldat ",a," -> ",b," en ",q)
		erreurs+=1

func passage(a:Vector3,b:Vector3,joueur:=true):
	tester(a,b)
	tester(b,a)
	if joueur:
		tester(a,b,true)
		tester(b,a,true)

func run():
	await process_frame
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	for b in ["Campagne118","Test188","Test188Bis"]:assert(current_scene.find_child(b,true,false))
	current_scene.find_child("Test188Bis",true,false).pressed.emit()
	for i in 8:await physics_frame
	j=current_scene
	op=j.manual
	j.set_physics_process(false)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 35:op.mission_step(.1)
	op.autorise_entree=true
	tester(Vector3(0,0,39),Vector3(0,0,19),true)
	tester(Vector3(0,0,19),Vector3(0,0,39),true)
	# Franchir les trois volées après neutralisation du général placé au centre.
	var general=j.get_general(2)
	assert(general and general.health>0.)
	print("GENERAL ",general.position)
	general.take_damage(999.,-1,"Sabre")
	await physics_frame
	await physics_frame
	# Deux trajets contournent le corps encore au sol et les gardes des marches.
	for x in [-.95,.95]:
		tester(Vector3(x,-10.8,94),Vector3(x,0,45),true)
		tester(Vector3(x,0,45),Vector3(x,-10.8,94),true)
	for u in op.garnison:
		tester(u.home,Vector3(0,0,-10))
	passage(Vector3(0,0,20),Vector3(0,0,-12))
	for z in op.gallery.PORTES:
		for s in [-1,1]:passage(Vector3(0,0,z),Vector3(s*28,0,z))
	passage(Vector3(-28,0,-36),Vector3(-48,0,-36))
	passage(Vector3(28,0,-36),Vector3(55,0,-36))
	tester(Vector3(-58,0,-20),Vector3(-58,2.4,-32),true)
	tester(Vector3(-58,2.4,-32),Vector3(-58,0,-20),true)
	passage(Vector3(-28,0,-74),Vector3(-50,0,-74))
	passage(Vector3(28,0,-74),Vector3(57,-4.8,-74))
	for s in [-1,1]:
		tester(Vector3(s*11,0,-30),Vector3(s*11,5.75,-47),true)
		tester(Vector3(s*11,5.75,-47),Vector3(s*11,0,-30),true)
	# Tous les emplacements de départ possibles doivent rejoindre la nef.
	for depart in op.POSTES:
		for k in 5:
			var p=op.trajets.point(op.trajets.proche(depart+Vector3((k-2)*1.8,0,0)))
			tester(p,Vector3(0,0,-10))
	for axe in op.gallery.AXES:
		assert(op.trajets.reseau.get_id_path(Vector2i(axe,-96),Vector2i(0,-148)).is_empty())
	op.gallery.ouvrir()
	op.trajets.verrouiller(false)
	await physics_frame
	for axe in op.gallery.AXES:
		passage(Vector3(axe,0,-98),Vector3(axe,5.75,-121))
		if axe:passage(Vector3(axe,5.75,-121),Vector3(0,5.75,-121))
		passage(Vector3(axe,0,-98),Vector3(0,5.75,-148),false)
	passage(Vector3(0,5.75,-121),Vector3(0,5.75,-148))
	passage(Vector3(-28,0,-98),Vector3(0,0,14),false)
	passage(Vector3(28,0,-98),Vector3(0,0,14),false)
	tester(Vector3(0,5.75,-137),Vector3(0,5.75,-144),true)
	op.stage=5
	op.gallery.changer_etage()
	assert(op.gallery.ancien.visible and j.walker.position.is_equal_approx(Vector3(0,22,-32)))
	tester(Vector3(0,22,-32),Vector3(0,22,-28),true)
	# Contourner le mobilier central sans retirer sa collision.
	tester(Vector3(2.1,22,-32),Vector3(2.1,22,-56),true)
	tester(Vector3(2.1,22,-56),Vector3(2.1,22,-32),true)
	print("PASSAGES ",controles," erreurs ",erreurs)
	quit(int(erreurs>0))
