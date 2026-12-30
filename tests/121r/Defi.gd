extends SceneTree

func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	assert(d.verifier68())
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 16:await physics_frame
	var j=current_scene
	var op=j.manual
	assert(d.presence70())
	var c=d.corps70
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 12:await physics_frame
	print("MODE ",mode," ",c.global_position," J ",j.walker.global_position," ",c.action," ",c.autonomie," ",j.enemies_static()," ",op.frozen)
	d.ouvrir114()
	for i in 3:await process_frame
	var p=d.poste114
	assert(p and p.has_node("DefiDroidekas"))
	var ui=p.get_node("DefiDroidekas")
	print("Défi ",ui.bouton.disabled," ",p.texte.text," ",p.size," ",ui.bouton.get_parent().size)
	assert(not ui.bouton.disabled and paused)
	ui.bouton.pressed.emit()
	assert(ui.visible and p.actions.visible)
	var t=ui.terrain
	var groupe=preload("res://regie/Escorte121r.gd")
	var lieu
	for x in [9.,-9.,12.,-12.,7.,-7.,5.,-5.,0.]:
		for z in [99.,96.,102.,94.,105.,109.,92.,111.]:
			var q=Vector3(x,0,z)
			q.y=c.sol(q)
			if q.distance_to(c.global_position)>15.:continue
			if groupe.formation(t,q).size()==5:
				lieu=q
				break
		if lieu!=null:break
	print("LIEU ",lieu," ",t.raison)
	assert(lieu!=null)
	# Vérifier la prévisualisation et la seconde validation avec caméra du jeu.
	var cam=j.camera
	cam.global_position=lieu+Vector3(0,7,5)
	cam.look_at(lieu)
	ui.curseur=cam.unproject_position(lieu)
	ui.actualiser=true
	await physics_frame
	await physics_frame
	print("VUE ",ui.centre," ",ui.places," ",p.statut.text)
	assert(ui.places.size()==5 and not p.validation.disabled)
	p.validation.pressed.emit()
	for i in 2:await physics_frame
	assert(not paused and not p.visible and p.partie!=null)
	var r=p.partie
	assert(r.actifs==5 and r.commandement==null and not r.visuels.modeles[0])
	print("CONTACTS ",r.presents.size())
	assert(j.has_meta("escorte121r") and j.has_meta("cibles_physiques"))
	paused=true
	var a=r.unites[0]
	var b=r.unites[1]
	var q=a.noeud.centre()
	cam.global_position=q+Vector3(0,1.3,3.)
	cam.look_at(q)
	op.assist=false
	op.gun=true
	op.attack_delay=0.
	op.use("Attaque")
	print("TIR ",a.champ," ",a.pv," ",r.carnet.fiche.appui)
	assert(a.champ==12. and a.pv==32.)
	op.attack_delay=0.
	op.use("Attaque")
	assert(a.champ==0. and b.champ==24. and not a.visuel.champ.visible)
	assert(a.barriere.disabled and r.carnet.fiche.ruptures==1)
	a.noeud.take_damage(4.,-107,"Pistolet Alina")
	assert(a.pv==28. and a.noeud.health==28. and r.carnet.fiche.coques==1)
	b.noeud.take_damage(8.,-107,"Pistolet Alina")
	assert(b.pv==32. and b.champ==16. and r.carnet.fiche.absorbes==1)
	for u in r.unites:u.tir=50.
	for i in 61:r.avancer(.1)
	print("RECHARGE ",a.champ," ",a.delai," ",r.carnet.fiche.recharges," ",t.raison)
	assert(a.champ==24. and not a.barriere.disabled)
	assert(not r.carnet.fiche.has("tank"))
	for u in r.unites:u.tir=0.
	paused=false
	for i in 100:await physics_frame
	print("RIPOSTE ",r.carnet.fiche.duels," ",r.carnet.fiche.rafales," ",r.carnet.fiche.degats," ",c.action," ",r.carnet.fiche.cible)
	assert(r.carnet.fiche.duels>0 and r.carnet.fiche.rafales>0)
	for u in r.unites:
		for i in 2:u.noeud.take_damage(50.,-1,"Blaster")
	assert(r.fini=="Zone dégagée" and r.actifs==0)
	for i in 3:await physics_frame
	assert(p.partie==null and not j.has_meta("escorte121r") and not j.has_meta("cibles_physiques") and not j.has_meta("contacts_visibles"))
	d.ouvrir114()
	await process_frame
	print("BILAN ",p.bilan.text)
	assert("Zone dégagée" in p.bilan.text and "Char " not in p.bilan.text)
	var relu=p.journal.get_script().new()
	assert(relu.historique["Droïdekas"].size()==1)
	assert(not ui.bouton.disabled)
	ui.bouton.pressed.emit()
	assert(ui.visible)
	p.arreter()
	assert(not paused and not ui.visible)
	assert(d.verifier68())
	print("DEFI_OK ",mode)
	quit()
