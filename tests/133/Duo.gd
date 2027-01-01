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
	assert(a and a.aspect.rig.get_bone_count()==22)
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
	var pos=ici+Vector3(-1.65,0,-1.)
	pos.y=c.sol(pos)
	a.global_position=pos
	var but=pos+Vector3(0,0,-3.6)
	but.y=c.sol(but)
	var u=op.spawn(but,false)
	u.health=130.
	c.menace=u
	print("CIBLE ",u," ",u.centre()," ",c.hostile(u)," ",a.ouvert(c,u)," ",a.global_position)
	assert(c.hostile(u))
	for i in 24:a.jouer(c,1./60.)
	print("AVANCE ",a.global_position," ",a.soutient(c))
	assert(a.metres>.4 and a.soutient(c))
	p.percevoir(n,{"pv":100.,"energie":100.,"zone":"parvis","amis":3,"ennemis":2,"groupe":0},4.,false,0.)
	var offres={"repli":p.score("assaut",0.)-p.score("repli",0.)+.25,"garde":-4.,"assaut":0.}
	var avec=p.choisir("Action",offres)
	print("ACTION ",avec," ",p.donnees133)
	assert(avec=="assaut")
	var essai=p.trace(avec)
	p.apprendre(essai,true)
	assert(p.donnees133.succes==1)
	c.vie=19.
	assert(p.choisir("Action",{"repli":0.})=="repli")
	c.vie=100.
	a.hide()
	assert(p.choisir("Action",offres)=="repli")
	a.show()
	for i in 120:a.jouer(c,1./60.)
	print("COMBAT ",a.global_position," ",u.health," ",a.impacts," ",p.donnees133)
	assert(a.impacts>0 and u.health<130. and p.donnees133.frappes>0)
	var vie=u.health
	u.allied=true
	for i in 50:a.jouer(c,1./60.)
	assert(u.health==vie and not a.soutient(c))
	assert(n.sauver())
	var relu=preload("res://ovni/NeuronesAlina.gd").new()
	preload("res://tactique132/Pilote.gd").new().installer(relu,ext.s)
	assert(relu.pilote.lecons133.size()>0)
	c.demander("Attendre")
	service._physics_process(.02)
	assert(not a.visible)
	print("DUO_OK ",mode," ",relu.pilote.lecons133)
	quit()
