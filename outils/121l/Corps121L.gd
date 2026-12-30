extends Node3D
# Les deux modèles sont des GLB compacts lus sans importer de .godot dans le projet.
var os:Skeleton3D
var joints:Dictionary
var porteur
var arme:Node3D
var lumiere:OmniLight3D
var phase:=0.

func charger(chemin:String)->bool:
	var doc:=GLTFDocument.new()
	var etat:=GLTFState.new()
	etat.handle_binary_image=GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	if doc.append_from_buffer(FileAccess.get_file_as_bytes(chemin),"",etat)!=OK:return false
	var avatar:=doc.generate_scene(etat)
	if not avatar:return false
	add_child(avatar)
	var rigs:=avatar.find_children("*","Skeleton3D",true,false)
	if rigs.is_empty():return false
	os=rigs[0]
	for i in os.get_bone_count():joints[os.get_bone_name(i)]=i
	for m in avatar.find_children("*","MeshInstance3D",true,false):
		m.extra_cull_margin=1.6
	return true

func rex(soldat)->bool:
	if not charger("res://play/Rex121L.dat"):return false
	for i in 13:
		if not joints.has("segment"+str(i)):return false
	porteur=soldat
	name="CapitaineRex"
	process_priority=10
	_process(0.)
	return true

func _process(_dt):
	if not is_instance_valid(porteur):return
	# Les collisions, le fusil, l’état de chef et les tirs restent ceux du vrai Rex.
	visible=not porteur.corpse and not porteur.ragdoll and not porteur.vat_active
	if not visible:
		if porteur.ragdoll and not porteur.corpse:
			for m in porteur.parts:
				if is_instance_valid(m):m.show()
		return
	porteur.silhouette.hide()
	for i in 13:
		var segment=porteur.parts[i]
		segment.hide()
		var t:Transform3D=segment.transform
		var b:int=joints["segment"+str(i)]
		os.set_bone_pose(b,t)
	porteur.parts[13].show()

static func neon(noeud:Node3D,r:float,h:float,col:Color,y:float)->MeshInstance3D:
	var tube:=CylinderMesh.new()
	tube.top_radius=r
	tube.bottom_radius=r
	tube.height=h
	tube.radial_segments=12
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=col
	if col.a<1.:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tube.material=mat
	var m:=MeshInstance3D.new()
	m.mesh=tube
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	noeud.add_child(m)
	m.position.y=y
	return m

func anakin()->bool:
	set_process(false)
	if not charger("res://play/Duel121L.dat") or not joints.has("mainD"):return false
	var attache:=BoneAttachment3D.new()
	os.add_child(attache)
	attache.bone_name="mainD"
	arme=Node3D.new()
	attache.add_child(arme)
	arme.position.y=.155
	neon(arme,.019,1.14,Color("d9ffff"),.57)
	neon(arme,.031,1.15,Color(.07,.68,1.,.35),.575)
	neon(arme,.055,1.16,Color(.02,.41,1.,.20),.58)
	lumiere=OmniLight3D.new()
	lumiere.light_color=Color("279dff")
	lumiere.omni_range=2.55
	arme.add_child(lumiere)
	lumiere.position.y=.51
	return true

func plier(n:String,x:float,y:=0.,z:=0.):
	os.set_bone_pose_rotation(joints[n],Quaternion.from_euler(Vector3(x,y,z)))

func animer(t:float,ds:float,marche:float,frappe:float,poussee:float,parade:float):
	if not arme:return
	phase=fposmod(phase+ds*4.4,TAU)
	var pas:=sin(phase)*marche
	position.y= .033*absf(pas)+.004*sin(3.*t)
	arme.scale.y=maxf(.001,smoothstep(.72,1.04,t))
	lumiere.light_energy=arme.scale.y*1.65
	for cote in ["D","G"]:
		var sens:=1. if cote=="D" else -1.
		var pli:=maxf(0.,cos(phase)*sens)*marche
		plier("cuisse"+cote,-.44*pas*sens-.28*pli,0.,-.07*sens)
		plier("genou"+cote,.57*pli)
		plier("pied"+cote,.34*pas*sens-.25*pli)
	plier("hanches",.04,.10*pas)
	plier("torse",.08+.09*marche,-.22*pas+.67*frappe-.32*poussee,.06*pas)
	plier("tete",-.06,-.34*frappe+.11*pas)
	plier("brasD",.15*pas-.42*absf(frappe)-.32*parade,.38*frappe,.44+.23*frappe)
	plier("coudeD",-.19-.35*parade-.16*absf(frappe),.5*frappe)
	plier("mainD",.75+1.35*absf(frappe),.64*frappe,.27-1.10*parade-.73*absf(frappe))
	plier("brasG",-.26*pas-.88*poussee,-.24*poussee,-.54)
	plier("coudeG",-.12-.16*poussee)
