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
			for vue in [5,0]:
				p.cadrer(vue)
				await process_frame
				await RenderingServer.frame_post_draw
				assert(p.cam.global_basis.x.x>.99)
				assert(p.get_node("Littoral/Bromelias").multimesh.instance_count==192)
				root.get_texture().get_image().save_png(args[2].path_join("vue%d.png"%vue))
			for z in [-49.,-78.]:
				p.cam.position=Vector3(0,2.4,z)
				p.cam.look_at(Vector3(0,4.,-105))
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(args[2].path_join("foret%d.png"%int(-z)))
			p.cam.position=Vector3(22,2.1,25)
			p.cam.look_at(Vector3(0,0,33))
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(args[2].path_join("eau.png"))
			p.cadrer(0)
			p.demarrer146()
		else:
			var plan=JSON.parse_string(FileAccess.get_file_as_string(args[1] if branche=="operation" else args[0]))
			plan=plan.get("plan",plan)
			for k in ["abris","vagues","groupes","regles","operation"]:
				if plan.has(k):plan[k]=p.entiers148(plan[k])
			plan.renfort=int(plan.renfort)
			assert(p.valide147(plan))
			p.plan147=plan
			p.afficher148(plan)
			p.tester147()
		var m=p.bataille
		var f=m.front
		if branche!="operation":
			var marche=Vector3(0,0,18)
			for i in 238:marche=f.marcher(marche,Vector3.FORWARD*.5)
			print("TRAVERSEE ",marche)
			assert(marche.distance_to(f.POSTE)<.01)
			assert(p.get_node("Littoral/Sable").mesh.size==Vector2(450,448))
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
