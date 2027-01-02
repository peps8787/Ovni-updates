extends SceneTree
func _initialize():run.call_deferred()
func run():
	var args=OS.get_cmdline_user_args()
	if OS.get_environment("TEST_DUO")!="1" or args.size()!=3:
		quit(2)
		return
	var n=Node.new()
	n.name="ExamenLibre127"
	root.add_child(n)
	for branche in ["plage","alina","operation"]:
		change_scene_to_file("res://iska/Plage.tscn")
		await process_frame
		await process_frame
		var p=current_scene
		p.attente150=-1.
		p.set_process(false)
		p.set_process_input(false)
		p.depart149=1 if branche=="alina" else 2
		if branche=="plage":
			p.demarrer146()
		else:
			var plan=JSON.parse_string(FileAccess.get_file_as_string(args[1] if branche=="operation" else args[0]))
			if branche!="operation":plan=plan.get("plan",plan)
			for k in ["abris","vagues","groupes","regles","operation"]:
				if plan.has(k):plan[k]=p.entiers148(plan[k])
			plan.renfort=int(plan.renfort)
			assert(p.valide147(plan))
			p.plan147=plan
			p.afficher148(plan)
			p.tester147()
		var m=p.bataille
		var f=m.front
		print("MISSION ",branche," ",f.obstacles.size()," obstacles, ",f.tous.size()," unites, ",f.deploiement_ok," ", m.equipe.active)
		assert(f.tous.size()==553 and f.deploiement_ok)
		assert(p.has_node("Littoral/Mangrove") and p.has_node("RenduNacre/Canopée"))
		assert(p.get_node("Littoral").visible==(branche!="operation"))
		if branche!="plage":assert(p.relief148.material_override is ShaderMaterial)
		assert(f.obstacles.size()==21 if branche=="plage" else (f.obstacles.size()==21+p.plan147.abris.size() if branche=="alina" else f.plan.has("operation")))
		for i in 12:m.avancer(.1)
		await process_frame
		await RenderingServer.frame_post_draw
		print("FONCTIONNE ", f.tick, " ",p.get_node("RenduNacre").ombres.visible_instance_count)
		assert(f.tick==12 and p.get_node("RenduNacre").ombres.visible_instance_count>0)
		var sortie=root.get_texture().get_image().save_png(args[2].path_join("jeu_"+branche+".png"))
		assert(sortie==OK)
		current_scene.queue_free()
		await process_frame
		await process_frame
	quit()
