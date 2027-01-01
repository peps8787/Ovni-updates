extends SceneTree
func _initialize():run.call_deferred()
func run():
	await process_frame
	var diagnostic=root.get_node("DiagnosticTemple47")
	var secours=root.get_node("SecoursAlina109")
	print("Gardien ",diagnostic.integre()," secours ",secours.controle().keys())
	assert(diagnostic.integre() and secours.controle().is_empty())
	print("INTEGRITE_OK")
	quit()
