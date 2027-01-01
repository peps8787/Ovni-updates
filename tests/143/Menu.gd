extends SceneTree
# Démarrage avec les vrais autoloads du jeu et les deux jeux de protections.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	for i in 35:await process_frame
	d.ouvrir109()
	d.atelier109.duo117.ouvrir()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 20:await process_frame
	var titre=d.bouton114.get_parent().get_child(0).text
	var version=OS.get_cmdline_user_args()[0]
	assert(titre=="CHRONOS   /   "+version)
	for service in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(root.get_node(service).controle().is_empty())
	assert(e.programmes.size()==3 and e.autorise() and e.acces.is_visible_in_tree())
	e.acces.pressed.emit()
	var p=e.panneau
	p.boutons["Ahsoka"].pressed.emit()
	p.bouton_gestes.pressed.emit()
	var b=p.outils_gestes.get_child(4)
	assert(b.text==("Copier 120B" if version in ["142","143"] else "Copier 32B") and b.is_visible_in_tree())
	assert(e.gestes.size()==(12 if version=="142" else 768))
	if version=="143":
		assert("768 / 768" in p.titre.text)
		p.outils_gestes.get_child(1).pressed.emit()
		assert("1 / 768" in p.titre.text and "Premier" in p.texte.text)
		p.outils_gestes.get_child(0).pressed.emit()
		assert("768 / 768" in p.titre.text)
		b.pressed.emit()
		assert(p.aide140 and "Commande 143 copiée" in p.texte.text)
		p.outils_gestes.get_child(3).pressed.emit()
		assert(not p.aide140 and "Commande locale" in p.texte.text)
		print("NAVIGATION_OK • dernier, premier, dernier, commandes 120B et 3B")
	d.stop()
	assert(not e.autorise())
	print("MENU_OK • ",titre," • Guardian, trois secours, Alina, STOP")
	quit()
