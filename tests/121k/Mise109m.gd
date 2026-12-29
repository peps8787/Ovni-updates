extends SceneTree
# Laisser le vrai lanceur 109m traiter la fin du téléchargement simulé.
class Local extends "res://ovni/Depart.gd":
	var adresse:String
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):return FileAccess.get_file_as_bytes(adresse+"/page1.json")
		assert(url.begins_with(SOURCE) and url.get_file()=="121k-Alina.zip")
		return FileAccess.get_file_as_bytes(adresse+"/"+url.get_file())

func _initialize():go.call_deferred()
func go():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre() and d.get_script().source_code.contains("CHRONOS   /   121j"))
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var n=d.atelier109.neurones120
	n.apprendre({"zone":"parvis","amis":20,"ennemis":7},"garde",false)
	assert(n.sauver())
	var h=FileAccess.get_sha256(n.SAUVEGARDE)
	var l=Local.new()
	root.add_child(l)
	l.adresse=OS.get_cmdline_user_args()[0]
	# Passer par le bouton. Attendre aussi l'expiration du minuteur du menu
	# initial (6 secondes avec Play) et vérifier qu'il ne relance rien.
	l.choix.button_pressed=true
	await create_timer(6.2).timeout
	assert(is_instance_valid(l) and current_scene==null)
	print(l.nombre," ",l.statut.text)
	assert(l.nombre==1 and l.relance_requise and l.jouer.text=="Fermer le jeu" and not d.integre())
	for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		var plan=root.get_node(nom).controle()
		assert(not plan.has("avant") and not plan.has("nom"))
	assert(not d.verifier68() and d.verrou)
	assert(h==FileAccess.get_sha256(n.SAUVEGARDE))
	print("RELANCE_REQUISE_OK")
	quit()
