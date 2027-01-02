extends "../137b/banc/Installation.gd"

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var d=Local.new()
	root.add_child(d)
	d.base=OS.get_cmdline_user_args()[0]
	d.noms=["150-Iska-Navette.zip","150-Compat-52e.zip","150a-Navette.zip"]
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	print("AVANT ",d.bilan)
	assert(d.nombre==0 and "2 à réessayer" in d.bilan and "f5a165ef" in d.bilan)
	d.noms.insert(2,"150-Compat-121y.zip")
	await d._verifier()
	print("APRES ",d.bilan)
	assert(d.nombre==2 and not "à réessayer" in d.bilan)
	for nom in d.noms.slice(2):
		var paquet=d._lire_zip(d.base.path_join(nom))
		assert(d._est_installe(paquet.id))
		for e in paquet.entrees:
			if nom=="150-Compat-121y.zip" and e.path=="origine119/play/Controls.gd":continue
			assert(FileAccess.get_sha256("res://"+e.path)==e.get("new",e.get("sha256")))
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.bilan=="Jeu à jour")
	print("FILE_OK ",d.bilan)
	quit()
