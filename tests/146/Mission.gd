extends SceneTree
var m
func _initialize():run.call_deferred()

func touche(i,p,appui=true):
	var e=InputEventScreenTouch.new()
	e.index=i
	e.position=p
	e.pressed=appui
	current_scene._input(e)

func clic(n):
	var p=m.hud.boite(n).get_center()
	touche(0,p)
	touche(0,p,false)

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	root.size=Vector2i(1920,864)
	await process_frame
	var diagnostic=root.get_node("DiagnosticTemple47")
	assert(diagnostic.integre())
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 12:await process_frame
	current_scene.find_child("Iska145",true,false).pressed.emit()
	for i in 10:await process_frame
	var p=current_scene
	assert(p.name=="Iska" and p.jouer.is_visible_in_tree())
	var b=p.jouer.get_global_rect()
	assert(p.interface.get_global_rect().encloses(b))
	for autre in p.interface.choix:assert(not b.intersects(autre.get_global_rect()))
	p.set_process(false)
	p.jouer.pressed.emit()
	m=p.bataille
	await process_frame
	var f=m.front
	for n in ["tir","viser","rappel","vue","altitude","menu","pause"]:
		assert(m.hud.get_rect().encloses(m.hud.boite(n)))
	assert(f.tous.size()==553 and f.bleus.size()==157 and f.reserve.size()==230 and f.rouges.size()==120)
	assert(f.soute.size()==30 and f.renfort.size()==16)
	print("DEPART ",m.position_pilote," ",m.hud.size)
	clic("vue")
	assert(m.dehors and m.armee.air[0].visible)
	clic("vue")
	clic("pause")
	m.avancer(.15)
	assert(f.tick==0)
	clic("pause")
	var point=m.hud.centre()+Vector2(74,0)
	touche(1,point)
	touche(2,m.hud.boite("tir").get_center())
	print("PAD ",m.hud.axe,m.hud.feu," ",p.pause," ",m.mode)
	for i in 6:m.avancer(.1)
	touche(2,Vector2.ZERO,false)
	touche(1,Vector2.ZERO,false)
	print("MOBILE ",m.tirs," ",m.position_pilote," ",m.hud.feu," ",m.hud.axe," ",p.pause," ",f.tick)
	assert(m.tirs>0 and m.position_pilote.x>0 and not m.hud.feu and m.hud.axe==Vector2.ZERO)
	print("VOL_OK ",m.position_pilote," tirs ",m.tirs)
	var mode=OS.get_cmdline_user_args()[0]
	if mode=="Limites":
		assert(f.tous.all(func(u):return f.libre(u.pos,.36)))
		assert(m.decor.lots.size()>0)
		var total=0
		for lot in m.decor.lots:
			total+=lot[2].visible_instance_count
			if lot[1]:total+=lot[1].visible_instance_count
		assert(total==f.bleus.size()+f.rouges.size())
		clic("altitude")
		for i in 12:m.avancer(.1)
		assert(is_equal_approx(m.position_pilote.y,8.5))
		m.position_pilote=Vector3(5,8.5,2)
		clic("rappel")
		assert(m.mode==m.Mode.VOL)
		m.position_pilote=Vector3(0,8.5,8)
		m.positionner()
		clic("rappel")
		for i in 10:m.avancer(.1)
		assert(m.mode==m.Mode.DESCENTE and m.armee.air[0].position==m.debut)
		clic("pause")
		var pos=m.position_pilote
		m.avancer(.2)
		assert(m.position_pilote==pos)
		clic("pause")
		for i in 24:m.avancer(.1)
		assert(m.mode==m.Mode.SOL and not m.decor.corde.visible)
		m.position_pilote=Vector3(0,1.65,-29)
		for i in 45:m.avancer(.1)
		assert(m.capture==0. and not m.fin)
		f.tick=2999
		m.avancer(.1)
		assert(m.issue=="Temps écoulé")
		print("LIMITES_OK")
		quit()
		return
	if mode=="Perte":
		for i in 700:
			m.avancer(.1)
			if m.fin:break
		print("ATTENTE ",f.horloge," ",m.issue," ",f.pertes)
		assert(m.fin and m.issue=="TABA abattu" and m.vie<=0.)
		clic("rejouer")
		for i in 6:await process_frame
		assert(current_scene.bataille==null and current_scene.jouer.is_visible_in_tree())
		print("DEFAITE_OK")
		quit()
		return
	var vu_cable=false
	m.hud.feu=true
	for i in 3000:
		if i%4==0 and m.mode!=m.Mode.DESCENTE:m.guider()
		if i==160 and mode=="Pied":
			clic("rappel")
			m.hud.feu=true
		m.avancer(.1)
		if f.tick%150==0:print("POINT ",f.horloge," ",f.numero," ",f.chars," ",f.morts," ",f.poses," ",m.vie," ",f.pertes)
		if f.tick==67:
			vu_cable=m.decor.cordes.any(func(c):return c.visible)
			assert(vu_cable)
		if i%190==0:await process_frame
		if m.pret() or m.fin :break
	for r in f.rouges:
		print("RESTE ",r.pos,r.camp, " libre ", f.libre(r.pos)," acces ",m.accessible(m.centre(r),r))
	print("FIN_COMBAT ",f.horloge," ",m.issue," ",f.chars," ",f.rouges.size()," ",f.morts," ",m.touches," ",m.vie," ",f.pertes)
	assert(vu_cable and m.pret() and not m.fin and f.compte==[120,115,115])
	assert(f.morts==350 and f.poses==46 and f.bleus.size()+f.pertes==203)
	assert(not m.armee.air[1].visible and not m.armee.air[2].visible)
	m.hud.feu=false
	if m.mode==m.Mode.VOL:
		clic("rappel")
		assert(m.mode==m.Mode.DESCENTE and m.decor.corde.visible)
		for i in 33:m.avancer(.1)
	assert(m.mode==m.Mode.SOL and not m.decor.corde.visible)
	assert(not f.libre(Vector3(-8.35,0,-22)))
	m.guider()
	m.hud.axe=Vector2.UP
	for i in 140:
		m.avancer(.1)
		if m.distance_poste()<2.:break
	m.hud.axe=Vector2.ZERO
	print("POSTE ",m.position_pilote," ",m.distance_poste())
	assert(m.distance_poste()<=4. and not m.fin)
	for i in 13:m.avancer(.1)
	assert(m.capture>0. and not m.fin)
	m.hud.axe=Vector2.DOWN
	for i in 13:m.avancer(.1)
	assert(m.capture==0. and not m.fin)
	m.hud.axe=Vector2.UP
	for i in 13:m.avancer(.1)
	m.hud.axe=Vector2.ZERO
	for i in 43:m.avancer(.1)
	assert(m.issue=="Victoire")
	var t=f.tick
	m.avancer(.2)
	assert(t==f.tick)
	await process_frame
	clic("sortir")
	for i in 12:await process_frame
	assert(current_scene.find_children("Iska145","Button",true,false).size()==1)
	assert(diagnostic.integre())
	print("MISSION_OK ",mode," ",t)
	quit()
