extends SceneTree
# La navigation et les tirs empruntent la même voie que les commandes tactiles.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	change_scene_to_file("res://iska/Plage.tscn")
	for i in 6:await process_frame
	var p=current_scene
	p.set_process(false)
	p.bouton149.pressed.emit()
	p.choix149.pressed.emit()
	p.essai.pressed.emit()
	var m=p.bataille
	await process_frame
	var f=m.front
	assert(m.mode==m.Mode.SOL and not m.dehors)
	for i in 2900:
		if i%160==0:
			print("PIED ",f.horloge,"s • ",f.morts," KO • ",f.chars," • ",m.vie," PV • ",m.position_pilote)
			await process_frame
		var but=Vector3(0,0,clampf(7.-f.morts*.081,-22.,7.)) if not m.pret() else f.POSTE
		var delta=but-m.position_pilote
		delta.y=0.
		var local=delta.rotated(Vector3.UP,-m.lacet)
		m.hud.axe=Vector2(local.x,local.z).limit_length() if local.length()>1. else Vector2.ZERO
		m.hud.feu=not m.pret()
		if not m.pret() and i%3==0:
			var cible=m.chercher(-m.regard().z,true)
			if cible!=null:m.guider()
			else:m.orienter(Vector2(155,(m.inclinaison+.09)/.0036))
		if m.vie<68 and m.pouvoirs.energie>=24 and m.pouvoirs.recharge<=0.:m.pouvoirs.utiliser(5)
		m.avancer(.1)
		if m.fin:break
	print("FIN_PIED ",m.issue," ",f.horloge," ",f.morts," ",f.pertes," ",m.equipe.impacts," ",m.position_pilote)
	assert(m.issue=="Victoire" and f.morts==350 and m.equipe.impacts[1]>0 and m.mode==m.Mode.SOL)
	print("PIED_OK • départ, progression et capture au sol")
	quit()
