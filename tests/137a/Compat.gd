extends SceneTree
# Sur une copie de la 137. Le lanceur, son bouton et son cache sont ceux du projet.
# Seules la liste de publications et la lecture HTTP des ZIP sont simulées.
const STANDARD="137a-Liaison-Alina.zip"
const COMPAT="137a-Compat-121y-bis.zip"
const ATELIER="res://ovni/Atelier109.gd"
const BIS="64216e89db8f857d5fc77f5d7b59f300e07f27aa4824adfca017fd294cf00a0a"
const ID_MAJ="137a-liaison-c7d5aaf349d3"

class Lanceur extends "res://ovni/Depart.gd":
	var dossier:String
	var noms:Array
	func _telecharger(url:String)->PackedByteArray:
		if not url.begins_with(API):
			return FileAccess.get_file_as_bytes(dossier.path_join(url.get_file()))
		var versions=[]
		for nom in noms:
			var chemin=dossier.path_join(nom)
			var sha=FileAccess.get_sha256(chemin)
			var asset={"name":nom,"browser_download_url":SOURCE+"maj-"+sha.left(16)+"/"+nom,
				"size":FileAccess.get_file_as_bytes(chemin).size(),"digest":"sha256:"+sha}
			versions.push_front({"draft":false,"prerelease":false,
				"published_at":"2026-01-%02d"%(versions.size()+1),"assets":[asset]})
		return JSON.stringify(versions).to_utf8_buffer()

func _initialize():run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	if OS.get_environment("TEST_DUO")!="1" or args.size()!=2 or args[1] not in ["121p","121y-bis","deja"]:
		quit(2)
		return
	await process_frame
	var menu=root.get_node("DiagnosticTemple47")
	assert(menu.integre())
	var d=Lanceur.new()
	d.dossier=args[0]
	d.noms=[STANDARD]
	root.add_child(d)
	var bis=args[1]=="121y-bis"
	assert((FileAccess.get_sha256(ATELIER)==BIS)==bis)
	var avant=FileAccess.get_sha256(ATELIER)
	var depart=FileAccess.get_sha256("res://ovni/Depart.gd")
	if bis:
		d.choix.button_pressed=true
		assert(d.nombre==0 and "1 à réessayer" in d.statut.text and BIS in d.statut.text)
		assert(not d._est_installe(ID_MAJ) and menu.integre() and FileAccess.get_sha256(ATELIER)==BIS)
		print("REFUS_121Y_BIS_OK")
		d.choix.button_pressed=false
	d.noms.append(COMPAT)
	d.choix.button_pressed=true
	print("MISE FACILE ",d.statut.text)
	assert(d._est_installe(ID_MAJ) and not "à réessayer" in d.statut.text)
	assert(FileAccess.get_sha256("res://ovni/Depart.gd")==depart)
	if args[1]=="deja":
		assert(d.nombre==0 and menu.integre() and avant==FileAccess.get_sha256(ATELIER))
	else:
		assert(d.nombre==1 and not menu.integre())
		assert(FileAccess.get_sha256("res://.temple_modules/"+ID_MAJ+"/ovni/Atelier109.gd")==avant)
		for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
			var plan=root.get_node(nom).controle()
			assert(not plan.has("avant") and not plan.has("nom"))
	assert(FileAccess.get_sha256(ATELIER)==FileAccess.get_sha256("res://ovni/AtelierSecours109k-137a.dat"))
	assert(FileAccess.get_sha256("res://ovni/Diagnostic47.gd")==FileAccess.get_sha256("res://ovni/Secours109-D137a.dat"))
	# Laisser expirer les minuteurs du lanceur sans ouvrir une scène de jeu.
	d.compteur+=1
	await create_timer(6.1).timeout
	print("COMPAT_OK ",args[1])
	quit()
