extends RefCounted

# Pièces indépendantes. Les axes et l'animation appartiennent à la scène copiée.
var corps:CharacterBody3D
var mat:={}
var teinte:Color

func fixer(parent:Node, enfant:Node, nom:String, point:Vector3):
	enfant.name=nom
	parent.add_child(enfant)
	enfant.owner=corps
	enfant.position=point
	return enfant

func piece(parent:Node, nom:String, forme:PrimitiveMesh, centre:Vector3, taille:Vector3, couleur:String, angle:=0.0) -> MeshInstance3D:
	var m:MeshInstance3D=fixer(parent,MeshInstance3D.new(),nom,centre)
	forme.material=mat[couleur]
	m.mesh=forme
	m.scale=taille
	m.rotation.z=angle
	return m

func rond(parent:Node, nom:String, centre:Vector3, taille:Vector3, couleur:String, angle:=0.0):
	var s:=SphereMesh.new()
	s.radial_segments=24
	s.rings=12
	return piece(parent,nom,s,centre,taille,couleur,angle)

func tube(parent:Node, nom:String, centre:Vector3, haut:float, bas:float, hauteur:float, couleur:String, segments:=12, angle:=0.0):
	var c:=CylinderMesh.new()
	c.radial_segments=segments
	c.top_radius=haut
	c.bottom_radius=bas
	c.height=hauteur
	return piece(parent,nom,c,centre,Vector3.ONE,couleur,angle)

func creer(p:Dictionary, accent:Color) -> CharacterBody3D:
	teinte=accent
	corps=CharacterBody3D.new()
	corps.name=p.role
	var couleurs:={"email":accent,"acier":Color("d4e5e9"),"nuit":Color("152338"),"vitre":Color("081327"),"or":Color("f7b957"),"lumiere":Color("7dfff8"),"tissu":accent.darkened(.42)}
	for nom in couleurs:
		var m:=StandardMaterial3D.new()
		m.albedo_color=couleurs[nom]
		m.roughness=.22 if nom=="vitre" else .45
		m.metallic=.42 if nom in ["or","acier"] else .08
		if nom=="lumiere":
			m.emission_enabled=true
			m.emission=couleurs[nom]
		mat[nom]=m
	var collision:CollisionShape3D=fixer(corps,CollisionShape3D.new(),"Collision",Vector3(0,1,0))
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.39
	capsule.height=2.0
	collision.shape=capsule
	var buste:Node3D=fixer(corps,Node3D.new(),"Buste",Vector3(0,.84,0))
	var tete:Node3D=fixer(buste,Node3D.new(),"Tete",Vector3(0,.81,0))
	# L'avant correspond à -Z.
	rond(tete,"Casque",Vector3.ZERO,Vector3(.78,.68,.69),"email")
	rond(tete,"Bordure",Vector3(0,-.013,-.118),Vector3(.721,.513,.54),"or" if p.role=="Reine" else "acier")
	rond(tete,"Visiere",Vector3(0,-.017,-.136),Vector3(.705,.477,.548),"vitre")
	rond(buste,"Thorax",Vector3(0,.30,0),Vector3(.65,.66,.45),"email")
	tube(buste,"Col",Vector3(0,.49,0),.285,.23,.095,"or",24)
	tube(buste,"Ceinture",Vector3(0,.045,0),.246,.26,.125,"nuit").scale.z=.8
	rond(buste,"Medaille",Vector3(0,.33,-.207),Vector3(.17,.17,.07),"or")
	rond(buste,"Coeur",Vector3(0,.33,-.234),Vector3(.092,.092,.032),"lumiere")
	if p.cape:
		var cape:MeshInstance3D=tube(buste,"Cape",Vector3(0,-.07,.241),.235,.47,1.08,"tissu",16)
		cape.scale.z=.29
		cape.rotation.x=-.19
	for s in [-1,1]:
		var cote:="Gauche" if s<0 else "Droit"
		rond(tete,"Oeil"+cote,Vector3(.121*s,-.013,-.395),Vector3(.058,.136,.043),"lumiere",s*.065)
		rond(tete,"Ecouteur"+cote,Vector3(s*.37,-.014,.004),Vector3(.09,.225,.21),"or")
		var bras:Node3D=fixer(buste,Node3D.new(),"Bras"+cote,Vector3(.355*s,.37,0))
		bras.rotation.z=s*.16
		rond(bras,"Epauliere",Vector3.ZERO,Vector3(.312,.30,.34) if p.role=="Chevalier" else Vector3(.248,.26,.30),"acier")
		tube(bras,"Coude",Vector3(0,-.194,0),.072,.081,.235,"nuit")
		tube(bras,"Gantelet",Vector3(0,-.373,-.016),.105,.091,.224,"email")
		tube(bras,"Bracelet",Vector3(0,-.466,-.016),.096,.096,.045,"or")
		rond(bras,"Poing",Vector3(0,-.546,-.04),Vector3(.185,.2,.205),"nuit")
		var jambe:Node3D=fixer(corps,Node3D.new(),"Jambe"+cote,Vector3(s*.15,.846,0))
		jambe.rotation.z=s*.057
		tube(jambe,"Cuisse",Vector3(0,-.18,0),.121,.097,.338,"nuit")
		rond(jambe,"Genou",Vector3(0,-.375,-.051),Vector3(.203,.214,.175),"acier")
		tube(jambe,"Botte",Vector3(0,-.559,0),.136,.119,.342,"email")
		tube(jambe,"Anneau",Vector3(0,-.666,0),.129,.129,.054,"or")
		rond(jambe,"Pied",Vector3(0,-.74,-.057),Vector3(.285,.219,.403),"nuit")
	if p.role=="Reine":
		tube(tete,"Diademe",Vector3(0,.285,0),.246,.223,.09,"or",24)
		for i in 8:
			var a:=TAU*i/8
			var h:=.18 if i%2==0 else .109
			tube(tete,"Fleuron"+str(i),Vector3(.211*sin(a),.31+h*.5,.211*cos(a)),0,.077,h,"or",5)
		rond(tete,"Pierre",Vector3(0,.317,-.239),Vector3(.073,.092,.047),"lumiere")
	elif p.role=="Mage":
		tube(tete,"Bord",Vector3(0,.228,0),.46,.461,.044,"or",24)
		tube(tete,"Chapeau",Vector3(0,.454,0),.018,.33,.449,"tissu",16,-.16)
	elif p.role=="Chevalier":
		rond(tete,"Cimier",Vector3(0,.277,.075),Vector3(.11,.324,.52),"tissu")
		tube(tete,"Front",Vector3(0,.182,-.287),0,.072,.113,"or",4)
	else:
		tube(tete,"Antenne",Vector3(.233,.341,.074),.016,.016,.276,"nuit")
		rond(tete,"Signal",Vector3(.233,.49,.074),Vector3.ONE*.083,"lumiere")
	if p.baton:
		var bras:=buste.get_node("BrasGauche")
		var baton:Node3D=fixer(bras,Node3D.new(),"Sceptre",Vector3(-.06,-.55,-.073))
		baton.rotation.z=.23
		tube(baton,"Hampe",Vector3(0,.19,0),.023,.024,1.55,"or")
		tube(baton,"Calice",Vector3(0,.972,0),.11,.039,.096,"or",8)
		rond(baton,"Orbe",Vector3(0,1.119,0),Vector3.ONE*.183,"lumiere")
	if p.epee:
		var bras:=buste.get_node("BrasDroit")
		var lame:Node3D=fixer(bras,Node3D.new(),"Epee",Vector3(.054,-.558,-.092))
		lame.rotation.z=-.49
		tube(lame,"Poignee",Vector3.ZERO,.028,.028,.29,"or")
		piece(lame,"Garde",BoxMesh.new(),Vector3(0,.161,0),Vector3(.324,.048,.083),"or")
		tube(lame,"Lame",Vector3(0,.62,0),.016,.095,.878,"acier",4)
		tube(lame,"Fil",Vector3(0,.618,-.045),.009,.019,.811,"lumiere",5).rotation.x=.091
	_animer()
	return corps

func _animer():
	var anim:=Animation.new()
	anim.length=3.0
	anim.loop_mode=Animation.LOOP_LINEAR
	for nom in ["Buste","Buste/Tete","Buste/BrasGauche","Buste/BrasDroit"]:
		var pos:bool=nom=="Buste"
		var t:=anim.add_track(Animation.TYPE_POSITION_3D if pos else Animation.TYPE_ROTATION_3D)
		anim.track_set_path(t,NodePath(nom))
		anim.track_set_interpolation_type(t,Animation.INTERPOLATION_CUBIC)
		var pivot:Node3D=corps.get_node(nom)
		for i in 9:
			var angle:=TAU*i/8
			var temps:=anim.length*i/8
			if pos:anim.position_track_insert_key(t,temps,pivot.position+Vector3.UP*.021*sin(angle))
			else:
				var rot:=pivot.rotation
				if nom=="Buste/Tete":rot.y=.245*sin(angle)
				else:rot.x=.074*sin(angle+signf(pivot.position.x))
				anim.rotation_track_insert_key(t,temps,Quaternion.from_euler(rot))
	var lib:=AnimationLibrary.new()
	lib.add_animation("Veille",anim)
	var lecteur:=AnimationPlayer.new()
	lecteur.name="AnimationPlayer"
	corps.add_child(lecteur)
	lecteur.owner=corps
	lecteur.add_animation_library("",lib)
	lecteur.autoplay="Veille"
