extends SceneTree
# Scène de la 119 sans passer par le menu. Même configuration que Pont.gd.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	for k in ["temple_v9","test53","ztt","zpt4bis"]:set_meta(k,true)
	for k in ["visite92","dev5","global52","collecte118"]:set_meta(k,false)
	set_meta("operation","ztt")
	assert(change_scene_to_file("res://origine119/Test188.tscn")==OK)
	for i in 20:await physics_frame
	var jeu=current_scene
	assert(d.presence70() and jeu.guards.size()>0)
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	var a=d.atelier109
	var p=a.parcours
	assert(not p.actif and not a.requete121i)
	a.cle_i=OS.get_environment("ALINA_TEST")
	assert(a.cle_i.length()==12)
	for i in 12:await physics_frame
	assert(p.courant and p.bataille and not p.bataille.reactions)
	d.reflechir121i()
	assert(p.actif)
	for i in 60:
		await physics_frame
		if p.bataille.reactions and not a.requete121i:break
	print("Tactique · ",p.etat," · ",p.bataille.motifs)
	assert(p.etat=="prêt" and p.bataille.reactions.back().avis=="garde")
	# La décision mémorisée est encore la même, la cible réelle a déjà changé.
	var c=d.corps70
	var avant=c.menace
	c.menace=d
	a.tentative121i=p.bataille.reactions.back().duplicate()
	a.requete121i=a.requete_i(a)
	var recu={"choices":[{"message":{"content":JSON.stringify({"avis":"repli","raison":"danger"})}}]}
	a.reponse121i(OK,200,[],JSON.stringify(recu).to_utf8_buffer(),a.requete121i,2)
	c.menace=avant
	assert(p.etat=="avis périmé" and p.avis=="" and not a.requete121i)
	print("CIBLE_REMPLACEE_OK")
	d.reflechir121i()
	assert(not p.actif and not a.notification121i.visible)
	a.thermique=func():return 3
	p.derniere_sonde=-10000
	d.reflechir121i()
	for i in 4:await physics_frame
	assert(p.etat=="pause thermique" and not a.requete121i)
	a.thermique=func():return 0
	p.derniere_sonde=-10000
	for i in 50:
		await physics_frame
		if p.etat=="avis en attente":break
	assert(p.etat=="avis en attente")
	for i in 3:await physics_frame
	d.reflechir121i()
	assert(not p.actif and not a.requete121i and p.bataille.reactions.back().motif=="désactivation")
	d.reflechir121i()
	for i in 50:
		await physics_frame
		if p.bataille.reactions.size()==3 and not a.requete121i:break
	assert(p.etat=="avis invalide" and not p.avis and not a.notification121i.visible)
	paused=true
	for i in 4:await process_frame
	assert(p.etat=="pause")
	paused=false
	d.reflechir121i()
	d.reflechir121i()
	for i in 50:
		await physics_frame
		if p.etat=="indisponible":break
	assert(p.etat=="indisponible" and not a.requete121i)
	assert(not a.cle_i in a.donnees_tel())
	assert(p.bataille.periodes.size()>=5)
	d.urgence()
	assert(not a.requete121i and not p.bataille)
	print("AVIS_OK")
	quit()
