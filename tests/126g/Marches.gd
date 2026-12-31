var suivis:=[]
var couverture:={}
var tireurs:={}
var interdits:=false

func fire_training(u,point,bord):
	tirs+=1
	for v in suivis:
		if not is_instance_valid(v) or v.is_queued_for_deletion():continue
		if not v.passengers.any(func(p):return p.unit==u and not p.sorti):continue
		assert(bord and not interdits and not u.allied and u.health>0. and not u.suspended)
		var n=v.equipe123.coque
		var place=n.to_local(u.position)
		assert(absf(place.x)>1.6 and absf(place.z)>.5)
		# La trajectoire du tir doit sortir de la vraie coque, porte ouverte.
		for piece in n.get_children():
			if piece is StaticBody3D:piece.force_update_transform()
		var rayon=PhysicsRayQueryParameters3D.create(u.centre()+Vector3.UP*.38,point,4)
		var hit=game.get_world_3d().direct_space_state.intersect_ray(rayon)
		if not hit.is_empty():return
		if not tireurs.has(v):tireurs[v]={}
		tireurs[v][u.index]=true
		if v.passengers.any(func(p):return p.sorti):
			couverture[v]=1+couverture.get(v,0)

func verifier(v):
	var n=v.equipe123.coque
	var axe=n.global_basis.x.normalized()*v.equipe123.cote
	var d=(game.walker.position-v.position).slide(Vector3.UP).normalized()
	assert(axe.dot(d)>.97)
	var porte=n.get_node_or_null("Porte1_1")
	if porte:assert(porte.position.z>1.4)

func operation_marches(seul,dt):
	lancer(seul)
	if not seul:
		game.walker.position=Vector3(0.,-10.8,81.)
		for i in 150:tick(.1)
		assert(not game.battle.percee126e and game.battle.charge==0)
	game.walker.position=Vector3(1.,SOL.height_at(72.),72.)
	game.camera.position=game.walker.position+Vector3.UP*1.68
	tick(dt)
	var f=game.fuite126 if seul else game.battle.percee126e
	if not seul:
		assert(f and f.monte and f.patrouille==f.t and game.battle.charge==1)
		assert(f.appui and f.sortie)
		print("TEST 188 • premier soldat et deux navettes au franchissement")
	for i in ceili(65./dt):
		tick(dt)
		if f.resultat!="":break
		if not f.monte:
			assert(game.battle.charge<=45 and not f.appui and not f.sortie)
			continue
		if suivis.is_empty():
			var vague=game.guards.filter(func(u):return u.has_meta("barrage126e"))
			if seul:assert(vague.size()==45 and f.patrouille-f.remplissage>=.65)
			else:assert(vague.size()>0 and vague.size()<45 and f.remplissage<0.)
			suivis=[f.appui,f.sortie]
			assert(f.appui.passengers.size()==4 and f.sortie.passengers.size()==12)
			var avant=f.t
			game.gelee=true
			tick(.5)
			game.gelee=false
			assert(f.t==avant)
			interdits=true
			spectator=true
			for j in 35:tick(.1)
			spectator=false
			interdits=false
		if f.phase<3:
			for v in suivis:verifier(v)
	for i in 30:tick(.05)
	assert(game.guards.filter(func(u):return u.has_meta("barrage126e")).size()==45)
	assert(game.sorties==(2 if seul else 4))
	var postes={}
	for soldat in game.guards:
		if soldat.has_meta("barrage126e"):postes[soldat.get_meta("poste126")]=true
	assert(postes.size()==45)
	print("Vague unique • ",game.battle.charge," soldats du Temple • ",postes.size()," postes")
	assert(game.battle.charge==45 and f.poses==12 and f.rappels==2)
	assert(f.resultat=="G1 s’est échappé" and f.escorte.size()==3)
	for v in suivis:
		assert(tireurs.get(v,{}).size()==2 and couverture.get(v,0)>0)
		print("Tirs pendant sortie ",v.name," ",couverture[v])
	print("Marches • ",dt," s • ",f.resultat," • ",f.poses," au sol • ",f.rappels," en rappel")
	suivis.clear()
	game.free()

func renfort():
	lancer()
	game.walker.position=Vector3(0.,SOL.height_at(81.),81.)
	game.camera.position=game.walker.position+Vector3.UP*1.68
	var v=launch_transport(constrain(Vector3(12.,0.,66.)),["soldat","soldat","heavy","jet","assault","shield"],true,1)
	suivis=[v]
	for i in 795:
		if i==60:
			game.walker.position=Vector3(6.,SOL.height_at(81.),81.)
			game.camera.position=game.walker.position+Vector3.UP*1.68
		tick(.05)
		if i==240:verifier(v)
	assert(tireurs.get(v,{}).size()==2 and couverture.get(v,0)>0)
	print("Renfort des marches • ",couverture[v]," tirs de couverture")
	suivis.clear()
	game.free()

func marches():
	operation_marches(false,.035)
	operation_marches(true,.12)
	renfort()
	print("VALIDÉ")
