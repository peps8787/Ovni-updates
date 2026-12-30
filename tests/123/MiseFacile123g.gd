extends SceneTree
# Copies isolées uniquement. Seul le téléchargement est simulé.
class Local extends "res://ovni/Depart.gd":
	var etat:String
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
	func _finir(m:String)->void:
		etat=m
		print(m)
	func _telecharger(url:String)->PackedByteArray:
		if not url.begins_with(API):return FileAccess.get_file_as_bytes("res://"+url.get_file())
		var versions:=[]
		for nom in ["123f-Tribune.zip","123f-Tribune-Reprise.zip","123g-Parvis.zip","123f-Compat121y.zip","123g-Reprise121y.zip"]:
			var chemin:String="res://"+nom
			var asset={"name":nom,"browser_download_url":SOURCE+"test/"+nom,"size":FileAccess.get_file_as_bytes(chemin).size(),"digest":"sha256:"+FileAccess.get_sha256(chemin)}
			versions.push_front({"draft":false,"prerelease":false,"published_at":"2026-01-0"+str(versions.size()+1),"assets":[asset]})
		return JSON.stringify(versions).to_utf8_buffer()
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	root.add_child(d)
	var id=d._lire_zip("res://123g-Parvis.zip").id
	var nb=0 if d._est_installe(id) else 1 if d._est_installe("123f-tribune-0fba8e0c2504") else 2
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==nb and d._est_installe(id))
	var journal=JSON.parse_string(FileAccess.get_file_as_string("res://.temple_modules/"+id+"/journal.json"))
	for e in journal.files:
		assert(FileAccess.get_sha256("res://"+e.path)==e.after_sha)
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.etat=="Jeu à jour")
	print("MISE_FACILE_OK ",id," ",journal.files.size()," fichiers")
	quit()
