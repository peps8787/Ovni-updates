extends SceneTree
func _initialize():run.call_deferred()
func run():
	await process_frame
	var opts=OS.get_cmdline_user_args()
	var mode=opts[0]
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 12:await physics_frame
	var j=current_scene
	var op=j.manual
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	var ships=get_nodes_in_group("rear_transports")
	print("PRISE ",ships.size()," ",j.walker.position," ",j.camera.global_transform," ",j.camera.fov," ",j.camera.current)
	for m in ships[0].get_child(0).find_children("*","MeshInstance3D",true,false):
		print("MAT ",m.name," ",m.get_active_material(0).resource_name," ",m.visible)
	for s in ships:print("TRANSPORT ",s.landing," ",s.manifest)
	for i in 9:await process_frame
	for i in 3:
		if i>0:
			for n in (170 if i==1 else 28):
				j.actions.age+=.033
				for s in ships:s._physics_process(.033)
			for k in 4:await process_frame
		print("VUE ",i," ",ships[0].elapsed," ",ships[0].position," ",ships[0].passengers.size()," ",j.camera.global_position)
	quit()
