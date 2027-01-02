extends SceneTree
# Le relais utilise un profil temporaire. Aucune valeur d’association n’est affichée.
func _initialize():run.call_deferred()

func attendre(p):
	var vu=false
	for i in 1200:
		if p.simulation:
			assert(p.apercu148 and p.unites148 and not p.armee.visible and not p.fx.visible)
			if not vu:p.cadrer(5)
			vu=true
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
	var boutons=[p.jouer,p.creation,p.essai,p.budget148]
	for b in boutons:
		assert(p.interface.get_global_rect().encloses(b.get_global_rect()))
		for autre in boutons:
			if autre!=b:assert(not b.get_global_rect().intersects(autre.get_global_rect()))
	p.creation.pressed.emit()
	await attendre(p)
	assert(p.tour148==2 and p.retenu148>0 and p.mesures148[0]==0 and p.mesures148[5]==3)
	assert(p.armee.visible and p.fx.visible and not p.apercu148 and not p.unites148)
	var premier_plan=p.plan147.duplicate(true)
	var ancien={"nom":"Archives","renfort":18,"vagues":premier_plan.vagues}
	assert(p.valide147(ancien) and p.chiffres148(ancien).size()==2)
	var invalide=premier_plan.duplicate(true)
	invalide.regles[0][4]=4
	assert(not p.valide147(invalide))
	var bloque=[]
	for j in 12:bloque.append([0,2,6,4,4,2])
	assert(not p.placer148(bloque,p.fixes148))
	assert(p.relief148.multimesh.instance_count>10)
	print("REVISION_OK • ",p.mesures148," • retenu ",p.retenu148)
	p.essai.pressed.emit()
	p.set_process(false)
	var m=p.bataille
	var f=m.front
	assert(f.tous.size()==553 and f.plan==p.plan147 and m.decor.lots.size()>0)
	assert(f.obstacles.size()==p.fixes148.size()+3 and f.compte[0]==premier_plan.groupes[0])
	var centre=f.obstacles.back().get_center()
	assert(not f.libre(centre) and not f.degage(centre-Vector3.FORWARD*5,centre+Vector3.FORWARD*5))
	var premier=f.bleus[0]
	var avant=premier.pos
	for i in 205:m.avancer(.1)
	assert(f.navette==premier_plan.renfort and premier.pos!=avant)
	assert(f.horloge>20 and not m.fin and f.declenchees.has(0))
	assert(f.ordres[0][0]==premier_plan.regles[0][5] and f.plan==premier_plan)
	print("ISKA148_OK • ",p.info.text," • ",f.tous.size()," unités • navette ",f.navette," s • pertes ",f.pertes," / ",f.morts)
	for i in 800:
		m.avancer(.1)
		if m.fin:break
	assert(m.fin and m.issue=="TABA abattu")
	assert(p.carnet.get_value("iska","bilan")[2]==int(f.horloge))
	assert(p.carnet.get_value("iska","meilleur")==premier_plan)
	m.hud.pression(0,m.hud.boite("rejouer").get_center())
	for i in 15:await process_frame
	p=current_scene
	assert(not p.bataille and not p.essai.disabled and p.plan147==premier_plan)
	p.budget148.pressed.emit()
	assert(p.limite148==3)
	p.budget148.pressed.emit()
	assert(p.limite148==1)
	p.creation.pressed.emit()
	await attendre(p)
	assert(p.plan147.renfort==20 and p.record.visible)
	p.record.pressed.emit()
	assert(p.plan147==premier_plan and not p.record.visible)
	print("RETOUR_OK • bilan, deuxième séance sans attente puis reprise du meilleur")
	p.creation.pressed.emit()
	await create_timer(.25).timeout
	assert(p.ticket)
	p.creation.pressed.emit()
	await create_timer(1.35).timeout
	assert(not p.ticket and p.plan147==premier_plan and not p.essai.disabled)
	d.stop()
	p.creation.pressed.emit()
	assert(not p.ticket and not s.autorise())
	p.essai.pressed.emit()
	assert(p.bataille.front.plan==premier_plan and d.integre())
	for i in 8:await process_frame
	print("REJEU_OK • STOP, test enregistré sans liaison")
	quit()
