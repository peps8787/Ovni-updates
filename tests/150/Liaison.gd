extends SceneTree
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or not OS.get_environment("CLE_BANC"):
		quit(2)
		return
	var f=FileAccess.open("user://alina109i.code",FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string(OS.get_environment("CLE_BANC")))
	f.close()
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var s=root.get_node("ExamenLibre127")
	var ext=root.get_node("BibliothequeAlina128")
	var e=ext.get_node("Ecole134")
	e.prochaine_idee=3600.
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 740:
		await process_frame
		if s.autorise() and not s.attente(true) and s.a.parcours.actif:break
	var a=s.a
	print("TEST REPRISE ",s.attente(true)," ",a.parcours.actif," ",s.relais_serie())
	assert(s.relais_serie() and a.parcours.actif)
	d.bouton_tactique121i.pressed.emit()
	for i in 15:await process_frame
	assert(not a.parcours.actif and not ext.combat150.actif)
	d.bouton_tactique121i.pressed.emit()
	assert(a.parcours.actif and ext.combat150.actif)
	print("BASCULE_OK • démarrage, choix OFF respecté puis ON")
	set_meta("choix_dev",false)
	current_scene.find_child("Test188Bis",true,false).pressed.emit()
	for i in 18:await physics_frame
	var j=current_scene
	var c=d.corps70
	assert(c and c.jeu==j)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	c.demander("Menaces")
	for i in 950:
		await physics_frame
		if i%150==0:print("TEST TEMPLE ",a.parcours.etat," ",e.motif_combat()," ",s.attente(true)," ",ext.combat150.statut," ",s.motif_occupation()," ",Engine.get_frames_per_second())
		if e.gestes and a.parcours.bataille and a.parcours.bataille.reactions:break
	assert(e.gestes.size()==1 and a.parcours.bataille.reactions and ext.combat150.essai!=0)
	print("CREATION_OK • ",a.parcours.etat," • ",ext.combat150.statut)
	j.manual.end(false)
	for i in 12:await process_frame
	change_scene_to_file("res://iska/Plage.tscn")
	for i in 18:await process_frame
	var p=current_scene
	p.bouton149.pressed.emit()
	p.essai.pressed.emit()
	var m=p.bataille
	var initial=p.plan147.duplicate(true)
	for i in 590:
		await process_frame
		if i%150==0:print("TEST ISKA ",s.attente(true)," ",ext.combat150.statut," ",s.motif_occupation()," ",m.front.tick)
		if m.ordres150:break
	assert(m.ordres150.size()==1 and m.ordres150[0].slice(2)==[-4,3,6])
	assert(m.front.plan.vagues[0][0][0]==-4 and p.plan147==initial)
	m.finir("Fin de test")
	assert(p.carnet.get_value("iska","avis150",[])==m.ordres150)
	m.hud.pression(0,m.hud.boite("rejouer").get_center())
	for i in 15:await process_frame
	p=current_scene
	assert(p.variante149 and not p.bataille and p.plan147==initial)
	p.rapport150()
	assert("Termux • vague 1" in p.lecture150.get_child(0).get_child(0).text)
	print("AVIS_OK • ordre reçu sur la plage et conservé dans le bilan • plan initial inchangé")
	quit()
