func parallele(v):
	assert(v.global_basis.x.dot(Vector3.BACK)*v.equipe123.cote>.999)
	assert(v.global_basis.y.dot(Vector3.UP)>.999)

func run():
	lancer()
	var f=game.battle.flotte126h
	for v in get_nodes_in_group("rear_transports"):parallele(v)
	var ami=game.spawn_unit(true,"soldat",game.g2.position+Vector3.RIGHT*3.)
	ami.allied=true
	assert(f.viser(self,game.g2,null)==ami)
	game.mur=true
	assert(f.viser(self,game.g2,null)==null)
	game.mur=false
	for i in 1600:
		if i==390:
			assert(game.sorties==7 and game.battle.charge==0 and tirs>0)
			game.walker.position.z=75.
		tick(.05)
		if i==391:
			assert(game.sorties==9 and game.battle.charge>0)
			parallele(f.appui)
			parallele(f.sortie)
		if i==460:
			for v in f.flancs:
				parallele(v)
				assert(not v.rappel and v.position.is_equal_approx(v.equipe123.horizon))
		if i==350:
			for v in f.flancs:
				parallele(v)
				assert(absf(v.position.x)>32. and v.position.y>v.equipe123.horizon.y)
		if i<441:
			for v in f.flancs:
				assert(not v.passengers.any(func(p):return p.sorti))
	print(game.sorties," • ",game.battle.charge," • ",game.battle.flank," • ",game.battle.landed," • ",f.resultat)
	assert(game.sorties==9 and game.battle.charge==45 and game.battle.flank==26)
	assert(game.battle.landed==32 and game.chef.escaped and not game.pro_mode)
	assert(not f.pret())
	for u in game.guards:u.health=0.
	assert(f.pret())
	game.free()
	lancer()
	game.g2.health=0.
	game.pro_mode=true
	for i in 100:tick(.05)
	assert(game.sorties==3)
	game.walker.position.z=75.
	tick(.05)
	assert(game.sorties==9)
	game.battle.flotte126h.sortie.queue_free()
	for i in 600:tick(.05)
	assert(game.sorties==9 and game.battle.charge==45 and game.battle.flotte126h.resultat=="Extraction empêchée")
	game.free()
	lancer(true)
	tick(.1)
	assert(game.sorties==0 and game.battle.duo<0.)
	print("VALIDÉ")
	quit()
