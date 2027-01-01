extends SceneTree
# Lecture d'un export local sur un profil de test. N'afficher que les comptes.
const Galerie=preload("res://atelier128/Galerie.gd")
const Cartes=preload("res://temple130k/Cartes.gd")
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var args=OS.get_cmdline_user_args()
	var ancien=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var g=Galerie.new()
	g.ouvrir()
	assert(g.numero==0 and not g.erreur)
	for ligne in ancien.journal:
		assert(g.noter(ligne.duplicate(true)))
	var nombre=g.cartes.size()
	assert(nombre==ancien.cartes.size())
	var favoris=g.favoris.duplicate()
	var entree=JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	var ev=Cartes.construire(g,entree,"Qwen 3B","quota")
	assert(ev.has("plan") and g.noter(ev))
	var apres=Galerie.new()
	apres.ouvrir()
	assert(not apres.erreur and apres.cartes.size()==nombre+1 and apres.favoris==favoris)
	for id in ancien.cartes:assert(ancien.cartes[id]==apres.cartes[id])
	print("ARCHIVE_OK • ",nombre," cartes inchangées • ",ancien.journal.size()," événements relus • favoris conservés • une nouvelle carte")
	quit()
