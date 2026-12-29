extends SceneTree
# Tactile simulé dans une fenêtre en paysage, coordonnées locales du viewport.
func _initialize():run.call_deferred()

func toucher(b:Button):
	for i in 4:await process_frame
	var r:=b.get_global_rect()
	print("CIBLE ",b.text," ",r)
	assert(b.is_visible_in_tree() and root.get_visible_rect().encloses(r))
	for appui in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=appui
		e.index=0
		e.position=r.get_center()
		root.push_input(e,true)
		await process_frame

func run():
	root.size=Vector2i(640,320)
	await process_frame
	print("ECRAN ",root.size," ",root.get_visible_rect())
	Input.emulate_mouse_from_touch=false
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var a=d.atelier109
	var n=a.neurones120
	n.commencer121e(1)
	n.percevoir121e({"zone":"hall","pv":90,"energie":80,"amis":5,"ennemis":8,"groupe":5},3.,true,0.)
	n.innovation.proposer("hall","assaut","tenir",["tenir","deborder"],n.pilote,false,true)
	d.ouvrir109()
	assert(a.visible and a.page==0)
	await toucher(a.actions.get_child(0))
	assert(a.page==21 and "Innovation" in a.titre.text)
	await toucher(a.actions.get_child(0))
	assert(n.innovation.idees[0].avis=="retenue")
	await toucher(a.actions.get_child(0))
	assert(a.page==14)
	d.urgence()
	assert(not d.ouvert60())
	print("TACTILE_OK")
	quit()
