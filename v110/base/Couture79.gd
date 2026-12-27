extends RefCounted

# Personnage adulte de 1,84 m. Géométrie locale, sans script dans la scène exportée.
var racine:CharacterBody3D
var mat:={}
var buste:Node3D
var tete:Node3D
var bras:Array=[]

func poser(p:Node,n:Node3D,nom:String,x:Vector3)->Node3D:
	n.name=nom
	p.add_child(n,true)
	n.owner=racine
	n.position=x
	return n

func volume(p:Node,nom:String,x:Vector3,rayon:Vector3,c:String,angle:=0.0):
	var s:=SphereMesh.new()
	s.radial_segments=18
	s.rings=10
	s.height=2.
	s.radius=1.
	s.material=mat[c]
	var m:=MeshInstance3D.new()
	m.mesh=s
	poser(p,m,nom,x)
	m.scale=rayon
	m.rotation.z=angle
	return m

# Chaque coupe définit hauteur, deux rayons et décalage. La fente s'ouvre vers le bas.
func coupe(p:Node,nom:String,c:String,profils:Array,fente:=false):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat[c])
	const N:=28
	var dernier:=PackedVector3Array()
	for niveau in profils:
		var y:=float(niveau[0])
		var z:=float(niveau[3]) if niveau.size()>3 else 0.
		var x:=float(niveau[4]) if niveau.size()>4 else 0.
		var arc:=clampf((.89-y)*.92,0.,.70) if fente else 0.
		var cercle:=PackedVector3Array()
		for i in N+1:
			var a:=.53+arc+(TAU-2.*arc)*i/N
			var plisse:=1.+.045*arc*sin(13.*a)
			cercle.append(Vector3(x+sin(a)*float(niveau[1])*plisse,y,z-cos(a)*float(niveau[2])*plisse))
			if i>0 and not dernier.is_empty():
				for pt in [dernier[i-1],dernier[i],cercle[i],dernier[i-1],cercle[i],cercle[i-1]]:
					st.add_vertex(pt)
		dernier=cercle
	st.index()
	st.generate_normals()
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	poser(p,m,nom,Vector3.ZERO)
	return m

func creer(plan:Dictionary,accent:Color)->CharacterBody3D:
	racine=CharacterBody3D.new()
	racine.name="Muse"
	var habit:String=plan.get("tenue","Bustier")
	var couleurs:={"peau":"d48c70","or":"efbc6d","soie":accent,"velours":accent.darkened(.42),"cuir":"201426","iris":"51b7aa","cheveux":"29172c","levres":"ab254b","ivoire":"ffe6cd"}
	if plan.get("blonde",false):couleurs.cheveux="cb8745"
	for k in couleurs:
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(couleurs[k])
		m.metallic=.76 if k=="or" else .18 if k in ["cuir","soie"] else 0.
		m.roughness=.32 if k in ["cuir","or","soie","levres"] else .64
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat[k]=m
	var col:=CollisionShape3D.new()
	var forme:=CapsuleShape3D.new()
	forme.height=1.86
	forme.radius=.3
	col.shape=forme
	poser(racine,col,"Collision",Vector3(0,.93,0))
	buste=poser(racine,Node3D.new(),"Buste",Vector3.ZERO)
	tete=poser(buste,Node3D.new(),"Tete",Vector3(0,1.682,0))
	coupe(tete,"Visage","peau",[[-.116,.016,.027,-.044],[-.098,.052,.061,-.027],[-.057,.083,.086,-.013],[-.012,.094,.1],[.064,.093,.092],[.108,.06,.062],[.121,.008,.01]])
	volume(tete,"ChignonBas",Vector3(0,.009,.071),Vector3(.123,.14,.095),"cheveux")
	volume(tete,"Coiffure",Vector3(0,.089,.009),Vector3(.11,.069,.118),"cheveux")
	volume(tete,"Meche",Vector3(.039,.072,-.084),Vector3(.082,.025,.022),"cheveux",-.48)
	volume(tete,"Nez",Vector3(0,-.035,-.095),Vector3(.012,.024,.014),"peau")
	volume(tete,"Sourire",Vector3(0,-.069,-.094),Vector3(.026,.007,.006),"levres")
	coupe(buste,"Cou","peau",[[1.43,.083,.074],[1.516,.052,.052],[1.626,.054,.054]])
	coupe(buste,"RasDuCou","cuir",[[1.519,.054,.055],[1.543,.054,.055]])
	volume(buste,"Pendentif",Vector3(0,1.51,-.059),Vector3(.013,.021,.009),"or")
	coupe(buste,"Silhouette","peau",[[.89,.12,.099],[.97,.18,.131,.013],[1.04,.183,.126,.012],[1.12,.148,.106],[1.18,.119,.091],[1.24,.125,.095],[1.35,.165,.118,-.008],[1.424,.17,.107],[1.459,.185,.085],[1.492,.071,.061]])
	var lingerie:=habit=="Lingerie"
	var robe:=habit=="Robe"
	coupe(buste,"Body","velours",[[.873,.07,.092],[.92,.166,.134,.01],[.971,.193,.145,.013],[1.027,.192,.137,.012],[1.047,.186,.134,.01]])
	coupe(buste,"Ceinture","or",[[1.036,.19,.139,.009],[1.049,.187,.136,.009]])
	if not lingerie:
		coupe(buste,"Corset","soie",[[1.04,.187,.138,.008],[1.124,.152,.108],[1.18,.124,.096],[1.25,.134,.103],[1.336,.167,.133,-.012]])
		for i in 5:volume(buste,"Bouton",Vector3(0,1.13+i*.039,-.105-.006*absf(i-1)),Vector3.ONE*.008,"or")
	if robe:
		coupe(racine,"JupeFendue","soie",[[.082,.355,.286,.034],[.28,.302,.227,.03],[.61,.226,.173],[.79,.215,.156],[.93,.217,.157,.012],[1.043,.193,.143,.01]],true)
	elif not lingerie:
		coupe(racine,"Basque","soie",[[.786,.238,.167],[.972,.207,.158,.013],[1.038,.194,.14,.01]])
	for s in [-1.,1.]:
		var cote:="G" if s<0 else "D"
		var x:float=.037*s
		volume(tete,"Cils",Vector3(x,-.004,-.094),Vector3(.029,.012,.007),"cuir",s*.15)
		volume(tete,"Oeil",Vector3(x,-.007,-.096),Vector3(.022,.008,.006),"ivoire",s*.15)
		volume(tete,"Iris",Vector3(x,-.006,-.102),Vector3(.009,.009,.003),"iris")
		volume(tete,"Pupille",Vector3(x,-.006,-.104),Vector3(.005,.007,.002),"cuir")
		volume(tete,"Sourcil",Vector3(x,.022,-.093),Vector3(.029,.004,.005),"cheveux",-.1*s)
		volume(tete,"Boucle",Vector3(.1*s,-.056,-.014),Vector3(.009,.037,.009),"or")
		volume(tete,"Ondulation",Vector3(.092*s,-.089,.065),Vector3(.044,.211,.065),"cheveux",.12*s)
		if plan.get("diademe",false):
			volume(tete,"Couronne",Vector3(0,.123,-.079),Vector3(.105,.012,.036),"or")
			volume(tete,"Fleuron",Vector3(.042*s,.144,-.092),Vector3(.018,.051,.014),"or",-.38*s)
		volume(buste,"Decollete",Vector3(.08*s,1.372,-.081),Vector3(.091,.088,.092),"peau")
		volume(buste,"Balconnet",Vector3(.081*s,1.345,-.096),Vector3(.095,.076,.092),"soie",s*.25)
		volume(buste,"Bretelle",Vector3(.127*s,1.426,-.094),Vector3(.009,.078,.012),"or",-.072*s).rotation.x=.64
		var epaule:=poser(buste,Node3D.new(),"Bras"+cote,Vector3(.185*s,1.444,0))
		bras.append(epaule)
		epaule.rotation.z=s*.13
		volume(epaule,"Epaule",Vector3(0,-.024,0),Vector3(.066,.075,.069),"peau")
		coupe(epaule,"Bras","peau",[[-.34,.04,.04],[-.295,.044,.047],[-.161,.052,.052],[-.06,.062,.059],[-.019,.063,.06]])
		coupe(epaule,"Gant","cuir",[[-.56,.028,.03,-.05,-s*.038],[-.45,.036,.038,-.03,-s*.02],[-.36,.046,.048],[-.24,.052,.052]])
		coupe(epaule,"Bracelet","or",[[-.266,.054,.054],[-.25,.054,.054]])
		volume(epaule,"Main",Vector3(-s*.044,-.61,-.056),Vector3(.028,.077,.039),"cuir",-.21*s)
		volume(epaule,"Pouce",Vector3(-s*.047,-.599,-.087),Vector3(.013,.035,.017),"cuir")
		var jambe:=poser(racine,Node3D.new(),"Jambe"+cote,Vector3(.099*s,0,0))
		coupe(jambe,"Cuisse","peau",[[.44,.059,.068,-.024],[.5,.063,.07,-.022],[.655,.076,.085],[.811,.097,.1],[.914,.103,.109],[.994,.076,.088]])
		coupe(jambe,"Cuissarde","cuir",[[.065,.043,.041,.016],[.149,.035,.039,.023],[.305,.058,.068,.018],[.413,.059,.066,-.007],[.502,.066,.074,-.021],[.63,.081,.088,-.007]])
		coupe(jambe,"Galon","or",[[.608,.081,.089,-.007],[.631,.082,.09,-.007]])
		volume(jambe,"Escarpin",Vector3(0,.067,-.051),Vector3(.052,.058,.111),"cuir",0.).rotation.x=-.2
		coupe(jambe,"Talon","or",[[.001,.013,.013,.031],[.084,.034,.033,.031]])
	volume(buste,"Bijou",Vector3(0,1.329,-.148),Vector3(.018,.024,.012),"or")
	_animer()
	return racine

func _animer():
	var anim:=Animation.new()
	anim.length=3.
	anim.loop_mode=Animation.LOOP_LINEAR
	for n in [buste,tete,bras[0],bras[1]]:
		var t:=anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(t,racine.get_path_to(n))
		anim.track_set_interpolation_type(t,Animation.INTERPOLATION_CUBIC)
		for i in 9:
			var a:=i*TAU/8
			var r:Vector3=n.rotation
			if n==tete:
				r.y=.22*sin(a)
				r.z=.045*cos(a)
			elif n==buste:r.y=.051*sin(a-.46)
			else:r.x=.057*cos(a)*signf(n.position.x)
			anim.rotation_track_insert_key(t,i*3./8.,Quaternion.from_euler(r))
	var lib:=AnimationLibrary.new()
	lib.add_animation("Veille",anim)
	var lecteur:=AnimationPlayer.new()
	poser_lecteur(lecteur)
	lecteur.add_animation_library("",lib)
	lecteur.autoplay="Veille"

func poser_lecteur(n:AnimationPlayer):
	n.name="AnimationPlayer"
	racine.add_child(n)
	n.owner=racine
