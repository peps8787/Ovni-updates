extends SceneTree
# Profil temporaire, scénario contrôlé sur les vraies scènes du Temple.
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
	for i in 30:await process_frame
	assert(e.programmes.size()==3)
	e.maintenant=7.
	for repetition in 14:
		e.reserve=0.
		e._process(.26)
	assert(e.corps.jours==1)
	print("PROGRAMME ",e.corps.moteur.cle," ",e.corps.carnet[0])
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 18:await physics_frame
	var j=current_scene
	var op=j.manual
	var c=d.corps70
	assert(c and c.jeu==j)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	c.demander("Libre")
	var ext=root.get_node("BibliothequeAlina128")
	var service=ext.get_child(3)
	var reactions=ext.get_child(2)
	reactions.reserve=0.
	reactions._process(.01)
	for i in 10:await physics_frame
	var a=j.get_node_or_null("Ahsoka")
	print("DUO ",mode," ",c.global_position," ",a," ", c.permis()," ",ext.s.autorise()," ", c.neurones120.pilote.get_script().resource_path)
	assert(a and a.aspect.rig.get_bone_count() in [1047,1051])
	assert(a.aspect.moteur==e.corps.moteur)
	assert(c.permis())
	j.set_physics_process(false)
	var n=c.neurones120
	var p=n.pilote
	c.vie=100.
	c.energie=100.
	c.epuisee=false
	c.degats_recents=0.
	c.savoir.zone="parvis"
	var ici=c.global_position
	var dt=1./60.
	var duo=d.atelier109.duo117
	print("ACTEURS ",duo.acteurs," ",e.en_combat()," ",e.etat)
	assert(e.en_combat() and a.programme and duo.acteurs[0] and duo.acteurs[1])
	var pos=ici+Vector3(-1.65,0,-1.)
	pos.y=c.sol(pos)
	a.global_position=pos
	var but=pos+Vector3(0,0,-3.6)
	but.y=c.sol(but)
	var u=op.spawn(but,false)
	u.health=340.
	c.menace=u
	assert(c.hostile(u))
	for i in 140:service._physics_process(dt)
	print("SABRES ",a.impacts," ",e.stats("Ahsoka")," ",u.health," ",a.programme)
	assert(a.impacts and e.stats("Ahsoka").frappes and u.health<340.)
	var loin=ici+Vector3(0,0,-10.4)
	loin.y=c.sol(loin)
	u=op.spawn(loin,false)
	u.health=340.
	c.menace=u
	assert(c.hostile(u))
	var avant=u.health
	for i in 2:
		var dep=ici+Vector3(-1.35 if i==0 else 1.35,0,0)
		dep.y=c.sol(dep)
		duo.acteurs[i].global_position=dep
		duo.acteurs[i].decision=0.
	for i in 66:
		e._physics_process(dt)
		duo.physique(c,dt)
	for n1 in duo.acteurs:
		print("APPROCHE ",n1.aspect.identite," ",n1.metres," ",n1.ordre," ",n1.global_position)
		assert(n1.metres>.4)
	var pres=ici+Vector3(0,0,-5.7)
	pres.y=c.sol(pres)
	u.global_position=pres
	for i in 110:
		e._physics_process(dt)
		duo.physique(c,dt)
	for nom in ["B2","212"]:
		print("TIR ",nom," ",e.stats(nom)," ",u.health)
		assert(e.stats(nom).tirs>0 and e.stats(nom).avances>.1)
	assert(u.health<avant)
	avant=u.health
	var premier=duo.acteurs[0]
	var second=duo.acteurs[1]
	second.global_position=premier.global_position.lerp(u.global_position,.5)
	premier.cadence=0.
	assert(not premier.attaque(c,second,u))
	assert(u.health==avant)
	u.allied=true
	c.vie=32.
	for i in 135:
		e._physics_process(dt)
		duo.physique(c,dt)
	print("SOIN ",c.vie," ",e.stats("B2")," ",e.stats("212"))
	assert(e.stats("B2").soins==1 and e.stats("212").soins==1 and c.vie==46. and u.health==avant)
	c.demander("Attendre")
	assert(not e.en_combat())
	ext.get_child(1)._physics_process(dt)
	assert(not ext.get_child(1).anciens)
	print("COMBAT_OK ",mode)
	quit()
