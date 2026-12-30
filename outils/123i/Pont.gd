extends RefCounted
# Les coordonnées du pont sont locales au GLB. Les corps de combat gardent leur taille.
const FACTEUR:=1.5
const BORD:=1.88
const PORTE:=.74
const LIMITE:=1.11

static func dalle(parent:Node3D,nom:String,p:Vector3,taille:Vector3,c:Color):
	var m:=MeshInstance3D.new()
	m.name=nom
	var forme:=BoxMesh.new()
	forme.size=taille
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=c
	mat.metallic=.55
	mat.roughness=.54
	forme.material=mat
	m.mesh=forme
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	m.position=p

static func choc(parent:Node3D,nom:String,p:Vector3,taille:Vector3):
	var c:=CollisionShape3D.new()
	c.name=nom
	var forme:=BoxShape3D.new()
	forme.size=taille
	c.shape=forme
	parent.add_child(c)
	c.position=p

static func monter(n:Node3D):
	if n.has_meta("pont123i"):return
	n.set_meta("pont123i",true)
	n.scale*=FACTEUR
	var pont:=StaticBody3D.new()
	pont.name="Pont123i"
	pont.collision_layer=4
	pont.collision_mask=0
	n.add_child(pont)
	# Surface à y=0, quatre dalles de 68 cm de la 123g.
	choc(pont,"Plancher",Vector3(0,-.08,0),Vector3(3.76,.16,2.72))
	choc(pont,"Ventre",Vector3(0,-.27,0),Vector3(3.2,.23,2.42))
	choc(pont,"Plafond",Vector3(0,2.26,0),Vector3(3.7,.14,2.76))
	for z in [-1.,1.]:
		choc(pont,"Cloison"+str(z),Vector3(0,1.08,z*1.405),Vector3(3.7,2.16,.11))
		for x in [-1.,1.]:
			choc(pont,"Montant"+str(x)+str(z),Vector3(x*1.82,1.08,z*1.15),Vector3(.13,2.16,.42))
	for x in [-1.,1.]:
		dalle(n,"Seuil",Vector3(1.81*x,-.034,0),Vector3(.13,.06,1.86),Color("c49b4e"))
		dalle(n,"Longeron",Vector3(1.46*x,-.324,0),Vector3(.18,.18,2.6),Color("69798b"))
		dalle(n,"Rail",Vector3(.42*x,-.009,0),Vector3(.046,.022,2.65),Color("8896a5"))
		for i in 6:
			dalle(n,"Nervure",Vector3(.80*x,-.399,-1.03+.41*i),Vector3(1.12,.045,.09),Color("293544"))
	dalle(n,"Trappe",Vector3(0,-.404,0),Vector3(.77,.054,1.08),Color("465261"))

static func limiter(local:Vector3)->Vector3:
	local.z=clampf(local.z,-LIMITE,LIMITE)
	if absf(local.z)>PORTE:local.x=clampf(local.x,-1.56,1.56)
	return local
