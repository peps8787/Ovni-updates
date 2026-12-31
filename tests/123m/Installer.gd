extends SceneTree
# Banc local sur projet jetable, démarrage avec le lanceur du jeu.
class Local extends "res://ovni/Depart.gd":
	var bilan=""
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
	func _finir(m:String)->void:bilan=m
	func _telecharger(url:String)->PackedByteArray:
		var p=OS.get_cmdline_user_args()[0]
		if not url.begins_with(API):return FileAccess.get_file_as_bytes(p)
		var a={"name":p.get_file(),"browser_download_url":SOURCE+"test/"+p.get_file(),"size":FileAccess.get_file_as_bytes(p).size(),"digest":"sha256:"+FileAccess.get_sha256(p)}
		return JSON.stringify([{"draft":false,"prerelease":false,"published_at":"2026-01-01","assets":[a]}]).to_utf8_buffer()
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	root.add_child(d)
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1)
	assert(FileAccess.get_file_as_string("res://project.godot").count("AnalyseCombat123m=")==1)
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.bilan=="Jeu à jour")
	print("OK Mise facile ",d.bilan)
	quit()
