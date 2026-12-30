extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	var args:=OS.get_cmdline_user_args()
	var mode=args[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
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
	assert(op.extraction==null)
	var a=op.soutien188
	var pv=j.pro_hp
	a.basculer(op)
	j.pro_damage(10.)
	assert(j.pro_hp==pv)
	a.basculer(op)
	j.pro_damage(10.)
	assert(j.pro_hp<pv)
	var gardes=j.guards
	var sauve=gardes.duplicate()
	gardes.clear()
	var origine=Vector3(0,30,90)
	var gauche=j.spawn_unit(false,"heavy",Vector3.ZERO)
	var loin=j.spawn_unit(false,"heavy",Vector3.ZERO)
	var ami=j.spawn_unit(true,"heavy",Vector3.ZERO)
	gauche.position=origine+Vector3(2.,0,-40)
	loin.position=origine+Vector3(2.2,0,-80)
	ami.position=origine+Vector3(0.,0,-15)
	assert(a.viser121n(op,origine,Vector3.FORWARD)==loin)
	loin.hide()
	assert(a.viser121n(op,origine,Vector3.FORWARD)==gauche)
	assert(a.viser121n(op,origine,Vector3.BACK)==null)
	a.basculer(op)
	var avant=gauche.health
	a.frappe(op,origine,Vector3.FORWARD,5.)
	assert(gauche.health<avant)
	var mur=StaticBody3D.new()
	mur.collision_layer=4
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(10,10,1)
	mur.add_child(col)
	j.add_child(mur)
	mur.position=origine+Vector3.FORWARD*10.
	await physics_frame
	await physics_frame
	gauche.position=origine+Vector3(2.,0,-40)
	assert(a.viser121n(op,origine,Vector3.FORWARD)==null)
	a.basculer(op)
	gardes.append_array(sauve)
	if mode=="Test188":
		op.hud.tap("Bonus121n")
		op.hud.tap("Aide121n2")
		assert(a.utilises.has(2))
		var nombre=gardes.size()
		a.choisir121n(op,2)
		assert(gardes.size()==nombre)
		for i in [0,1,3,4,5]:a.choisir121n(op,i)
		assert(a.utilises.size()==6)
		a.bonus121n(op,.2)
		for u in gardes:
			if u.allied:u.position.z=65.
		j.walker.position=Vector3(0,0,27)
		op.entered=true
		for i in 5:op.passage121n(.45)
		print("ESCORTE ",op.places121n)
		assert(op.places121n>8)
		assert(gardes.filter(func(u):return u.allied and u.escaped and not u.visible).size()>=op.places121n)
	print("BATAILLE_OK ",mode)
	quit()
