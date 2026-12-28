extends SceneTree
# Rejoue les pages de Releases et l'archive téléchargées sur GitHub.
class Local extends "res://ovni/Depart.gd":
	var dossier:String
	func _finir(m:String)->void:print(m)
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):
			return FileAccess.get_file_as_bytes(dossier+"/page"+url.get_slice("&page=",1)+".json")
		assert(url.ends_with("/109k-Secours.zip") and url.begins_with(SOURCE))
		return FileAccess.get_file_as_bytes(dossier+"/109k-Secours.zip")
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	root.add_child(d)
	d.dossier=OS.get_cmdline_user_args()[0]
	var page=1
	while true:
		var data=JSON.parse_string(FileAccess.get_file_as_string(d.dossier+"/page%d.json"%page))
		for v in data:
			for a in v.assets:
				if a.name!="109k-Secours.zip":d.prefs.set_value(d.cible,a.digest.trim_prefix("sha256:"),"version antérieure")
		if data.size()<100:break
		page+=1
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1 and FileAccess.file_exists("res://ovni/AtelierSecours109k.gd"))
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0)
	print("MISE_FACILE_OK")
	quit()
