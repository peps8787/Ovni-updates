extends Node3D
# Monde indépendant. Les maillages importés ne fournissent que leur géométrie.
const Plan=preload("res://atelier128/Plan.gd")
const Carte=preload("res://examen127/Carte.gd")
const Depot=preload("res://atelier128/Depot.gd")
const Libre=preload("res://libre130/Langage.gd")
var modeles=preload("res://atelier128/Modeles.gd").new()
var pas=Vector3.ONE
var taille
var blocs={}
var lots={}
var formes={}
var source=NavigationMeshSourceGeometryData3D.new()
var region=NavigationRegion3D.new()
var pret=false
var cout=0
var triangles=0
var solides={}
var temple=false
var origine_hall=false
var anomalies=[]
var dimensions={}

func point(x,z):
	return Vector3(x+.5,0,z+.5)*pas

func case_sol(v):
	return Vector2i(floori(v.x/pas.x),floori(v.z/pas.z))

func forme(type):
	if not formes.has(type):
		var m
		match type:
			1:
				m=CylinderMesh.new()
				m.radial_segments=12
				m.height=1.
			2:
				m=SphereMesh.new()
				m.radial_segments=12
				m.rings=6
			_:m=BoxMesh.new()
		formes[type]=m
	return formes[type]

func volume(id,pos,dim,angle,c,type,collision,brille=false):
	var b=Basis(Vector3.UP,angle)
	var t=Transform3D(b*Basis.from_scale(dim),pos)
	var cle=int(type)+int(brille)*3
	if not lots.has(cle):lots[cle]=[]
	lots[cle].append([t,c,id])
	if not collision:return
	var corps=StaticBody3D.new()
	corps.name="Obstacle"
	corps.set_meta("objet",id)
	corps.transform=Transform3D(b,pos)
	var col=CollisionShape3D.new()
	if type==1 and is_equal_approx(dim.x,dim.z):
		col.shape=CylinderShape3D.new()
		col.shape.height=dim.y
		col.shape.radius=dim.x*.5
	elif type:
		col.shape=ConvexPolygonShape3D.new()
		col.shape.points=Transform3D(Basis.from_scale(dim),Vector3.ZERO)*forme(type).get_faces()
	else:
		col.shape=BoxShape3D.new()
		col.shape.size=dim
	corps.add_child(col)
	add_child(corps)
	source.add_faces(forme(type).get_faces(),t)
	if not solides.has(id):solides[id]=[]
	solides[id].append(corps)

func afficher():
	for cle in lots:
		var lot=MultiMesh.new()
		lot.transform_format=MultiMesh.TRANSFORM_3D
		lot.use_colors=true
		lot.mesh=forme(cle%3)
		lot.instance_count=lots[cle].size()
		for i in lot.instance_count:
			var a=lots[cle][i]
			lot.set_instance_transform(i,a[0])
			lot.set_instance_color(i,a[1])
			if a[2] in solides:blocs[a[2]]=[lot,i]
		var instance=MultiMeshInstance3D.new()
		instance.multimesh=lot
		var m=StandardMaterial3D.new()
		m.vertex_color_use_as_albedo=true
		m.roughness=.74
		if cle>=3:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		instance.material_override=m
		add_child(instance)
	lots.clear()

func ouvrir(id):
	if not solides.has(id):return
	for piece in solides[id]:piece.queue_free()
	solides.erase(id)
	if blocs.has(id):
		var ref=blocs[id]
		ref[0].set_instance_transform(ref[1],Transform3D(Basis.IDENTITY,Vector3.DOWN*10000))
	if dimensions.has(id):dimensions[id].hide()

func importer(id,o,base,w,h):
	var f=modeles.bib.fiches.get(o.get("modele",""),{})
	if int(f.get("triangles",0))*260+cout>Depot.budget()/2:
		anomalies.append("Collision simplifiée pour "+id+" • budget de triangles.")
		return false
	var conteneur=Node3D.new()
	add_child(conteneur)
	if not modeles.placer(conteneur,o,base,w,h):
		conteneur.queue_free()
		return false
	dimensions[id]=conteneur
	# La géométrie est figée en pose initiale pour les décors. Les acteurs utilisent des capsules.
	for corps in conteneur.find_children("*","CollisionObject3D",true,false):
		corps.collision_layer=0
		corps.collision_mask=0
	for n in conteneur.find_children("*","MeshInstance3D",true,false):
		if not n.mesh:continue
		var t=global_transform.affine_inverse()*n.global_transform
		if not t.is_finite() or absf(t.basis.determinant())<.00000001:continue
		var faces=n.mesh.get_faces()
		if faces.is_empty():continue
		var pts=t*faces
		var shape=ConcavePolygonShape3D.new()
		shape.set_faces(pts)
		shape.backface_collision=true
		var corps=StaticBody3D.new()
		corps.set_meta("objet",id)
		var col=CollisionShape3D.new()
		col.shape=shape
		corps.add_child(col)
		add_child(corps)
		if not solides.has(id):solides[id]=[]
		solides[id].append(corps)
		source.add_faces(pts,Transform3D.IDENTITY)
		triangles+=pts.size()/3
		cout+=pts.size()*87
	if not solides.has(id):anomalies.append(id+" • modèle sans faces de collision.")
	return true

func decor(id,o):
	var c=Color(Carte.TEINTES.get(o.couleur,o.couleur))
	if o.type=="dessin":
		for j in o.motif.size():
			for i in o.motif[j].length():
				var ch=o.motif[j][i]
				if ch==".":continue
				var d=1.5 if ch=="#" else .025
				volume(id,point(o.x+i,o.y+j)+Vector3.UP*d*.5,Vector3(pas.x,d,pas.z),0.,c,0,ch=="#")
		return
	var solide=o.forme in Plan.SOLIDES
	var v=o.get("volume",["bloc",2.4 if solide else .04,0.,0.])
	var pose=o.get("espace",[(o.x+o.l*.5)*pas.x,v[2],(o.y+o.h*.5)*pas.z,o.get("angle",v[3]),1.])
	var base=Vector3(pose[0],pose[1],pose[2])
	var dim=Vector3(o.l*pas.x,v[1],o.h*pas.z)*pose[4]
	if o.has("modele") or o.has("matiere"):
		var copie=o.duplicate()
		copie.angle=pose[3]
		if importer(id,copie,base,dim.x,dim.z):return
	volume(id,base+Vector3.UP*dim.y*.5,dim,deg_to_rad(pose[3]),c,["bloc","rond","sphere"].find(v[0]),solide or o.has("volume"))

func creer(p,bib):
	modeles.bib=bib
	temple=p.has("temple")
	if temple:pas=Vector3(2,1,3)
	taille=Vector3(p.largeur,0,p.hauteur)*pas
	var centre=taille*.5
	var lampe=DirectionalLight3D.new()
	lampe.rotation_degrees=Vector3(-52,-28,0)
	lampe.light_energy=1.15
	add_child(lampe)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("213c57")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("bbd9ed")
	env.environment.ambient_light_energy=.74
	add_child(env)
	volume("sol",centre-Vector3.UP*.15,taille+Vector3.UP*.3,0.,Color("253e49"),0,true)
	if temple:
		var lignes=Libre.hall(p)
		if not lignes:anomalies.append("Copie 3D du hall indisponible • projection tactique utilisée.")
		else:
			origine_hall=true
			var delta=Vector3(46,0,60)
			for i in lignes.size():
				var a=lignes[i]
				if not a:continue
				volume("hall%d"%i,delta+Vector3(a[0],a[1],a[2]),Vector3(a[3],a[4],a[5]),a[8],Color(a[6]),int(a[9]),bool(a[7]),a[10])
	for id in p.objets:
		var o=p.objets[id]
		if origine_hall and id.begins_with("t") and o.nom.begins_with("Temple ") and not o.has("espace"):continue
		if o.type in ["decor","dessin"]:decor(id,o)
		elif o.type=="regle":volume(id,point(o.x,o.y)+Vector3.UP*.05,Vector3(.8,.08,.8),0.,Color("c69cff"),1,false,true)
	afficher()
	add_child(region)
	var nav=NavigationMesh.new()
	nav.cell_size=.25
	nav.cell_height=.25
	nav.agent_height=1.5
	nav.agent_radius=.25
	nav.agent_max_climb=.25
	nav.region_min_size=0.
	nav.filter_low_hanging_obstacles=true
	nav.filter_ledge_spans=true
	nav.filter_walkable_low_height_spans=true
	region.navigation_mesh=nav
	NavigationServer3D.bake_from_source_geometry_data_async(nav,source,fin_nav)

func fin_nav():
	if not is_inside_tree():return
	region.navigation_mesh=region.navigation_mesh
	pret=region.navigation_mesh.get_polygon_count()>0
	if not pret:anomalies.append("Navigation sans surface praticable.")
	source=null
