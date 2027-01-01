extends SceneTree
# Profil jetable. Lance l'entrée de menu réelle et les six caméras.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	for service in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(root.get_node(service).controle().is_empty())
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 12:await process_frame
	var menu=current_scene
	var b=menu.find_child("Iska145",true,false)
	assert(b and b.is_visible_in_tree() and not b.disabled)
	for nom in ["Test188","Test188Bis","TempleV9"]:
		assert(menu.find_child(nom,true,false))
	print("MENU_OK ",b.get_path()," ",b.get_global_rect())
	b.pressed.emit()
	for i in 8:await process_frame
	var plage=current_scene
	assert(plage and plage.name=="Iska" and not plage.find_child("Temple",true,false))
	assert(plage.armee.troupes.size()==203 and plage.armee.droides.size()==350)
	assert(plage.armee.lourds.size()==4 and plage.armee.air.size()==3)
	assert(plage.armee.air[0].mesh and plage.armee.air[1].mesh==plage.armee.air[0].mesh)
	assert(plage.get_node("Confederation/Droideka").get_child_count()==29)
	assert(abs(plage.armee.lourds[0].mesh.get_aabb().size.z*plage.armee.lourds[0].scale.z-9.75)<.001)
	plage.interface.figer.pressed.emit()
	var t=plage.temps
	for i in 6:
		plage.interface.choix[i].pressed.emit()
		await process_frame
		assert(plage.index==i and plage.cam.is_current() and plage.temps==t)
		var total=0
		for lot in plage.armee.get_children():
			if lot is MultiMeshInstance3D:
				var m=lot.multimesh
				total+=m.visible_instance_count if m.visible_instance_count>=0 else m.instance_count
		assert(total==553)
		assert(plage.en_plan==(i==5))
		plage.zoom(.95)
		plage.orbite(Vector2(15,9))
	plage.interface.figer.pressed.emit()
	for i in 3:await process_frame
	assert(plage.temps>t)
	plage.interface.retour_menu.pressed.emit()
	for i in 9:await process_frame
	assert(current_scene.find_children("Iska145","Button",true,false).size()==1)
	assert(d.integre())
	print("ISKA_OK • 553 combattants, 4 blindés, 3 appareils, 6 vues, pause, retour, Guardian")
	quit()
