	print("MISSION ",p.info.text," ",p.historique150)
	assert(p.retenu148 and not p.bataille and not p.get_node("Littoral").visible)
	var projet=p.plan147
	p.cadrer(5)
	await process_frame
	assert(p.carte152.plan==projet and p.carte152.POSTE==Vector3(11,0,-30))
	assert(p.rapport148a().plan==projet and p.rapport148a().carte==projet.nom)
	assert(p.relief148.get_child_count()>0)
	p.rapport150()
	p.lecture150.hide()
	p.essai.pressed.emit()
	p.set_process(false)
	var m=p.bataille
	var f=m.front
	assert(f.POSTE==Vector3(11,0,-30) and m.tenue==6 and m.Duree==240)
	assert(f.tous.size()==553 and f.deploiement_ok and f.plan==projet)
	var places={}
	for u in f.tous:
		if u.vague<0:continue
		assert(u.pos not in places and f.libre(u.pos,.36))
		places[u.pos]=true
	assert(places.size()==507)
	for i in 310:
		m.vie=100
		m.avancer(.1)
	print("VOLS ",f.poses," ",f.flotte151.vols.size())
	assert(f.poses==46 and f.flotte151.vols.size()==4 and f.flotte151.appareils.size()==4)
	assert(f.flotte151.vols[0].station.y==9)
	m.mode=m.Mode.SOL
	m.position_pilote=f.POSTE+Vector3.UP*1.65
	f.morts=90
	f.chars=[0,1]
	assert(m.pret() and m.distance_poste()==0)
	for i in 62:
		m.vie=100
		m.tactique()
		if m.fin:break
	assert(m.issue=="Victoire")
	print("OPERATION_OK ",projet.nom)
	quit()
