extends SceneTree
# Faire tourner uniquement sur un profil temporaire. Dégâts et horloge simulés.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	var bouton=current_scene.find_child("Test188Bis",true,false)
	assert(bouton and "V188 bis" in bouton.text)
	bouton.pressed.emit()
	for i in 12:await physics_frame
	var j=current_scene
	var op=j.manual
	j.set_physics_process(false)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	op.entered=true
	op.stage=3
	for i in 35:op.preparer_front()
	op.mobiliser(0)
	j.walker.position=Vector3(0,0,-52)
	op.mission_step(.1)
	print("ETAPE ",op.stage," ACTIVES ",op.activations," RESERVE ",op.reserve_bis)
	for u in op.ennemis():u.health=0.
	j.walker.position=Vector3(0,0,-18)
	assert(op.activations==[45,50] and op.reserve_bis==88)
	for i in 7:op.completer(op.ennemis().size())
	assert(op.reserve_bis==38)
	var lot=op.ennemis()
	print("LOT ",lot.size()," RESERVE ",op.reserve_bis)
	for i in 550:
		op.elapsed+=.065
		for u in lot:
			u.marcher(.065)
	var loin=lot.filter(func(u):return u.position.distance_to(j.walker.position)>14.)
	print("LOIN ",loin.size()," sur ",lot.size())
	assert(loin.is_empty())
	for u in loin.slice(0,7):print("BLOC ",u.home," -> ",u.position," pas ",u.pas," ",u.chemin.slice(0,6))
	quit()
