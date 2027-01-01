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
	var d=Local.new()
	root.add_child(d)
	var args=OS.get_cmdline_user_args()
	d.base=args[0]
	d.noms=Array(args.slice(1))
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	print("INSTALLATION ",d.nombre," • ",d.bilan)
	assert(d.nombre>0 and not "à réessayer" in d.bilan)
	d.nombre=0
	await d._verifier()
	print("RELANCE ",d.nombre," • ",d.bilan)
	assert(d.nombre==0 and d.bilan=="Jeu à jour")
	var zip=ZIPReader.new()
	assert(zip.open(d.base.path_join("137b-Programme-Termux.zip"))==OK)
	var m=JSON.parse_string(zip.read_file("manifest.json").get_string_from_utf8())
	var dossier="res://.temple_modules/"+m.id+"/"
	var journal=JSON.parse_string(FileAccess.get_file_as_string(dossier+"journal.json"))
	assert(journal.id==m.id and journal.files.size()==m.entries.size())
	var copies=0
	for entree in m.entries:
		var chemin=entree.path
		var lignes=journal.files.filter(func(l):return l.path==chemin)
		assert(lignes.size()==1)
		var somme=FileAccess.get_sha256("res://"+chemin)
		assert(somme==lignes[0].after_sha and somme==entree.get("sha256",entree.get("new")))
		if entree.op=="legacy":
			assert(lignes[0].existed and FileAccess.get_sha256(dossier+chemin)==entree.old)
			copies+=1
		else:assert(not lignes[0].existed)
	zip.close()
	print("JOURNAL_OK ",m.entries.size()," fichiers, ",copies," sauvegardes")
	quit()
