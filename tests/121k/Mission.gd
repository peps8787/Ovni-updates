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
	if "KO" in args:
		c.vie=0.
		c.conclure107()
	op.mission_step(.1)
	op.mission_step(.1)
	op.end(false)
	op.end(true)
	assert(op.finished and op.won and j.mission.finished and not j.actions.moving)
	assert(not op.get_node_or_null("Fuite93") and op.stage==0)
	for i in 4:await physics_frame
	assert(labo.pression121k.exporter().victoires_hangar==1)
	assert(labo.memoire.d.nombre==1 and labo.memoire.d.victoires==(0 if "KO" in args else 1))
	print("HANGAR_OK ",mode," ",labo.pression121k.exporter().alina_derniere_victoire)
	quit()
