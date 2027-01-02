extends "../137b/banc/Installation.gd"

# Premier catalogue sans le secours, puis les deux ZIP, avec le même cache.
func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var args=OS.get_cmdline_user_args()
	var d=Local.new()
	root.add_child(d)
	d.base=args[0]
	d.noms=[args[1]]
	d.choix.set_pressed_no_signal(true)
	var initial=FileAccess.get_sha256(d.base.path_join(args[1]))
	var cache="user://ovni-"+initial+".zip"
	if args.size()==3:
		await d._verifier()
		assert(d.nombre==0 and "Version incompatible pour play/Controls.gd" in d.bilan)
		assert(FileAccess.get_sha256(cache)==initial)
		print("CACHE_OK • le premier essai a conservé la 150 refusée")
		d.free()
		await super.run()
	else:
		# Sur la version standard, le second ZIP arrive après l'installation.
		await d._verifier()
		assert(d.nombre==1)
		var entree="res://.temple_modules/150-iska-8c3d985e50a5/journal.json"
		var journal=FileAccess.get_file_as_bytes(entree)
		assert(not journal.is_empty())
		d.noms.append("150-Compat-52e.zip")
		d.nombre=0
		await d._verifier()
		assert(d.nombre==0 and d.bilan=="Jeu à jour")
		assert(FileAccess.get_file_as_bytes(entree)==journal)
		print("STANDARD_OK • aucune réinstallation de la 150")
		quit()
