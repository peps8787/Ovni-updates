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
	var args=OS.get_cmdline_user_args()
	var fichier=args[0].path_join(args[-1] if args.size()>1 else "150-Iska-Navette.zip")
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
	if args.size()==3:
		var premier=args[0].path_join(args[1])
		var initial=d._lire_zip(premier)
		initial.sha=FileAccess.get_sha256(premier)
		assert(initial.id==paquet.id and initial.requires==paquet.requires)
		d._appliquer50([initial])
		assert(d.nombre==0 and "Version incompatible pour play/Controls.gd" in d.bilan)
		var commandes=d.cible.path_join("play/Controls.gd")
		assert(originaux[commandes] in d.bilan and not d._est_installe(paquet.id))
		for chemin in originaux:assert(FileAccess.get_sha256(chemin)==originaux[chemin])
		for e in paquet.entrees:
			if e.op=="write":assert(not FileAccess.file_exists(d.cible.path_join(e.path)))
		f=FileAccess.open(commandes,FileAccess.READ_WRITE)
		f.seek_end()
		f.store_string("# modification locale")
		f.close()
		var locale=FileAccess.get_sha256(commandes)
		d._appliquer50([initial,paquet])
		assert(d.nombre==0 and locale in d.bilan and not d._est_installe(paquet.id))
		assert(FileAccess.get_sha256(commandes)==locale)
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path("res://play/Controls.gd"),commandes)==OK)
		print("REPRISE_52E_OK • refus initial reproduit, version inconnue préservée")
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
