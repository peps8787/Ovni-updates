extends RefCounted
# Une instance par porteur de jetpack, sans minuterie globale ni sauvegarde.
var poussee:=0.
var repos:=0.
var reception:=0.
var temps:=0.
var reacteurs:Array=[]
var flammes:Array=[]
var en_descente:=false
var actif:=false

static func cylindre(parent,haut:float,bas:float,taille:float,couleur:Color,point:Vector3,lueur:=false):
	var tube:=MeshInstance3D.new()
	var forme:=CylinderMesh.new()
	forme.radial_segments=10
	forme.rings=1
	forme.height=taille
	forme.top_radius=haut
	forme.bottom_radius=bas
	var surface:=StandardMaterial3D.new()
	surface.albedo_color=couleur
	surface.metallic=.6
	if lueur:surface.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	forme.material=surface
	tube.mesh=forme
	tube.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(tube)
	tube.position=point
	return tube

func equiper(u):
	var pack=u.equipment_visual
	if not is_instance_valid(pack):return
	for sens in [-1.,1.]:
		var axe:=Vector3(.204*sens,.0,-.116)
		var corps=cylindre(pack,.094,.1,.49,Color("3b5166"),axe)
		cylindre(corps,.097,.113,.1,Color("1c2936"),Vector3.DOWN*.28)
		cylindre(corps,.099,.099,.062,Color("4fc8e3"),Vector3.UP*.14)
		var flamme=cylindre(corps,.079,.008,1.,Color("7feaff"),Vector3.DOWN*.5,true)
		flamme.visible=false
		reacteurs.append(corps)
		flammes.append(flamme)

func poser(u):
	actif=false
	en_descente=false
	poussee=0.
	repos=1.6
	reception=.32
	u.jet_height=0.

func avancer(u,op,dt:float,loin:bool,combat:bool,sol:float):
	var hauteur:float=u.jet_height
	var espace:bool=u.position.z>41. and not u.indoor and not op.entered
	repos=maxf(0.,repos-dt)
	if not espace:
		poussee=0.
	elif poussee<=0. and repos<=0. and hauteur<=.001 and u.fuel>=2.6 and (loin or combat):
		poussee=2.45 if loin else 1.65
	# Du haut du casque au prochain pas vertical, y compris le pont des transports.
	if poussee>0.:
		var sommet:Vector3=u.position+Vector3.UP*2.08
		if op.blocked(sommet,sommet+Vector3.UP*(.20+dt*4.)):
			poussee=0.
			repos=1.25
	actif=poussee>0. and u.fuel>0.
	if actif:
		var depense:=minf(dt,minf(u.fuel,poussee))
		u.fuel=maxf(0.,u.fuel-depense)
		poussee=maxf(0.,poussee-depense)
		if u.fuel<=0.:poussee=0.
	u.jet_height=move_toward(hauteur,2.65 if actif else 0.,dt*(4. if actif else 3.6))
	if not actif and u.jet_height==0.:
		if hauteur>0.:poser(u)
		u.fuel=minf(12.,u.fuel+dt*1.65)
	u.position.y=sol+u.jet_height

static func autour(p:Vector3,angle:float)->Transform3D:
	var b:=Basis(Vector3.RIGHT,angle)
	return Transform3D(b,p-b*p)

func animer(u,dt:float):
	var apte:bool=u.health>0. and not u.suspended and not u.ragdoll and not u.corpse and u.rising<=0. and u.gear=="jet"
	if not apte:
		actif=false
		en_descente=false
		reception=0.
		poussee=0.
	temps+=dt
	reception=maxf(0.,reception-dt)
	var vol:float=1. if en_descente else smoothstep(0.,.95,u.jet_height)
	var compression:=sin(PI*reception/.32)
	for i in flammes.size():
		var jet=flammes[i]
		if not is_instance_valid(jet):continue
		jet.visible=apte and (actif or en_descente or u.jet_height>.08)
		if jet.visible:
			var longueur:=.41+.055*sin(temps*35.+i) if actif or en_descente else .14
			jet.scale.y=longueur
			jet.position.y=-.33-longueur*.5
			reacteurs[i].rotation.x=-.19*vol if u.running else .0
		else:reacteurs[i].rotation.x=0.
	if not apte or (vol<=0. and compression<=0.):return
	# Chaînes hanche, genou, cheville. Le pied hérite des rotations des deux parents.
	# Les bras, le casque et les armes suivent la pose de visée actuelle du torse.
	var poids:=maxf(vol,compression)
	var bas:=Vector3.DOWN*(.125*compression)
	var haut:=autour(Vector3(0,1.02,0),(.18 if u.running else -.07)*vol+.21*compression).translated(bas)
	for i in [0,1,6,7,8,9,12,13]:u.parts[i].transform=haut*u.parts[i].transform
	for cote in 2:
		var i:=2+2*cote
		var x:float=.118 if cote else -.118
		var avance:float=(.52 if cote else .16)+.045*sin(temps*4.+cote*PI)
		var angle:float=avance*vol+.53*compression
		var flexion:float=(.84 if cote else .65)*vol+1.06*compression
		var cuisse:=autour(Vector3(x,1.,0),-angle).translated(bas)
		var tibia:=cuisse*autour(Vector3(x,.548,0),flexion)
		var pied:=tibia*autour(Vector3(x,.14,.0),angle-flexion+.31*vol)
		for couple in [[i,cuisse],[i+1,tibia],[10+cote,pied]]:
			var piece=u.parts[couple[0]]
			piece.transform=piece.transform.interpolate_with(couple[1],poids)
