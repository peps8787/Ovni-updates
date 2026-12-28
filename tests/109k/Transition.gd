extends "res://Installer.gd"
func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre() and d.position62.get_parent().get_child(0).get_child(0).text.contains("109i"))
	if d.verrou:d.activer68(d.raison!=d.OFF)
	assert(d.verifier68())
	super.run()
	assert(not d.verifier68() and d.verrou)
	d.panneau.show()
	d.activer68(true)
	print(d.position62.get_parent().get_child(0).get_child(0).text," | ",d.position62.text," | ",d.etat.text)
	assert(d.position62.text.contains("Atelier109.gd") and d.verrou)
	var g=root.get_node_or_null("SecoursAtelier109k")
	if g:
		g.actualiser()
		assert(g.info.text.contains("109j") and not g.bouton.visible and not g.copier())
		assert(d.etat.text.contains("mémoire") and d.verrou)
		print("RELANCE_OK ",g.info.text)
	assert(FileAccess.get_sha256("res://ovni/Diagnostic47.gd")!=d.get_script().source_code.sha256_text())
	print("TRANSITION_OK")
