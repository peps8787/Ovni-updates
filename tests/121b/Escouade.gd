extends SceneTree
# Profil vierge dans une copie installée. Les comparaisons ont lieu sans
# frame intermédiaire pour isoler les ordres testés du planificateur du jeu.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var mode=OS.get_cmdline_user_args()[0]
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 16:await physics_frame
	var jeu=current_scene
	var c=d.corps70
	var n=c.neurones120
	var op=jeu.manual
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	for i in 10:await physics_frame
	var ai=jeu.actions.command_ai
	var rex=jeu.get_rex()
	var section=jeu.guards.filter(func(u):return c.recrutable108(u))
	var ennemis=jeu.guards.filter(func(u):return c.hostile(u))
	assert(section.size()>=7 and ennemis.size()>=2 and c.observable121(rex))
	d.ouvrir69()
	var numero:int=d.intervention70
	d.parler69("Observe l’escouade de Rex")
	assert(d.intervention70==numero+1 and c.autonomie=="Rex")
	c.global_position=Vector3(9,-10.8,98)
	rex.global_position=c.global_position+Vector3.RIGHT*2.
	ennemis[0].position=rex.position+Vector3.FORWARD*14.
	ai.allies.rex.order="spread"
	ai.allies.jobs.clear()
	ai.put(rex,rex.position+Vector3.FORWARD*6.)
	for i in 2:
		var u=section[i]
		u.position=rex.position+Vector3.RIGHT*(-2. if i==0 else 2.)
		ai.allies.jobs[u.index]=rex.position+Vector3.RIGHT*(-5. if i==0 else 5.)+Vector3.FORWARD*(7.+i*2.)
		ai.put(u,ai.allies.jobs[u.index])
		ai.target_cache[u.index]=ennemis[0]
	var ordres=ai.orders.duplicate()
	var postes=ai.allies.jobs.duplicate()
	var avant:int=n.observations
	var progres:int=n.cerveau.get("rex_progres",0)
	c.temoins(rex)
	assert(c.vu.Rex.section.soldats.size()==2)
	for u in section.slice(0,2):u.position.z-=1.
	c.observation109.temps+=1.
	c.temoins(rex)
	var f:Dictionary=n.ecole.memoire.spread
	assert(f.succes==1 and f.emplois==0 and f.feu==1.)
	var choix=n.Ecole.new()
	for ordre in n.Ecole.PLANS:
		choix.memoire={ordre:f}
		var action:="repli" if ordre=="back" else ("garde" if ordre=="cover" else "assaut")
		assert(choix.proposer(action,true,"Rex",false)==ordre)
		if ordre=="flank":
			assert(choix.proposer(action,false,"Rex",false)=="")
			assert(choix.proposer(action,true,"Défendre",false)=="")
	assert(f.postes.size()==5 and is_equal_approx(f.postes[0][0],-5.) and is_equal_approx(f.postes[4][1],3.))
	assert(n.pilote.poids.has_all(["protection","espacer","concentrer"]))
	assert(n.observations==avant and n.cerveau.get("rex_progres",0)==progres)
	assert(ordres==ai.orders and postes==ai.allies.jobs)
	# Un seul exécutant, un autre chef, une perte de vue, un ordre
	# manuel et une recrue d'Alina ne doivent pas fournir de leçon.
	var premier=section[0]
	var second=section[1]
	second.hide()
	assert(n.ecole.relever(c,rex,"spread").is_empty())
	second.show()
	ai.put(second,second.position)
	assert(n.ecole.relever(c,rex,"spread").is_empty())
	ai.put(second,postes[second.index])
	op.order=2
	assert(n.ecole.relever(c,rex,"spread").is_empty())
	op.order=0
	c.groupe108[0]=second
	assert(n.ecole.relever(c,rex,"spread").is_empty())
	c.groupe108[0]=null
	ai.allies.rex.order="advance"
	for u in [premier,second]:u.position.z-=1.
	c.observation109.temps+=1.
	c.temoins(rex)
	assert(f.succes==1 and not n.ecole.memoire.has("advance"))
	for u in [premier,second]:u.health-=1.
	c.observation109.temps+=1.
	c.temoins(rex)
	assert(n.ecole.memoire.advance.revers==1 and n.ecole.memoire.advance.postes.is_empty())
	assert(n.ecole.proposer("repli",true,"Rex",true)=="")
	assert(n.sauver())
	var relu=load("res://ovni/NeuronesAlina.gd").new()
	assert(relu.origine=="Sauvegarde locale" and relu.ecole.memoire.spread.succes==1)
	assert(relu.ecole.memoire.advance.revers==1 and relu.ecole.memoire.spread.postes==f.postes)
	var casse=relu.ecole.memoire.duplicate(true)
	casse.spread.postes[2][1]=NAN
	assert(not n.Ecole.valide(casse))
	assert(not n.Ecole.valide({"ordre inconnu":f}))
	# Déplacer Alina et faire pivoter le front d'un quart de tour. Les
	# destinations doivent être relatives à sa nouvelle position et sa cible.
	c.global_position=Vector3(-15,-10.8,104)
	ennemis[0].position=c.position+Vector3.RIGHT*10.
	c.menace=ennemis[0]
	c.action="garde"
	c.vie=100.
	c.percevoir121(Vector2i(12,5),10.)
	for i in 5:
		c.groupe108[i]=section[i+2]
		section[i+2].position=c.position+Vector3.BACK*(i-2)
	c.commander108(1.7)
	assert(c.effectif108==5 and c.groupe121.ordre=="spread" and c.groupe121.postes.size()==5)
	assert(f.emplois==0 and c.groupe121.recus.is_empty())
	for i in 5:
		var u=c.groupe108[i]
		var cible:Vector3=c.position+Vector3.RIGHT*f.postes[i][1]+Vector3.BACK*f.postes[i][0]
		var but:Vector3=op.command_goal(u,jeu.walker.position,ai.destination(u))
		assert(but.is_equal_approx(cible),str([i,but,cible]))
		assert(c.objectif108(u)==but)
		assert(f.emplois==(0 if i==0 else 1))
	assert(ordres==ai.orders and postes==ai.allies.jobs)
	var score:float=f.confiance
	c.groupe108[0].health-=1.
	c.evaluer_groupe121()
	assert(f.confiance<score)
	d.parler69("Bilan Rex")
	assert(d.intervention70==numero+2 and n.bilan_rex121().contains("dispersion • 1 / 0 / 1"))
	d.parler69("Escouade off")
	assert(c.effectif108==0 and not c.objectif108(section[2]).is_finite())
	assert(n.sauver())
	assert(load("res://ovni/NeuronesAlina.gd").new().ecole.memoire.spread.emplois==1)
	print("ESCOUADE_OK ",mode," ",n.bilan_rex121())
	d.fermer69(false)
	d.urgence()
	for i in 6:await process_frame
	quit()
