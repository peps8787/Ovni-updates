extends SceneTree
# Flux de publication simulé avant diffusion, ou pages publiques téléchargées.
class Local extends "res://ovni/Depart.gd":
	var dossier:String
	const ZIP := ["121e-Alina.zip","121f-Alina.zip"]
	func _finir(m:String)->void:statut.text=m
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):
			return FileAccess.get_file_as_bytes(dossier+"/page"+url.get_slice("&page=",1)+".json")
		assert(url.begins_with(SOURCE) and url.get_file() in ZIP)
		return FileAccess.get_file_as_bytes(dossier+"/"+url.get_file())
func _initialize():run.call_deferred()
func run():
	await process_frame
	var args:=OS.get_cmdline_user_args()
	var depart:="121d"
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
	root.add_child(d)
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==2 and not menu.integre(),str(d.statut.text))
	for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(not root.get_node(nom).controle().has("avant"))
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.statut.text=="Jeu à jour",str(d.statut.text))
	assert(FileAccess.get_sha256(n.SAUVEGARDE)==h)
	assert(not menu.verifier68() and menu.verrou)
	print("MISE_FACILE_OK ",d.statut.text)
	quit()
