extends SceneTree
# Le lanceur écrit uniquement dans un profil de test neuf.
class Lanceur extends "res://ovni/Depart.gd":
	var bilan=""
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
	func _finir(m:String)->void:bilan=m

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var d=Lanceur.new()
	root.add_child(d)
	d.cible=ProjectSettings.globalize_path("user://refus")
	assert(not DirAccess.dir_exists_absolute(d.cible))
	var fichier=OS.get_cmdline_user_args()[0].path_join("149-Iska-Escouade.zip")
	var paquet=d._lire_zip(fichier)
	paquet.sha=FileAccess.get_sha256(fichier)
	var originaux={}
	for e in paquet.entrees:
		if e.op=="write":continue
		var chemin=d.cible.path_join(e.path)
		assert(DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())==OK)
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path("res://"+e.path),chemin)==OK)
		originaux[chemin]=e.old
		assert(FileAccess.get_sha256(chemin)==e.old)
	d._appliquer50([paquet])
	assert(d.nombre==0 and "Prérequis en attente" in d.bilan)
	for chemin in originaux:assert(FileAccess.get_sha256(chemin)==originaux[chemin])
	var base=d.cible.path_join(".temple_modules").path_join(paquet.requires[0])
	assert(DirAccess.make_dir_recursive_absolute(base)==OK)
	var f=FileAccess.open(base.path_join("journal.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"id":paquet.requires[0],"files":[]}))
	f.close()
	var modifie=d.cible.path_join(paquet.entrees.back().path)
	f=FileAccess.open(modifie,FileAccess.WRITE)
	f.store_string("variante locale")
	f.close()
	originaux[modifie]=FileAccess.get_sha256(modifie)
	d._appliquer50([paquet])
	assert(d.nombre==0 and "Version incompatible" in d.bilan and not d._est_installe(paquet.id))
	for chemin in originaux:assert(FileAccess.get_sha256(chemin)==originaux[chemin])
	print("REFUS_OK • prérequis absent puis dernier script divergent, aucune écriture du paquet")
	quit()
