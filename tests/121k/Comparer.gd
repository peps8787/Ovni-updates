extends SceneTree
# Deux profils de départ identiques et distincts. Aucune téléportation,
# intervention du joueur, création de soldat ou modification des PV.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var args:=OS.get_cmdline_user_args()
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var labo=d.atelier109
	var p=labo.pression121k
	if p.actif!=(args[1]=="ON"):p.basculer()
	var avant:int=labo.neurones120.observations
	var nb:int=p.historique.size()
	seed(121188)
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child(args[0],true,false).pressed.emit()
	for i in 16:await physics_frame
	var j=current_scene
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 1620:
		await physics_frame
		if i%300==299:print("ETAPE ",i+1," ",p.fiche.get("tirs",0)," ",labo.neurones120.observations-avant)
		if p.historique.size()>nb or j.manual.finished:break
	var avant_stop:int=labo.neurones120.observations
	d.urgence()
	assert(p.historique.size()>nb)
	var f=p.historique.back()
	assert(f.menace==(args[1]=="ON") and (f.menace or f.tirs==0))
	print("ESSAI_OK ",f.resume," • consultations ",f.consultations," • nouveaux depuis l’ouverture ",avant_stop-avant)
	quit()
