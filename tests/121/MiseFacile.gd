extends SceneTree
# Flux de publication simulé avant diffusion, ou pages publiques téléchargées.
class Local extends "res://ovni/Depart.gd":
	var dossier:String
	var archive:String
	func _finir(m:String)->void:statut.text=m
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):
			return FileAccess.get_file_as_bytes(dossier+"/page"+url.get_slice("&page=",1)+".json")
		assert(url.ends_with("/"+archive) and url.begins_with(SOURCE))
		return FileAccess.get_file_as_bytes(dossier+"/"+archive)
func _initialize():run.call_deferred()
func run():
	await process_frame
	var args:=OS.get_cmdline_user_args()
	var depart:=args[1] if args.size()>1 else "120"
	var menu=root.get_node("DiagnosticTemple47")
	assert(menu.integre() and not menu.actif)
	assert(menu.get_script().source_code.contains('CHRONOS   /   '+depart+'"'))
	if menu.verrou:menu.activer68(false)
	menu.bascule()
	assert(menu.ouvert60())
	var n=menu.atelier109.neurones120
	n.apprendre({"zone":"parvis","amis":20,"ennemis":7},"garde",false)
	assert(n.sauver())
	var h=FileAccess.get_sha256(n.SAUVEGARDE)
	var d=Local.new()
	d.dossier=args[0]
	d.archive=args[2] if args.size()>2 else "121-Alina.zip"
	root.add_child(d)
	var page=1
	while true:
		var data=JSON.parse_string(FileAccess.get_file_as_string(d.dossier+"/page%d.json"%page))
		for v in data:
			for a in v.assets:
				if a.name!=d.archive:d.prefs.set_value(d.cible,a.digest.trim_prefix("sha256:"),"version antérieure")
		if data.size()<100:break
		page+=1
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1 and not menu.integre(),str(d.statut.text))
	for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(not root.get_node(nom).controle().has("avant"))
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.statut.text=="Jeu à jour",str(d.statut.text))
	assert(FileAccess.get_sha256(n.SAUVEGARDE)==h)
	assert(not menu.verifier68() and menu.verrou)
	print("MISE_FACILE_OK ",d.statut.text)
	quit()
