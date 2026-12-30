extends SceneTree
# Profil vierge distinct par scénario. Le dernier garde est neutralisé par
# un allié entre deux pas de mission.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var args:=OS.get_cmdline_user_args()
	var mode=args[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var labo=d.atelier109
	if "relance" in args:
		var b=labo.pression121k.exporter()
		assert(b.victoires_hangar==1 and labo.memoire.d.nombre==1)
		assert(labo.memoire.d.victoires==(0 if "KO" in args else 1))
		assert(b.alina_derniere_victoire==("à terre" if "KO" in args else "en vie"))
		var profil:=ConfigFile.new()
		assert(profil.load("user://progression5.cfg")==OK and profil.get_value("missions","raid"))
		assert(profil.get_value("cubes","temoin")==33)
		var p=labo.neurones120.pilote
		assert(p.exporter121l().motifs.size()==1)
		var son:=AudioStreamWAV.new()
		son.format=AudioStreamWAV.FORMAT_16_BITS
		son.mix_rate=24000
		son.data=FileAccess.get_file_as_bytes("res://play/Echo121L.dat")
		p.entendre121l(son)
		assert(p.signal121l>0.)
		print("RELECTURE_OK ",mode," ",b.alina_derniere_victoire)
		quit()
		return
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 18:await physics_frame
	var j=current_scene
	var op=j.manual
	var c=d.corps70
	assert(op.temple121k() and op.battle and op.siege93 and not op.dev)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 10:await physics_frame
	var profil:=ConfigFile.new()
	profil.set_value("cubes","temoin",33)
	assert(profil.save(op.SAVE)==OK)
	var ici:=Vector3(31,5.75,-27)
	op.entered=true
	j.walker.position=ici
	assert(not op.siege93.zones.has("Hangar"))
	op.mission_step(.1)
	op.end(true)
	assert(not op.finished)
	if op.flux:op.flux.ia_active=true
	op.siege93.tick(.1)
	var gardes:Array=op.siege93.zones.Hangar[0]
	assert(gardes.size()==12)
	var dernier=gardes.pop_back()
	for u in gardes:u.health=0.
	op.mission_step(.1)
	assert(not op.finished and not op.defense121k().pret)
	gardes.append(dernier)
	gardes[0].health=20.
	gardes[0].allied=true
	gardes[1].health=20.
	gardes[1].set_meta("fuite93",true)
	gardes[2].health=20.
	gardes[2].escaped=true
	var autre=op.spawn(ici+Vector3.RIGHT,false)
	var dehors=op.spawn(Vector3.ZERO,false)
	op.mission_step(.1)
	assert(op.defense121k().reste==2 and op.defense121k().but==autre.position)
	assert("2" in op.objective and not op.finished)
	autre.position.y=15.
	op.mission_step(.1)
	op.end(true)
	assert(not op.finished and op.defense121k().reste==1)
	dernier.take_damage(dernier.health+1.,gardes[0].index,"Tir allié")
	assert(dernier.health<=0.)
	assert(op.defense121k().reste==0 and dehors.health>0.)
	op.stage=8
	for hauteur in [0.,15.]:
		j.walker.position=Vector3(31,hauteur,-27)
		op.mission_step(.1)
		op.end(true)
		assert(not op.finished and op.stage==8)
	j.walker.position=ici
	op.stage=0
	op.frozen=true
	op.end(true)
	assert(not op.finished)
	op.frozen=false
	if "defaite" in args:
		j.pro_hp=0.
		op.mission_step(.1)
		op.end(true)
		assert(not op.won)
		op.end(false)
		assert(op.finished and not op.won and labo.pression121k.exporter().victoires_hangar==0)
		print("DEFAITE_OK ",mode)
		quit()
		return
	op.mission_step(.1)
	var duel=op.duel121l
	assert(is_instance_valid(duel) and not op.finished and not op.securise121k())
	var a=duel.boss
	assert(a in op.units and not a.allied and c.hostile(a))
	assert(duel.modele.arme and duel.modele.os.get_bone_count()>=15)
	var rex
	for u in j.guards+op.units:
		if u.is_rex and not u.escaped:rex=u;break
	assert(is_instance_valid(rex))
	rex._process(.1)
	assert(rex in op.units and op.zone121k(rex.position) and j.get_rex()==rex)
	op.call_mode="Rex"
	assert(op.called(rex))
	op.call_mode=""
	var vis=rex.get_node("CapitaineRex")
	assert(vis.os and vis.joints.size()>=13)
	assert(rex.parts[13].visible and not rex.parts[1].visible)
	op.end(true)
	print("TEMPLE ",duel.t," ",j.enemies_static()," ",j.actions.moving," ",duel.son.playing," ",duel.actif," ",c.global_position)
	assert(not op.finished and duel.son.playing and duel.actif)
	if "bis" in args:assert(duel.pilote.signal121l>0.)
	else:assert(duel.pilote.signal121l==0.)
	assert(op.zone121k(c.global_position))
	a.take_damage(9999,-1,"Sabre")
	assert(a.health==650.)
	op.frozen=true
	op.mission_step(.2)
	assert(duel.t<.15)
	op.frozen=false
	for i in 52:op.mission_step(.1)
	assert(not a.entree121l and not op.finished)
	assert(a.position.z> -36.)
	if "bis" in args:
		c.global_position=a.position+Vector3.BACK*3.1
		j.walker.position=a.position+Vector3.BACK*4.8
		for i in 3:
			c.choisir()
		print("Seconde écoute ",c.autonomie," ",c.action," ",c.menace," ",c.situation121," ",duel.pilote.resume121l())
		assert(c.menace==a and c.situation121.son121L>0. and duel.pilote.mesures121l>0)
		print("RECONNAISSANCE_OK ",mode)
		quit()
		return
	a.parade121l=true
	a.take_damage(22,-1,"Tir")
	assert(a.health==650.)
	a.parade121l=false
	op.bullet(a,rex.centre(),22.,rex.index,"Tir")
	assert(a.health==628.)
	var soldat=op.spawn(a.position+Vector3.BACK*2.,true)
	duel.force=true
	duel.frapper([soldat])
	assert(soldat.health<soldat.max_health and soldat.ragdoll)
	if "libre" in args:
		j.walker.position=a.position+Vector3.BACK*1.9
		var pv=j.pro_hp
		for i in 200:
			op.mission_step(.1)
			if op.finished:break
		assert(j.pro_hp<pv or c.vie<100. or rex.health<rex.max_health)
		print("IA_OK ",mode," PV ",j.pro_hp," Alina ",c.vie," Rex ",rex.health)
		quit()
		return
	j.walker.position=a.position+Vector3.BACK*2.
	duel.axe=Vector3.BACK
	duel.force=false
	var avant=j.pro_hp
	duel.frapper([j.walker])
	assert(j.pro_hp<avant)
	if "perdu" in args:
		for i in 8:duel.frapper([j.walker])
		op.mission_step(.1)
		assert(op.finished and not op.won and duel.fini and j.pro_hp<=0.)
		print("PERDU_OK ",mode)
		quit()
		return
	if "KO" in args:
		c.global_position=a.position+Vector3.BACK*1.65
		c.energie=0.
		for i in 10:duel.frapper([c])
		assert(c.vie<=0.)
		op.mission_step(.1)
		assert(not op.finished)
	a.take_damage(9999,rex.index,"Sabre")
	op.mission_step(.1)
	var r=labo.bilan121i().sons121L
	assert(r.motifs.size()==1 and r.derniere_ecoute.mesure>0.)
	print("DUEL_OK ",mode," ",r)

	op.end(false)
	op.end(true)
	assert(op.finished and op.won and j.mission.finished and not j.actions.moving)
	assert(not op.get_node_or_null("Fuite93") and op.stage==0)
	for i in 4:await physics_frame
	assert(labo.pression121k.exporter().victoires_hangar==1)
	assert(labo.memoire.d.nombre==1 and labo.memoire.d.victoires==(0 if "KO" in args else 1))
	print("HANGAR_OK ",mode," ",labo.pression121k.exporter().alina_derniere_victoire)
	quit()
