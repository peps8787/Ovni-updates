extends SceneTree
# Scène réelle du Temple, profils neufs et deux gestes réservés au banc de test.
func _initialize():
	run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	assert(mode in ["Test188","Test188Bis"])
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var ext=root.get_node("BibliothequeAlina128")
	var e=ext.get_node("Ecole134")
	e.prochaine_idee=3600.
	for i in 35:await process_frame
	var repertoire=load(get_script().resource_path.get_base_dir().path_join("../138/Libre.gd").simplify_path())
	var g=repertoire.ATTAQUE
	assert(not e.gestes and e.autorise())
	assert(e.proposition("Ahsoka",JSON.stringify(g),true,"Qwen 3B"),e.retour)
	var repos=g.merged({"orientation":"00","saut":2,"brasG":"4862","brasD":"223"},true)
	assert(e.proposition("Ahsoka",JSON.stringify(repos),true,"Qwen 3B"),e.retour)
	assert(e.gestes[0].contact and not e.gestes[1].contact)
	var dernier=e.gestes[0]
	var modele=dernier.modele
	var avant=e.gestes.duplicate(true)
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 18:await physics_frame
	var j=current_scene
	var c=d.corps70
	assert(c and c.jeu==j)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	c.demander("Menaces" if mode=="Test188Bis" else "Libre")
	for i in 10:await physics_frame
	var a=j.get_node_or_null("Ahsoka")
	assert(e.en_combat() and a and a.programme and c.permis())
	# Rencontre reproductible sur le parvis, avec la cible et les collisions du jeu.
	var pos=c.global_position+Vector3(-1.65,0,-1.)
	pos.y=c.sol(pos)
	a.global_position=pos
	var but=pos+Vector3(0,0,-1.15)
	but.y=c.sol(but)
	var u=j.manual.spawn(but,false)
	u.health=340.
	assert(c.hostile(u))
	c.menace=u
	var utilise=false
	var preuve=0.
	var arc=0.
	var ancien=a.aspect.segment(0)[1]
	for i in 270:
		await physics_frame
		if not is_instance_valid(a):break
		if a.geste_appris:
			if not utilise:assert(a.geste_appris.id==dernier.id)
			utilise=true
		if a.geste>=0.:
			preuve=maxf(preuve,a.aspect.engagement)
			var pointe=a.aspect.segment(0)[1]
			arc+=pointe.distance_to(ancien)
			ancien=pointe
		if a.impacts:break
	var departs=0
	var impacts=0
	for i in e.gestes.size():
		departs+=e.gestes[i].departs-avant[i].departs
		impacts+=e.gestes[i].impacts-avant[i].impacts
	print(mode," • ",modele," • geste ",dernier.id," • départs +",departs," • impacts +",impacts)
	print("LAME • ",arc," m parcourus, engagement ",preuve," • ",c.autonomie," • ",c.action)
	assert(utilise and departs>0 and impacts>0 and a.impacts==impacts)
	assert(arc>.5 and preuve>.9)
	e.sauver()
	var relue=preload("res://auto134/Ecole.gd").new()
	relue.charger()
	assert(not relue.verrou and relue.gestes==e.gestes)
	relue.free()
	print("TEMPLE_OK ",mode)
	quit()
