extends SceneTree
# Partie réelle puis contrôles déterministes de la poursuite et des filtres.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 16:await physics_frame
	var j=current_scene
	var op=j.manual
	var c=d.corps70
	var p=d.atelier109.pression121k
	var a=j.actions
	if not a.moving:a.tick(.016,j.walker.position,Vector3.FORWARD,4)
	for i in 215:
		await physics_frame
		# Plus de 40 cm entre deux décisions.
		if i in [51,77,102,124]:j.walker.position.x+=.52
	assert(p.possible() and p.groupe.size()==5 and p.fiche.affectes==5)
	print("VAGUE ",mode," tirs ",p.fiche.tirs," impacts ",p.fiche.impacts," reçus ",p.fiche.ordres_recus," PV ",c.vie)
	assert(p.fiche.tirs>0 and p.fiche.impacts<=p.fiche.tirs and p.fiche.ordres_recus>0)
	assert(c.effectif108>0)
	var u=p.groupe.filter(func(s):return p.disponible(s))[0]
	assert(u.rank==0 and not u.is_general and not u.royal_guard)
	var normal:=Vector3(10,0,45)
	var avant:Vector3=u.position
	u.position=c.position+Vector3(0,0,-12.)
	assert(p.approche(u,normal)!=normal)
	u.deploying=true
	assert(p.approche(u,normal)==normal and not p.tirer(u))
	u.deploying=false
	u.allied=true
	assert(p.approche(u,normal)==normal and not p.tirer(u))
	u.allied=false
	a.command_ai.escorts[u.index]=true
	assert(not p.tirer(u))
	a.command_ai.escorts.erase(u.index)
	op.order=2
	assert(not c.autorisee108() and c.objectif108(c.groupe108[0])==Vector3.INF)
	op.order=0
	var mur:=StaticBody3D.new()
	mur.collision_layer=4
	var bloc:=CollisionShape3D.new()
	bloc.shape=BoxShape3D.new()
	bloc.shape.size=Vector3(5,6,.5)
	mur.add_child(bloc)
	j.add_child(mur)
	mur.global_position=c.global_position+Vector3(0,1,-6)
	for i in 2:await physics_frame
	assert(p.disponible(u))
	assert(j.get_node("Projection").blocked(u.centre()+Vector3.UP*.38,c.global_position+Vector3.UP))
	var tirs:int=p.fiche.tirs
	assert(not p.tirer(u) and p.fiche.tirs==tirs)
	mur.queue_free()
	for i in 2:await physics_frame
	assert(not j.get_node("Projection").blocked(u.centre()+Vector3.UP*.38,c.global_position+Vector3.UP))
	var aide=c.groupe108.filter(func(s):return c.recrutable108(s) and c.degage(s))
	assert(aide.size()>1)
	p.alertes.clear()
	var ripostes:int=p.fiche.ripostes
	p.salve(u,aide[0])
	assert(p.alertes.has(u.get_instance_id()))
	p.salve(aide[0],u)
	assert(p.fiche.ripostes==ripostes)
	p.salve(aide[1],u)
	assert(p.fiche.ripostes==ripostes+1)
	p.salve(u,aide[0])
	p.salve(u,aide[1])
	p.salve(aide[1],u)
	assert(p.fiche.ripostes==ripostes+1)
	c.menace=u
	c.action="repli"
	p.observer()
	assert(c.neurones120.pilote.prudence121k>0.)
	u.position=avant
	print("MUR_ORDRES_ENTRAIDE_OK")
	paused=true
	assert(not p.possible() and not p.tirer(u))
	p.suivre(d,.1)
	assert(p.groupe.is_empty() and c.neurones120.pilote.prudence121k==0.)
	paused=false
	assert(p.historique.size()==1)
	# Simuler l'arrivée de deux lots de renforts pour contrôler le délai
	# et l'exclusion mutuelle sans attendre les pertes de toute la bataille.
	var renforts=j.guards.filter(func(s):return p.ordinaire(s) and not s.ragdoll and not s.suspended)
	assert(renforts.size()>=10)
	for i in 10:renforts[i].set_meta("vague121k",3 if i<5 else 4)
	p.suivre(d,7.)
	assert(p.groupe.is_empty())
	p.suivre(d,1.1)
	assert(p.groupe.size()==5 and p.fiche.vague==4)
	c.autonomie="Observer"
	p.suivre(d,.01)
	assert(p.groupe.is_empty())
	c.autonomie="Libre"
	p.suivre(d,.01)
	p.suivre(d,8.1)
	assert(p.groupe.size()==5 and p.fiche.vague==3)
	op.entered=true
	assert(not p.possible())
	op.entered=false
	c.vie=0.
	assert(not p.possible())
	c.vie=50.
	op.set_meta(&"observation115",true)
	assert(not p.possible())
	op.remove_meta(&"observation115")
	p.basculer()
	assert(not p.actif and p.groupe.is_empty())
	for i in 5:renforts[i].set_meta("vague121k",7)
	p.suivre(d,8.1)
	assert(p.fiche.affectes==0 and not p.tirer(renforts[0]))
	var n:int=p.historique.size()
	d.urgence()
	assert(not p.possible() and p.groupe.is_empty() and a.pression121k==null)
	var relu=p.get_script().new()
	assert(relu.historique.size()==n+1 and not relu.actif and relu.historique.back().tirs==0)
	assert(relu.historique[0].consultations>0 and relu.historique[0].indeterminees>=1)
	print("VAGUES_OK ", mode)
	quit()
