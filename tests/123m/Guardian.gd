extends SceneTree
# Test négatif uniquement sur une copie de 123k avec Autonomie différent du secours.
func _initialize():run.call_deferred()
func run():
	var d=root.get_node("DiagnosticTemple47")
	var auto=root.get_node("AnalyseCombat123m")
	var nom="res://ovni/Autonomie107.gd"
	var sha=FileAccess.get_sha256(nom)
	for i in 12:await process_frame
	assert(not d.integre() and not d.ouvert60())
	assert(not auto.tache and not auto.bilans and not FileAccess.file_exists(auto.FICHIER))
	assert(sha==FileAccess.get_sha256(nom))
	print("OK Guardian • aucune écriture ni réactivation")
	quit()
