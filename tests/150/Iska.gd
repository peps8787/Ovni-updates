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
	assert(d.verifier68())
	change_scene_to_file("res://iska/Plage.tscn")
	for i in 12:await process_frame
	var p=current_scene
	for i in 1450:
		await process_frame
		if p.attente150<0 and not p.ticket:break
	print("TEST LOCAL ",p.info.text," ",p.historique150)
	assert(p.plan147 and p.rapport148a().moteur=="Alina locale" and p.mesures148[0]==0)
	p.rapport150()
	var texte=p.lecture150.get_child(0).get_child(0).text
	assert("VAGUE 3" in texte and "BANC 90" in texte)
	p.lecture150.hide()
	var premier=p.plan147.duplicate(true)
	p.preparer150()
	p.ticket="a".repeat(32)
	p.tour148=1
	p.conclure148(3,"Format refusé")
	assert(p.ticket=="local" and p.simulation and p.plan147==premier)
	p.creation.pressed.emit()
	assert(not p.ticket and not p.simulation and p.plan147==premier)
	p.choix149.pressed.emit()
	p.essai.pressed.emit()
	var m=p.bataille
	assert(m.front.plan==premier and m.soins150.size()==2)
	m.position_pilote=m.soins150[0].position
	m.vie=40.
	m.pouvoirs.energie=20.
	m.soigner150()
	m.soigner150()
	assert(m.vie==70. and m.pouvoirs.energie==60.)
	print("LOCAL_OK • trois vagues, journal, repli sur refus, STOP et soins à usage unique")
	quit()
