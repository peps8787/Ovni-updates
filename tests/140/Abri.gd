extends SceneTree
# Deux biomes du jeu. Vrai rayon masque 4, vrai déplacement Partenaire117, mur témoin.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	e.inventions.rng.seed=137
	for i in 30:await process_frame
	for i in 8:
		e.maintenant+=1.1
		e.reserve=0.
		e._process(.02)
	assert(e.inventions.liste.size()>=4)
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 18:await physics_frame
	var j=current_scene
	var c=d.corps70
	assert(c and c.jeu==j)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	c.demander("Libre")
	for i in 10:await physics_frame
	var duo=d.atelier109.duo117
	var op=j.manual
	assert(e.en_combat() and duo.acteurs[0] and duo.acteurs[1])
	j.set_physics_process(false)
	var ici=c.global_position
	var dt=1./60.
	var murs=[]
	for i in 2:
		var mur=StaticBody3D.new()
		mur.collision_layer=4
		var forme=CollisionShape3D.new()
		forme.shape=BoxShape3D.new()
		forme.shape.size=Vector3(1.38,3.,.24)
		mur.add_child(forme)
		j.add_child(mur)
		murs.append(mur)
		mur.global_position=ici+Vector3(0,100.,0)
	await physics_frame
	for i in 2:
		var nom=["B2","212"][i]
		var n=duo.acteurs[i]
		var signe=-1 if i==0 else 1
		var pos=ici+Vector3(signe*1.7,0,-1.2)
		pos.y=c.sol(pos)
		var ennemi=pos+Vector3(0,0,-6.)
		ennemi.y=c.sol(ennemi)
		var u=op.spawn(ennemi,false)
		u.health=340.
		c.menace=u
		c.vie=100.
		c.energie=100.
		c.epuisee=false
		c.degats_recents=0.
		assert(c.permis() and c.hostile(u))
		var f=e.inventions.courante(nom,"abri")
		f.cote=signe
		f.rayon=2
		murs[i].global_position=pos+Vector3(signe*1.35,1.,-1.6)
		await physics_frame
		c.menace=u
		print("TEST ",pos," ",u.centre()," ",murs[i].global_position)
		n.global_position=pos
		n.repetitions=0
		n.decision=0.
		n.cadence=1.
		e.suivi.erase(n.get_instance_id())
		assert(not e.scene140.masque(c,u,pos))
		assert(e.scene140.masque(c,u,pos+Vector3(signe*1.9,0,0)))
		var y=n.aspect.pivot(0).origin.y
		var min_y=y
		var refuge=false
		var pas=0.
		for k in 98:
			var avant=n.global_position
			e._physics_process(dt)
			duo.physique(c,dt)
			pas=maxf(pas,n.global_position.distance_to(avant))
			if n.a_couvert:
				refuge=true
				assert(e.scene140.masque(c,u,n.global_position))
				min_y=minf(min_y,n.aspect.pivot(0).origin.y+n.aspect.position.y)
		print("ABRI ",nom," ",pos.distance_to(n.global_position)," m, tête ",y-min_y," m, ",f.lectures," lecture(s) ",e.inventions.bilan(nom))
		assert(refuge and f.lectures>0 and pas<.25 and pos.distance_to(n.global_position)>.5 and y-min_y>.10)
		murs[i].global_position=ici+Vector3(0,100.,0)
		await physics_frame
		c.menace=u
		for k in 10:
			e._physics_process(dt)
			duo.physique(c,dt)
		assert(not n.a_couvert)
		u.allied=true
	e.scene140.vider()
	e.inventions.sauver()
	var livre=preload("res://duo140/Inventions.gd").new()
	livre.charger()
	for nom in ["B2","212"]:
		assert(not livre.verrou and livre.bilan(nom).atteints>=1)
		assert(livre.courante(nom,"abri").lectures>0)
	print("ABRI_OK ",mode)
	quit()
