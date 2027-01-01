extends SceneTree
# Le relais utilise un profil temporaire. Aucune valeur d’association n’est affichée.
func _initialize():run.call_deferred()

func attendre(p):
	var vu=false
	for i in 1500:
		if p.simulation:vu=true
		if not p.ticket:break
		await process_frame
	assert(not p.ticket and vu and not p.essai.disabled,p.info.text)

func run():
	if OS.get_environment("TEST_DUO")!="1" or not OS.get_environment("CLE_BANC"):
		quit(2)
		return
	var fcle=FileAccess.open("user://alina109i.code",FileAccess.WRITE)
	fcle.store_string(FileAccess.get_file_as_string(OS.get_environment("CLE_BANC")))
	fcle.close()
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var s=root.get_node("ExamenLibre127")
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 12:await process_frame
	current_scene.find_child("Iska145",true,false).pressed.emit()
	for i in 900:
		await process_frame
		if s.autorise() and not s.attente(true) and is_instance_valid(current_scene) and current_scene.name=="Iska":break
	assert(s.autorise(),s.motif_acces())
	assert(not s.attente(true),s.attente(true))
	assert(s.relais_serie())
	print("ASSOCIATION_OK • reconnexion et sondes locales")
	var p=current_scene
	assert(p.essai.disabled and not p.record.visible)
	var boutons=[p.jouer,p.creation,p.essai]
	for b in boutons:
		assert(p.interface.get_global_rect().encloses(b.get_global_rect()))
		for autre in boutons:
			if autre!=b:assert(not b.get_global_rect().intersects(autre.get_global_rect()))
	p.creation.pressed.emit()
	await attendre(p)
	assert(p.plan147.nom=="Ecume")
	p.essai.pressed.emit()
	p.set_process(false)
	var m=p.bataille
	var f=m.front
	assert(f.tous.size()==553 and f.plan==p.plan147 and m.decor.lots.size()>0)
	var premier=f.bleus[0]
	var avant=premier.pos
	for i in 185:m.avancer(.1)
	assert(f.navette==18 and premier.pos!=avant)
	assert(f.horloge>18 and not m.fin)
	print("ISKA147_OK • ",p.info.text," • ",f.tous.size()," unités • navette ",f.navette," s • pertes ",f.pertes," / ",f.morts)
	for i in 800:
		m.avancer(.1)
		if m.fin:break
	assert(m.fin and m.issue=="TABA abattu")
	assert(p.carnet.get_value("iska","bilan")[2]==int(f.horloge))
	assert(p.carnet.get_value("iska","meilleur").nom=="Ecume")
	m.hud.pression(0,m.hud.boite("rejouer").get_center())
	for i in 15:await process_frame
	p=current_scene
	assert(not p.bataille and not p.essai.disabled and p.plan147.nom=="Ecume")
	p.creation.pressed.emit()
	await attendre(p)
	assert(p.plan147.nom=="Marée" and p.record.visible)
	p.record.pressed.emit()
	assert(p.plan147.nom=="Ecume" and not p.record.visible)
	print("RETOUR_OK • bilan, deuxième plan puis reprise du meilleur")
	p.creation.pressed.emit()
	for i in 200:
		if not p.ticket:break
		await process_frame
	assert("Budget Iska" in p.info.text and not p.essai.disabled)
	d.stop()
	p.creation.pressed.emit()
	assert(not p.ticket and not s.autorise())
	p.essai.pressed.emit()
	assert(p.bataille.front.plan.nom=="Ecume" and d.integre())
	print("REJEU_OK • limite d’appels, STOP, test enregistré sans liaison")
	quit()
