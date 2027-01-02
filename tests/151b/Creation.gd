extends SceneTree
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or FileAccess.file_exists("user://iska147.cfg"):
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	change_scene_to_file("res://iska/Plage.tscn")
	for i in 12:await process_frame
	var p=current_scene
	p.attente150=-1.
	for tour in 2:
		var ancien=p.plan147.duplicate(true)
		p.creation.pressed.emit()
		assert(p.ticket=="local" and p.simulation and p.plan147==ancien)
		assert(p.relief148.is_inside_tree() and p.relief148.multimesh.instance_count>0)
		assert(p.cam.is_position_in_frustum(p.centre))
		assert(p.simulation.plan.abris!=ancien.get("abris",[]))
		assert(p.essai.disabled and p.jouer.disabled and not p.bataille and not p.lecture150.visible)
		p.tester147()
		assert(not p.bataille and p.ticket)
		for i in 1500:
			await process_frame
			if not p.ticket:break
			assert(not p.bataille and p.relief148 and p.essai.disabled)
		assert(not p.ticket and not p.essai.disabled and not p.bataille)
		assert(p.chiffres148(ancien)!=p.chiffres148(p.plan147))
		print("NOUVEAU_OK ",p.plan147.nom)
	var valide=p.plan147.duplicate(true)
	p.creation.pressed.emit()
	p.creation.pressed.emit()
	assert(not p.ticket and p.plan147==valide and not p.bataille)
	p.essai.pressed.emit()
	assert(p.bataille and p.bataille.front.plan==valide)
	print("CREATION_OK • STOP conserve le dernier plan, Test 3D démarre la partie")
	quit()
