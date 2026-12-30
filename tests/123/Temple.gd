extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	var bouton=current_scene.find_child(mode,true,false)
	assert(bouton)
	bouton.pressed.emit()
	for i in 16:await physics_frame
	var j=current_scene
	var op=j.manual
	var h=op.hud
	print("MODE ",mode," ",j.scene_file_path," ",h.get_script().resource_path)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 6:await physics_frame
	var base=mode in ["TempleV9","Campagne118"]
	if base:
		var pertes=0
		for u in j.guards:
			if u.allied or u.escaped or u.health<=0 or u.is_general or u.deploying or u.rank>0:continue
			u.take_damage(9999.,-1,"Blaster")
			pertes+=1
			if pertes>=19:break
		print("PERTES ",pertes," PLACES ",op.battle.places116b())
	var total=12 if base else 16
	var vus={}
	var tirs=0
	var cible=null
	var touche=false
	var releve=false
	var terminal=false
	var connus=[]
	var max_bord=0
	var morts=0
	var troupes=[]
	for i in 4600:
		j.pro_hp=100.
		if base and op.choix22:op.decider22(true)
		await physics_frame
		if i%240==0:
			print("T ",i," AGE ",j.actions.age," VOLS ",get_nodes_in_group("rear_transports").size()," TIRS ",tirs," RELEVE ",releve," CIBLES ",vus.size()," MORTS ",morts," SOL ",troupes.size())
			if base:print("BATAILLE ",op.battle.vols31," pertes ",op.battle.pertes116b," places ",op.battle.places116b()," étape ",op.stage," pause ",op.frozen)
		for s in get_nodes_in_group("rear_transports"):
			if not s.equipe123.en_cours:continue
			assert(s.passengers.size()<=12)
			if not s in connus:
				print("RENFORT ",s.landing," ",s.manifest.size()," ",s.equipe123.coque.name," rappel ",s.rappel)
				connus.append(s)
			if not is_instance_valid(connus[0]) or s!=connus[0]:continue
			assert(s.manifest.size()+s.deployed==total)
			var ej=s.equipe123
			tirs=ej.tirs
			max_bord=maxi(max_bord,s.passengers.size())
			for p in s.passengers:
				if not p.has("poste"):continue
				assert(p.unit.deploying and p.unit.has_meta("a_bord123"))
				if not vus.has(p.unit):vus[p.unit]=p.poste
				if p.poste and not touche and tirs>0 and s.deployed>=(8 if mode=="Campagne118" else 12):
					j.camera.look_at(p.unit.centre())
					assert(ej.viser(op,j.camera.position,op.forward())==p.unit)
					var vie=p.unit.health
					var pv=s.hull_hp
					op.gun=true
					for coup in 16:
						op.attack_delay=0.
						op.use("Attaque")
						if p.unit.health<=0:break
					print("TIR JOUEUR ",vie," -> ",p.unit.health," COQUE ",pv," -> ",s.hull_hp)
					assert(p.unit.health<=0 and pv==s.hull_hp)
					morts+=1
					touche=true
				if vus[p.unit] and p.sorti and ej.pertes>0:releve=true
			for u in ej.au_sol:
				if u in troupes:continue
				troupes.append(u)
				assert(not u.deploying and not u.has_meta("a_bord123"))
				if not vus[u] and morts==1:
					u.take_damage(9999.,-1,"Blaster")
					assert(u.health<=0.)
					morts+=1
			if s.deployed==total and s.passengers.is_empty():
				terminal=true
				print("BILAN ",mode," tirs=",tirs," bord=",max_bord," débarqués=",troupes.size()," relève=",releve," tués=",morts," pilotes ",ej.derniers)
				assert(tirs>0 and morts==2 and touche and releve and vus.size()==total and troupes.size()==total-1)
				if s.bonus:assert(op.battle.lost==1 and op.battle.landed==total-1)
				break
		if terminal:break
	assert(terminal)
	d.fin()
	print("VALIDÉ ",mode)
	quit()
