extends SceneTree
# Rejouer les pages publiques entières dans le lanceur du jeu. Le profil de
# test connaît les publications antérieures. Le dossier 147 reste en lecture.
class Catalogue extends "res://ovni/Depart.gd":
	var bilan=""
	var dossier=""
	var demandes=0
	var pages=0
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
	func _finir(m:String)->void:bilan=m
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):
			pages+=1
			var donnees=FileAccess.get_file_as_bytes(dossier.path_join(url.get_slice("page=",2)+".json"))
			for version in JSON.parse_string(donnees.get_string_from_utf8()):
				for a in version.assets:
					if a.name!="148-Atelier-Iska.zip":
						prefs.set_value(cible,str(a.get("digest","")).trim_prefix("sha256:"),"déjà connu")
			return donnees
		assert(url==SOURCE+"maj-74c68e8f28b28c85/148-Atelier-Iska.zip")
		demandes+=1
		return FileAccess.get_file_as_bytes(dossier.path_join(url.get_file()))

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var d=Catalogue.new()
	root.add_child(d)
	d.dossier=OS.get_cmdline_user_args()[0]
	d.cible=ProjectSettings.globalize_path("user://catalogue")
	assert(not DirAccess.dir_exists_absolute(d.cible))
	var paquet=d._lire_zip(d.dossier.path_join("148-Atelier-Iska.zip"))
	for e in paquet.entrees:
		var chemin=d.cible.path_join(e.path)
		assert(DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())==OK)
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path("res://"+e.path),chemin)==OK)
	var base=".temple_modules/"+paquet.requires[0]
	assert(DirAccess.make_dir_recursive_absolute(d.cible.path_join(base))==OK)
	var journal=base+"/journal.json"
	assert(DirAccess.copy_absolute(ProjectSettings.globalize_path("res://"+journal),d.cible.path_join(journal))==OK)
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	assert(d.nombre==1 and d.demandes==1 and d._est_installe(paquet.id),d.bilan)
	for e in paquet.entrees:assert(FileAccess.get_sha256(d.cible.path_join(e.path))==e.new)
	var pages=d.pages
	d.nombre=0
	await d._verifier()
	assert(d.nombre==0 and d.demandes==1 and d.bilan=="Jeu à jour",d.bilan)
	print("CATALOGUE_OK • ",pages," pages publiques • une installation puis ",d.bilan)
	quit()
