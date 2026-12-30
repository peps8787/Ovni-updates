extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	seed(42351)
	set_meta("operation",mode)
	for flag in ["temple_v9","test53","ztt","zpt4bis","visite","visite92","dev5","global52"]:set_meta(flag,false)
	assert(change_scene_to_file("res://Parvis.tscn")==OK)
	for i in 12:await physics_frame
	var j=current_scene
	var op=j.manual
	var m=op.field
	var b=m.baie123
	print("MODE ",mode," ",m.get_script().resource_path)
	if mode=="iska":
		m.film=""
		m.current=null
		j.camera.make_current()
		op.stage=3
		j.walker.position=Vector3(0,0,-46)
		m.jump(3)
		m.remaining=12
	else:
		m.dismiss()
		if mode=="croiseur":
			m.phase=5
			j.walker.position=m.snap(Vector3(0,0,-20))
			m.tick(.02)
		if mode=="taba":
			op.stage=4
			j.walker.position=m.snap(m.at(26,7))
			m.assault(25,11,8)
		else:
			j.walker.position=m.snap(Vector3(12,0,6))
			assert(b.places.size()==12)
	j.refresh_view()
	j.set_physics_process(false)
	var abattus=0
	var vus={}
	var releve=false
	var gel=false
	for i in 1800:
		j.pro_hp=100.
		if i%6==0:await physics_frame
		op.elapsed+=.01667
		if mode=="iska":m.tick(.01667)
		elif mode=="taba":m.deploy_reserves()
		if not b.places.is_empty() and not gel:
			var p=b.places[0].unit.global_position
			j.static_enemies=true
			b.avancer(op,1.)
			assert(b.places[0].unit.global_position==p)
			j.static_enemies=false
			gel=true
		b.avancer(op,.01667)
		if i%240==0:print("ETAPE ",i," TIRS ",b.tirs," BORD ",b.places.size()," SOL ",b.sol.size()," VUS ",vus.size()," POSITION ",j.camera.global_position)
		for p in b.places:
			if not vus.has(p.unit):vus[p.unit]=p.poste
			if p.poste and b.tirs>0 and abattus==0:
				j.camera.look_at(p.unit.centre())
				var u=b.E.viser(op,j.camera.position,op.forward())
				if u!=p.unit:continue
				op.gun=true
				for tir in 25:
					op.attack_delay=0.
					op.use("Attaque")
					if u.health<=0.:break
				print("POSTE PV ",u.health)
				assert(u.health<=0.)
				abattus=1
			if p.sorti and vus[p.unit] and abattus==2:releve=true
		if not b.sol.is_empty() and abattus==1:
			var u=b.sol.front()
			assert(not u.deploying and not u.has_meta("a_bord123"))
			u.take_damage(9999.,-1,"Blaster")
			assert(u.health<=0.)
			abattus=2
		if vus.size()==(8 if mode=="taba" else 12) and b.places.is_empty():break
	print("BILAN ",mode," soldats=",vus.size()," tirs=",b.tirs," éliminés=",abattus," relève=",releve," encore à bord=",b.places.size())
	assert(vus.size()==(8 if mode=="taba" else 12) and b.tirs>0 and abattus==2 and b.places.is_empty() and releve and gel)
	print("VALIDÉ ",mode)
	quit()
