extends SceneTree
func _initialize():run.call_deferred()
func embarquer(j,n,depart:Vector3,dt:float):
	var jet=j.pilot.cabine123e
	j.walker.position=depart
	j.player_height=0.
	j.camera.position=depart+Vector3.UP*1.68
	j.camera.look_at(n.global_position+Vector3.UP)
	j.jet_on=true
	jet.demander()
	for i in ceili(10./dt):
		j.pilot.move(j,Vector2.ZERO,dt)
		if jet.dedans or not jet.etape:break
	print("CABINE ",n.name," ",jet.etape," ",jet.nav==n," ",jet.duree," ",j.walker.position)
	assert(jet.dedans and jet.nav==n and is_zero_approx(n.to_local(j.walker.position).y))
	j.jet_on=true
	for i in 80:
		j.pilot.move(j,Vector2.ZERO,dt)
		if not jet.dedans:break
	assert(not jet.dedans and jet.nav==null)
	j.jet_on=false

func run():
	await process_frame
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 12:await physics_frame
	var j=current_scene
	var op=j.manual
	j.set_physics_process(false)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	var rex=j.guards.filter(func(u):return u.is_rex)[0]
	var g2=j.get_general(2)
	var g3=j.get_general(3)
	print("RÔLES ",g2.role," ",g3.role," ",rex.gear)
	g2._process(.05)
	var corps=g2.get_node("CorpsBest")
	g2.detail(6.,2,true)
	corps._process(.05)
	var scout=corps.get_node("TenueScoutG2")
	assert(scout and scout.joints.size()>=13 and scout.is_visible_in_tree() and not corps.armure.visible and g2.parts[0].layers==0 and g2.parts[13].visible)
	assert(g3.get_node_or_null("CorpsBest/TenueScoutG2")==null)
	var bras=g2.parts[7].transform
	g2.aim_at(g2.position+Vector3(1.,6.,10.))
	g2._process(.19)
	corps._process(.19)
	corps.afficher_os(true)
	assert(not scout.visible and not corps.armure.visible)
	corps.afficher_os(false)
	assert(scout.visible and not corps.armure.visible)
	assert(not bras.is_equal_approx(g2.parts[7].transform))
	assert(scout.os.get_bone_pose(scout.joints.segment7).origin.distance_to(g2.parts[7].position)<.001)
	print("TENUE_OK ",scout.os.get_bone_count())
	assert(g3.role=="sniper" and g3.gear=="sniper")
	assert(rex.propulsion132b and op.pont132b and op.fuel==12.)
	assert(op.original123i==(mode=="Test188"))
	var navs=get_nodes_in_group("renfort123")
	assert(navs.size()==(3 if op.original123i else 2))
	for n in navs:
		var v=n.get_parent()
		assert(n.has_meta("pont123i") and v.is_in_group("rear_transports"))
		var taille=n.scale*n.get_child(0).mesh.get_aabb().size
		print("COQUE ",n.name," ",taille," ",v.manifest.size()+v.passengers.size())
		assert(taille.x<19. and taille.z<19. and v.manifest.size()+v.passengers.size()>0)
		embarquer(j,n,Vector3(0.,-10.8,107.),.05)
	j.walker.position=Vector3(0.,-10.8,101.)
	j.camera.position=j.walker.position+Vector3.UP*1.68
	op.use("Rex")
	op.use("Rex")
	op.use("Rex")
	var amis=get_nodes_in_group("rear_transports").filter(func(v):return v.friendly)
	print("APPEL ",amis.size()," ",op.call_mode)
	assert(amis.size()==1)
	var appui=amis[0]
	var soldats=j.guards.filter(func(u):return u.has_meta("appui132b"))
	assert(soldats.size()==4 and appui.passengers.size()==4)
	assert(soldats.all(func(u):return u.gear=="jet" and u.allied and u.deploying and u.propulsion132b))
	embarquer(j,appui.equipe123.coque,Vector3(0.,-10.8,101.),.066)
	var anime:=false
	var avant:=0.
	for i in 340:
		j.actions.age+=.05
		appui._physics_process(.05)
		for u in soldats:
			u._process(.05)
			if u.propulsion132b.en_descente:
				assert(u.propulsion132b.flammes.size()==2 and u.propulsion132b.flammes[0].visible)
				assert(not u.parts[2].transform.is_equal_approx(u.rest[2]))
				anime=true
		if appui.passengers.is_empty() and avant==0.:avant=appui.elapsed
		if appui.has_meta("depart123g"):break
	print("DÉPÔT ",soldats.size()," ",anime," ",appui.elapsed-avant)
	assert(anime and appui.has_meta("depart123g") and appui.elapsed-avant<1.1)
	assert(soldats.all(func(u):return not u.deploying and not u.has_meta("a_bord123") and u.allied and u.health>0.))
	for i in 160:
		appui._physics_process(.05)
		if appui.is_queued_for_deletion():break
	assert(appui.is_queued_for_deletion())
	var v=navs[0].get_parent()
	v.manifest.clear()
	for p in v.passengers:p.unit.health=0.
	v.elapsed=10.
	var jet=j.pilot.cabine123e
	jet.nav=navs[0]
	jet.etape=4
	jet.dedans=true
	for i in 35:v._physics_process(.05)
	assert(not v.has_meta("depart123g") and v.passengers.is_empty())
	jet.dedans=false
	jet.etape=0
	v._physics_process(.05)
	assert(v.has_meta("depart123g") and not jet.nav)
	assert(not jet.disponible(navs[0],j))
	op.frozen=true
	var pause=v.position
	v._physics_process(.5)
	assert(v.position==pause)
	op.frozen=false
	var decollages:=0
	var charge:=false
	rex.position=Vector3(0.,-10.788,109.)
	rex.fuel=0.
	rex.jet_height=0.
	rex.propulsion132b.poser(rex)
	for i in 600:
		var h=rex.jet_height
		var f=rex.fuel
		rex.propulsion132b.avancer(rex,op,.05,true,false,-10.788)
		rex._process(.05)
		if h==0. and rex.jet_height>0.:decollages+=1
		if f<rex.fuel:charge=true
		assert(rex.fuel>=0. and rex.fuel<=12. and rex.jet_height<=2.65)
	assert(decollages>=4 and charge)
	rex.position.z=30.
	for i in 32:rex.propulsion132b.avancer(rex,op,.05,true,true,.012)
	assert(rex.jet_height==0.)
	print("NAVETTES_OK ",mode," REX ",decollages)
	quit()
