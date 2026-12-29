extends SceneTree
# Test isolé dans une copie installée. Les déplacements de Rex sont contrôlés.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	for cle in ["temple_v9","test53","ztt","zpt4bis"]:set_meta(cle,true)
	for cle in ["visite92","dev5","global52","collecte118"]:set_meta(cle,false)
	set_meta("operation","ztt")
	assert(change_scene_to_file("res://origine119/Test188.tscn")==OK)
	for i in 16:await physics_frame
	var jeu=current_scene
	var c=d.corps70
	var n=c.neurones120
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	for i in 10:await physics_frame
	var rex=jeu.get_rex()
	var commandement=jeu.actions.command_ai
	var chef=commandement.allies.rex
	assert(rex and c.ordre107("observe rex pour apprendre","").contains("Rex"))
	assert(c.autonomie=="Rex" and not c.recrutable108(rex))
	rex.global_position=c.global_position+Vector3.RIGHT*2.
	chef.order="flank"
	var but:Vector3=rex.global_position+Vector3.FORWARD*9.
	commandement.orders[rex.index]=but
	assert(c.observable121(rex))
	c.temoins(rex)
	var avant:int=n.cerveau.get("rex_progres",0)
	var vec:Array=n.pilote.poids.get("flancs",[0.,0.,0.,0.,0.,0.,0.]).duplicate()
	rex.global_position.z-=1.
	c.observation109.temps+=1.
	c.temoins(rex)
	assert(n.cerveau.rex_progres==avant+1)
	assert(n.pilote.poids.flancs[0]>vec[0] and n.pilote.poids.has("deborder"))
	assert(commandement.destination(rex)==but and chef.order=="flank")
	var poids=n.pilote.poids.duplicate(true)
	# Inactivité, changement d'ordre, disparition et téléportation ne valent rien.
	for action in ["immobile","ordre","masque","retour","saut"]:
		c.observation109.temps+=1.
		match action:
			"ordre":
				chef.order="advance"
				rex.global_position.z-=1.
			"masque":rex.hide()
			"retour":rex.show()
			"saut":rex.global_position.z-=13.
		c.temoins(rex)
		assert(n.pilote.poids==poids)
	chef.order="back"
	commandement.orders[rex.index]=rex.global_position+Vector3.BACK*5.
	c.observation109.temps+=1.
	c.temoins(rex)
	var revers:int=n.cerveau.get("rex_revers",0)
	rex.health-=1.
	rex.global_position.z-=1.
	c.observation109.temps+=1.
	c.temoins(rex)
	assert(n.cerveau.rex_revers==revers+1)
	assert(n.sauver())
	var relu=load("res://ovni/NeuronesAlina.gd").new()
	assert(relu.cerveau.rex_progres==avant+1 and relu.cerveau.rex_revers==revers+1)
	assert(is_equal_approx(relu.pilote.poids.flancs[0],n.pilote.poids.flancs[0]))
	print("REX_OK ",c.ordre107("bilan rex",""))
	d.urgence()
	for i in 6:await process_frame
	quit()
