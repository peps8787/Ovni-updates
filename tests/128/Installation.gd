extends SceneTree
# Seul le téléchargement est remplacé. Les vérifications et écritures restent celles du lanceur.
class Local extends "res://ovni/Depart.gd":
	var bilan=""
	var archive
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
		prefs.load(CONFIG)
	func _finir(m:String)->void:bilan=m
	func _telecharger(url:String)->PackedByteArray:
		var p="res://"+archive
		if not url.begins_with(API):return FileAccess.get_file_as_bytes(p)
		var a={"name":archive,"browser_download_url":SOURCE+"test/"+archive,"size":FileAccess.get_size(p),"digest":"sha256:"+FileAccess.get_sha256(p)}
		return JSON.stringify([{"draft":false,"prerelease":false,"published_at":"2026-01-01","assets":[a]}]).to_utf8_buffer()
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	root.add_child(d)
	d.archive=OS.get_cmdline_user_args()[0]
	if d.archive.begins_with("128"):
		var s=root.get_node("ExamenLibre127")
		assert(not s.g.numero)
		assert(s.g.recevoir(JSON.stringify({"note":"Témoin du banc","actions":["carte|temoin|Témoin|vide","depart|1|1","mission|Témoin|Avance","but|b|Fin|atteindre|2|1|1"],"demandes":[],"attendre":600,"fini":true}),100))
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1,d.bilan)
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.bilan=="Jeu à jour",d.bilan)
	print("INSTALLATION_OK ",d.archive," ",d.bilan)
	quit()
