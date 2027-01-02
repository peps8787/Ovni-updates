extends SceneTree
# Un profil temporaire distinct par exécution. Aucun accès à Termux.
func _initialize():run.call_deferred()

func ouvrir():
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 12:await process_frame
	current_scene.find_child("Iska145",true,false).pressed.emit()
	for i in 12:await process_frame
	return current_scene

func run():
	if OS.get_environment("TEST_DUO")!="1" or FileAccess.file_exists("user://iska147.cfg"):
		quit(2)
		return
	var dl=OS.get_environment("HOME").path_join("Downloads")
	assert(not DirAccess.dir_exists_absolute(dl))
	assert(DirAccess.make_dir_recursive_absolute(dl)==OK)
	var p=await ouvrir()
	var bouton=p.interface.get_node("ExportIska")
	assert(bouton.text=="Export JSON" and bouton.disabled and p.rapport148a().is_empty())
	bouton.pressed.emit()
	assert(DirAccess.get_files_at(dl).is_empty())
	var paire=[[5,65,4,8,2,3],[-5,85,2,7,3,4]]
	var plan={"nom":"Écume","renfort":18,"vagues":[paire,paire,paire]}
	var autre=plan.duplicate(true)
	autre.nom="Marée"
	autre.renfort=21
	var cfg=ConfigFile.new()
	cfg.set_value("iska","plan",plan)
	cfg.set_value("iska","meilleur",autre)
	cfg.set_value("iska","teste",autre)
	cfg.set_value("iska","bilan",[123,10,57,9,2,0])
	cfg.set_value("iska","banc148a",[autre,[2,194,41,297,100,3,1]])
	cfg.set_value("iska","inconnu","NE_PAS_EXPORTER")
	assert(cfg.save("user://iska147.cfg")==OK)
	var avant=FileAccess.get_sha256("user://iska147.cfg")
	p=await ouvrir()
	assert(p.record.visible and not p.export_json.disabled and p.export_json.is_visible_in_tree())
	for taille in [Vector2i(1280,720),Vector2i(1920,864)]:
		root.size=taille
		await process_frame
		var b=p.export_json.get_global_rect()
		assert(p.interface.get_global_rect().encloses(b))
		for autre_bouton in p.interface.get_children():
			if autre_bouton is Button and autre_bouton!=p.export_json:
				assert(not autre_bouton.get_global_rect().intersects(b))
	for i in 2:
		p.export_json.pressed.emit()
		assert("Téléchargements" in p.info.text,p.info.text)
		assert(DirAccess.get_files_at(dl).size()==i+1)
	for nom in DirAccess.get_files_at(dl):
		assert(nom.begins_with("Iska_Alina_") and nom.ends_with(".json"))
		var texte=FileAccess.get_file_as_string(dl.path_join(nom))
		assert(not "NE_PAS_EXPORTER" in texte and not "Marée" in texte)
		var doc=JSON.parse_string(texte)
		assert(doc.format=="OVNI-Iska-1" and doc.plan.nom=="Écume" and doc.plan.size()==3)
		assert(doc.effectifs_adverses[2]==115 and doc.test_3d==null and doc.banc_3d==null)
	assert(FileAccess.get_sha256("user://iska147.cfg")==avant)
	var premier=p.enregistrer148a(dl,"essai","premier")
	var second=p.enregistrer148a(dl,"essai","deuxième")
	assert(premier!=second and FileAccess.get_file_as_string(premier)=="premier")
	p.record.pressed.emit()
	assert(p.rapport148a().banc_3d.essai_retenu==2 and p.rapport148a().test_3d.tirs_joueur==9)
	assert(DirAccess.rename_absolute(dl,dl+"_ancien")==OK)
	p.export_json.pressed.emit()
	await process_frame
	var dialogue=p.interface.find_children("*","AcceptDialog",false,false)
	assert(dialogue.size()==1 and dialogue[0].visible)
	var fichier=dialogue[0].dialog_text.split("\n")[-1]
	assert(FileAccess.file_exists(fichier))
	var exporte=JSON.parse_string(FileAccess.get_file_as_string(fichier))
	assert(exporte.plan.nom=="Marée" and exporte.meilleur_plan and exporte.test_3d.adversaires_elimines==123)
	dialogue[0].hide()
	await process_frame
	await process_frame
	assert(p.interface.find_children("*","AcceptDialog",false,false).is_empty())
	print("EXPORT_OK • deux formats d’écran, archives 147, UTF-8, hors ligne, noms distincts, bilan du bon projet et dossier de secours")
	quit()
