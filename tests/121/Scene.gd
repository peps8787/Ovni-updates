extends SceneTree

func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	assert(d.verifier68())
	if d.actif!=(mode!="OFF"):d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	var bouton=current_scene.find_child("Campagne118" if mode=="OFF" else mode,true,false)
	assert(bouton)
	bouton.pressed.emit()
	for i in 16:await physics_frame
	var jeu=current_scene
	assert(jeu and jeu.manual and jeu.manual.temple_v9 and not jeu.manual.visite92)
	if mode in ["Campagne118","OFF"]:
		assert(get_meta("collecte118") and get_meta("ia_campagne120")==d.actif)
	if mode=="OFF":
		assert(not d.presence70())
		print("OBSERVATION_OK")
		quit()
		return
	assert(d.presence70())
	var c=d.corps70
	var n=d.atelier109.neurones120
	assert(n and c.neurones120==n)
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	assert(jeu.actions.moving)
	for i in 180:
		await physics_frame
		if c.effectif108==5 and i>=105:break
	print(mode," en jeu ",c.global_position," ",c.action," ",c.plan108," ",c.effectif108," ",n.bilan())
	assert(n.pilote.comptes.has("Action") and n.pilote.comptes.has("Déplacement"))
	assert(c.effectif108>0 and n.pilote.comptes.has("Formation"))
	var suivis=0
	for u in c.groupe108:
		if not is_instance_valid(u):continue
		var but=c.objectif108(u)
		if not but.is_finite():continue
		if mode=="Test188":assert(jeu.manual.poste_alina121(u)==but)
		else:assert(jeu.manual.poste108(u)==but)
		suivis+=1
	assert(suivis>0)
	var ennemi
	for u in jeu.guards:
		if c.hostile(u):
			ennemi=u
			break
	assert(ennemi)
	ennemi.global_position=c.global_position+Vector3(0,0,-6.)
	c.decision=0.
	for i in 5:await physics_frame
	print(mode," contact ",c.action," ",c.intention," ",c.danger," ",c.autonomie," ",n.pilote.derniers)
	assert(n.pilote.comptes.has("Cible") and n.pilote.comptes.has("Arme"))
	c.vie=18.
	c.decision=0.
	for i in 2:await physics_frame
	assert(c.action=="repli" and n.pilote.comptes.has("Repli") and not c.zone_tir)
	c.ordre107("escouade off","")
	assert(c.effectif108==0)
	c.ordre107("ne combats pas","")
	for i in 4:await physics_frame
	assert(not c.permis() and not c.lame.visible and not c.pistolet.visible)
	c.ordre107("attends","")
	for i in 3:await physics_frame
	assert(c.direction==Vector3.ZERO and c.action=="halte")
	d.urgence()
	for i in 3:await physics_frame
	assert(not d.ouvert60() and not d.presence70())
	print("SCENE_OK ",mode)
	quit()
