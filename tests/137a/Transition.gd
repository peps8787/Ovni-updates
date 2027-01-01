extends SceneTree
# Réponse locale avec les mêmes ZIP et le même ordre de publication que Mise facile.
class Local extends "res://ovni/Depart.gd":
	var bilan=""
	var noms=[]
	var base=""
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
		prefs.load(CONFIG)
	func _finir(m:String)->void:bilan=m
	func _telecharger(url:String)->PackedByteArray:
		if not url.begins_with(API):return FileAccess.get_file_as_bytes(base.path_join(url.get_file()))
		var versions:=[]
		for nom in noms:
			var chemin=base.path_join(nom)
			var asset={"name":nom,"browser_download_url":SOURCE+"test/"+nom,"size":FileAccess.get_file_as_bytes(chemin).size(),"digest":"sha256:"+FileAccess.get_sha256(chemin)}
			versions.push_front({"draft":false,"prerelease":false,"published_at":"2026-01-%02d"%(versions.size()+1),"assets":[asset]})
		return JSON.stringify(versions).to_utf8_buffer()
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var menu=root.get_node("DiagnosticTemple47")
	assert(menu.integre())
	var d=Local.new()
	root.add_child(d)
	var args=OS.get_cmdline_user_args()
	d.base=args[0]
	d.noms=Array(args.slice(1))
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	print("INSTALLATION ",d.nombre," • ",d.bilan)
	assert(d.nombre==d.noms.size())
	assert(not menu.integre())
	for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		var plan=root.get_node(nom).controle()
		assert(not plan.has("avant") and not plan.has("nom"))
	d.nombre=0
	await d._verifier()
	print("RELANCE ",d.nombre," • ",d.bilan)
	assert(d.nombre==0 and d.bilan=="Jeu à jour")
	print("TRANSITION_OK")
	quit()
