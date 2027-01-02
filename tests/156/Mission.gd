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
			p.cadrer(5)
			p.zoom(3.)
			assert(p.cam.size==224. and p.cam.global_basis.x.x>.99)
			p.centre=Vector3(0,0,-66)
			p.placer()
			p.interface.hide()
			await photo(args[2],"plan")
			p.interface.show()
			for cote in [-1,1]:
				p.centre=Vector3(cote*156.,0,-180.)
				p.placer()
				assert(p.centre==Vector3(cote*153.,0,-170.))
			p.cadrer(0)
			await photo(args[2],"plage")
			p.interface.hide()
			# Regard vers l'est, avec le ressac à droite.
			p.cam.position=Vector3(-42,2.3,25)
			p.cam.look_at(Vector3(56,1.75,16))
			await photo(args[2],"rivage")
			p.cam.position=Vector3(-112,17,40)
			p.cam.look_at(Vector3(18,1.,4))
			await photo(args[2],"longueur")
			for z in [-49.,-116.,-142.]:
				p.cam.position=Vector3(0,2.4,z)
				p.cam.look_at(Vector3(0,4.,-166))
				await photo(args[2],"foret%d"%int(-z))
			p.interface.show()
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
			var obj=p.rapport148a().legende.objectif_xz
			assert(obj==([11,-30] if branche=="operation" else [0,-163]))
			p.tester147()
		var m=p.bataille
		var f=m.front
		if branche!="operation":
			var marche=Vector3(0,0,18)
			for i in 362:marche=f.marcher(marche,Vector3.FORWARD*.5)
			print("TRAVERSEE ",marche)
			assert(marche.distance_to(f.POSTE)<.01)
			assert(p.get_node("Littoral/Sable").mesh.size==Vector2(920,800))
			assert(f.POSTE==Vector3(0,0,-163))
			var rive=Vector3(-150,0,20)
			for i in 601:rive=f.marcher(rive,Vector3.RIGHT*.5)
			assert(rive==Vector3(150,0,20))
			for i in 601:rive=f.marcher(rive,Vector3.LEFT*.5)
			assert(rive==Vector3(-150,0,20))
			print("PLAGE 300 m, FORET 124 m")
			if branche=="alina":
				var a=m.equipe.membres[0]
				var origine=a.position
				a.position=Vector3(112,0,-12)
				for pas in 600:m.equipe.rejoindre(a,f.POSTE)
				print("EQUIPE ",a.position)
				assert(m.equipe.au_poste())
				a.position=origine
			else:
				var depart=m.position_pilote
				m.position_pilote=Vector3(0,12.5,-38)
				m.hud.axe=Vector2.UP
				for pas in 140:m.deplacer(.1)
				assert(m.distance_poste()<=4.)
				m.position_pilote=Vector3(140,12.5,18)
				m.hud.axe=Vector2.RIGHT
				for pas in 10:m.deplacer(.1)
				assert(m.position_pilote.x==146.)
				m.position_pilote=depart
				m.hud.axe=Vector2.ZERO
		else:
			assert(f.POSTE==Vector3(11,0,-30))
			assert(f.marcher(Vector3(37,0,-38),Vector3(1,0,-1))==Vector3(37,0,-38))
		print("MISSION ",branche," ",f.obstacles.size()," obstacles, ",f.tous.size()," unites, ",f.deploiement_ok," ", m.equipe.active)
		assert(f.tous.size()==553 and f.deploiement_ok)
		assert(p.has_node("Littoral/Mangrove") and p.has_node("RenduNacre/Canopée"))
		assert(p.get_node("Littoral").visible==(branche!="operation"))
		if branche!="plage":assert(p.relief148.material_override is ShaderMaterial)
		assert(f.obstacles.size()==21 if branche=="plage" else (f.obstacles.size()==21+p.plan147.abris.size() if branche=="alina" else f.plan.has("operation")))
		for i in 12:m.avancer(.1)
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
		print("FONCTIONNE ", f.tick, " ",p.get_node("RenduNacre").ombres.visible_instance_count)
		assert(f.tick==12 and p.get_node("RenduNacre").ombres.visible_instance_count>0)
		await photo(args[2],"jeu_"+branche)
		current_scene.queue_free()
		await process_frame
		await process_frame
	quit()

func photo(dossier,nom):
	if DisplayServer.get_name()=="headless":return
	await process_frame
	await RenderingServer.frame_post_draw
	var resultat=root.get_texture().get_image().save_png(dossier.path_join(nom+".png"))
	assert(resultat==OK)
