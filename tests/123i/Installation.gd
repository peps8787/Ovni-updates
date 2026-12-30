extends SceneTree
class Local extends "res://ovni/Depart.gd":
	var bilan=""
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
	func _finir(m:String)->void:bilan=m
	func _telecharger(url:String)->PackedByteArray:
		if not url.begins_with(API):return FileAccess.get_file_as_bytes("res://"+url.get_file())
		var versions:=[]
		for nom in ["123-Equipage.zip","123b-Navettes-BC.zip","123c-Observation.zip","123d-Observer.zip","123e-Jetpack.zip","123f-Tribune.zip","123f-Tribune-Reprise.zip","123g-Parvis.zip","123f-Compat121y.zip","123g-Reprise121y.zip","123h-Alina.zip","123i-Embarquement.zip"]:
			var chemin:String="res://"+nom
			if not FileAccess.file_exists(chemin):continue
			var asset={"name":nom,"browser_download_url":SOURCE+"test/"+nom,"size":FileAccess.get_file_as_bytes(chemin).size(),"digest":"sha256:"+FileAccess.get_sha256(chemin)}
			versions.push_front({"draft":false,"prerelease":false,"published_at":"2026-01-%02d"%(versions.size()+1),"assets":[asset]})
		return JSON.stringify(versions).to_utf8_buffer()
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	root.add_child(d)
	# Les sauvegardes restent dans un HOME de test. Vérifier aussi un fichier existant.
	var save="user://progression5.cfg"
	if not FileAccess.file_exists(save):
		var f=FileAccess.open(save,FileAccess.WRITE)
		f.store_string("[cubes]\niska=true\n")
		f.close()
	var temoin=FileAccess.get_sha256(save)
	var h="123h-diagnostic-1fd7b49e876c"
	var classique=d._est_installe(h)
	var module=d._lire_zip("res://123i-Embarquement.zip")
	assert(module.requires==[h] and not d._est_installe(module.id))
	var gardes=["maps/Temple.tscn","origine119/Test188.tscn","renfort123/B.dat","renfort123/C.dat","ovni/Depart.gd"]
	if classique:gardes+=["project.godot","play/Duel121L.gd","v188bis/Mission.gd","alina123h/Journal.gd"]
	else:
		assert(FileAccess.get_sha256("res://play/Duel121L.gd")=="dfe56cf8c838940ac58644856c39874b83a7153f90e9ad4a60fbf224d099907d")
	var avant={}
	for p in gardes:
		avant[p]=FileAccess.get_sha256("res://"+p)
		assert(avant[p]!="")
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	print("INSTALLATION ",d.nombre," ",d.bilan," ",module.id)
	assert(d.nombre==(1 if classique else 4) and d._est_installe(module.id) and d._est_installe(h))
	var fiches=JSON.parse_string(FileAccess.get_file_as_string("res://.temple_modules/"+module.id+"/journal.json")).files
	assert(fiches.size()>=9)
	d.nombre=0
	await d._verifier()
	print("RELANCE ",d.nombre," ",d.bilan)
	assert(d.nombre==0 and d.bilan=="Jeu à jour")
	for fiche in fiches:
		assert(fiche.path.begins_with("origine119/") or fiche.path.begins_with("embarquement123i/"))
		assert(FileAccess.get_sha256("res://"+fiche.path)==fiche.after_sha)
	for p in gardes:assert(avant[p]==FileAccess.get_sha256("res://"+p))
	assert(temoin==FileAccess.get_sha256(save))
	print("VALIDÉ • intégrité et sauvegarde • ",fiches.size()," scripts")
	quit()
