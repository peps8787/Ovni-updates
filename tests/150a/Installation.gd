extends "../137b/banc/Installation.gd"

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var d=Local.new()
	root.add_child(d)
	d.base=OS.get_cmdline_user_args()[0]
	d.noms=["150a-Navette.zip"]
	var paquet=d._lire_zip(d.base.path_join(d.noms[0]))
	var avant={}
	for e in paquet.entrees:avant[e.path]=FileAccess.get_sha256("res://"+e.path)
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1)
	var dossier="res://.temple_modules/"+paquet.id+"/"
	var journal=JSON.parse_string(FileAccess.get_file_as_string(dossier+"journal.json"))
	var copies=0
	for e in paquet.entrees:
		assert(FileAccess.get_sha256("res://"+e.path)==e.new)
		if avant[e.path]==e.new:continue
		assert(FileAccess.get_sha256(dossier+e.path)==avant[e.path])
		copies+=1
	assert(copies==journal.files.size())
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.bilan=="Jeu à jour")
	print("INSTALLATION_OK ",copies," sauvegarde(s) • ",d.bilan)
	quit()
