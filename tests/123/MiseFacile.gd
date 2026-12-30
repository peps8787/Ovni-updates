extends SceneTree
# Profil jetable. Le téléchargement est simulé, le lecteur et l'installation sont ceux du jeu.
class Local extends "res://ovni/Depart.gd":
	var zip:String
	var etat:String
	func _finir(m:String)->void:
		etat=m
		print(m)
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):
			return JSON.stringify([{"draft":false,"prerelease":false,"published_at":"2026-01-01","assets":[{"name":"123-Equipage.zip","browser_download_url":SOURCE+"test/123-Equipage.zip","size":FileAccess.get_file_as_bytes(zip).size(),"digest":"sha256:"+FileAccess.get_sha256(zip)}]}]).to_utf8_buffer()
		assert(url.ends_with("/123-Equipage.zip"))
		return FileAccess.get_file_as_bytes(zip)

func _initialize():run.call_deferred()

func run():
	var d=Local.new()
	root.add_child(d)
	d.zip=OS.get_cmdline_user_args()[0]
	var p=d._lire_zip(d.zip)
	assert(not p.is_empty())
	var sha=FileAccess.get_sha256("res://play/Duel121L.gd")
	assert(d._est_installe("121s-duel-f61718c2"))
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1 and d._est_installe(p.id))
	var journal=JSON.parse_string(FileAccess.get_file_as_string("res://.temple_modules/"+p.id+"/journal.json"))
	for e in journal.files:
		assert(FileAccess.get_sha256("res://"+e.path)==e.after_sha)
	assert(FileAccess.get_sha256("res://play/Duel121L.gd")==sha)
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.etat=="Jeu à jour")
	print("MISE_FACILE_OK ",p.id," ",journal.files.size()," fichiers")
	quit()
