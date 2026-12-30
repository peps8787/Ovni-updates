extends RefCounted

# Grille commune projetée sur les collisions des salles. Une maille par mètre.
# L'étage de la carte est un balcon facultatif, on circule dessous.
var reseau:=AStarGrid2D.new()
var salles
var passages:=[]
var marge:=.43

func initialiser(plan):
	salles=plan
	reseau.region=Rect2i(-78,-159,146,187)
	reseau.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	reseau.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	reseau.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	reseau.update()
	for x in range(-78,68):
		for z in range(-159,28):
			if z< -104 and z>=-118:
				if abs(x)>29 or abs(x-roundi(x/28.)*28)>1:reseau.set_point_solid(Vector2i(x,z))
			elif not plan.contient(Vector3(x,0,z)):reseau.set_point_solid(Vector2i(x,z))
	for c in plan.find_children("*","CollisionShape3D",true,false):
		if c.get_parent()==plan.verrou or not (c.get_parent().collision_layer&4):continue
		if not c.shape is BoxShape3D:continue
		var b:AABB=c.global_transform*AABB(-c.shape.size*.5,c.shape.size)
		for x in range(ceili(b.position.x-marge),floori(b.end.x+marge)+1):
			for z in range(ceili(b.position.z-marge),floori(b.end.z+marge)+1):
				var case_sol:=Vector2i(x,z)
				if not reseau.is_in_boundsv(case_sol):continue
				var sol:float=plan.floor_y(Vector3(x,0,z),0.)
				if b.end.y>sol+.20 and b.position.y<sol+1.85:reseau.set_point_solid(case_sol)
	# L'intérieur plein de l'estrade n'est pas une zone de déploiement.
	reseau.fill_solid_region(Rect2i(-64,-38,13,11),true)
	# Ne pas envoyer un soldat sous une volée fermée dans le hall.
	for s in [-1,1]:
		reseau.fill_solid_region(Rect2i(s*11-2,-45,5,14),true)
	for axe in plan.AXES:
		for i in range(-1,2):passages.append(Vector2i(int(axe)+i,-104))
	verrouiller(true)

func verrouiller(ferme:bool):
	for p in passages:reseau.set_point_solid(p,ferme)

func proche(p:Vector3)->Vector2i:
	var a:=Vector2i(roundi(p.x),roundi(p.z))
	if not salles.ouvert:a.y=maxi(a.y,-103)
	for r in 10:
		for x in range(-r,r+1):
			for z in range(-r,r+1):
				if maxi(absi(x),absi(z))!=r:continue
				var b:=a+Vector2i(x,z)
				if reseau.is_in_boundsv(b) and not reseau.is_point_solid(b):return b
	return Vector2i(0,-12)

func point(c:Vector2i)->Vector3:
	var p:=Vector3(c.x,0,c.y)
	p.y=salles.floor_y(p,0.)
	return p

func chemin(a:Vector3,b:Vector3)->Array[Vector2i]:
	return reseau.get_id_path(proche(a),proche(b))

func cap(a:Vector3,b:Vector3)->Vector3:
	var route:=chemin(a,b)
	if route.is_empty():return a
	return point(route[mini(4,route.size()-1)])
