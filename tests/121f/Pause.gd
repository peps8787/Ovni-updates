extends SceneTree
# Notifications Godot simulées, aucune connexion à Termux ou à un appareil.
func _initialize():run.call_deferred()
func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child("Campagne118",true,false).pressed.emit()
	for i in 18:await physics_frame
	var op=current_scene.manual
	assert(d.presence70())
	var c=d.corps70
	var n=c.neurones120
	op.hud.tap("Pause")
	for i in 3:await process_frame
	assert(paused and op.frozen)
	var compte=n.lectures121e
	d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	d._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	d._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	for i in 3:await process_frame
	print("PAUSE ",paused," frozen ",op.frozen," IA ",d.ouvert60()," même contrôleur ",c==d.corps70)
	assert(paused and op.frozen and d.ouvert60() and c==d.corps70 and n.lectures121e==compte)
	op.hud.tap("Pause")
	for i in 3:await process_frame
	assert(not paused and not op.frozen)
	for i in 24:await physics_frame
	assert(n.lectures121e>compte)
	d.urgence()
	assert(not d.ouvert60())
	print("PAUSE_MANUELLE_OK")
	quit()
