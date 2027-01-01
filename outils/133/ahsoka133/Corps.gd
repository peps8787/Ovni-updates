extends Node3D
# Les orientations des segments sont calculées dans le repère du personnage (+Z).
var rig:Skeleton3D
var idx={}
var axes={}
var echec=false
var phase=0.
var mouvement=0.
var temps=0.
var lames=[]
var portee=[.83,1.04]

func monter():
	var gltf=GLTFDocument.new()
	var etat=GLTFState.new()
	etat.handle_binary_image=GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	var data=FileAccess.get_file_as_bytes("res://ahsoka133/Ahsoka.dat")
	if gltf.append_from_buffer(data,"",etat)!=OK:return false
	var avatar=gltf.generate_scene(etat)
	if not avatar:return false
	add_child(avatar)
	var rigs=avatar.find_children("*","Skeleton3D",true,false)
	if rigs.size()!=1:return false
	rig=rigs[0]
	for i in rig.get_bone_count():idx[rig.get_bone_name(i)]=i
	for m in avatar.find_children("*","MeshInstance3D",true,false):m.extra_cull_margin=1.6
	for a in ["Bass","Buste","Tete","Natte"]:
		if not idx.has(a):return false
	for i in 2:
		var s=["L","R"][i]
		for a in ["Bras","Coude","Main","Cuisse","Genou","Pied","Sabre","Lekku","Pagne"]:
			if not idx.has(a+s):return false
		for duo in [["Bras","Coude"],["Coude","Main"]]:
			axes[duo[0]+s]=rig.get_bone_rest(idx[duo[1]+s]).origin.normalized()
		var lien=BoneAttachment3D.new()
		rig.add_child(lien)
		lien.bone_name="Sabre"+s
		var lame=Node3D.new()
		lien.add_child(lame)
		lame.position.y=.107
		lames.append(lame)
		var vert=Color(.20,1.,.34) if i else Color(.82,1.,.19)
		tube(lame,portee[i],.016,Color("f1ffdd"))
		tube(lame,portee[i]+.006,.026,Color(vert,.63))
		tube(lame,portee[i]+.012,.041,Color(vert,.19))
	animer(0.,false,{})
	return true

func tube(parent,h,r,c):
	var forme=CylinderMesh.new()
	forme.height=h
	forme.radial_segments=10
	forme.rings=1
	forme.top_radius=r
	forme.bottom_radius=r
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=c
	if c.a<1.:
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode=BaseMaterial3D.CULL_BACK
	forme.material=mat
	var m=MeshInstance3D.new()
	m.mesh=forme
	m.position.y=h*.5
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)

func tourner(n,x,y=0.,z=0.):
	rig.set_bone_pose_rotation(idx[n],Quaternion.from_euler(Vector3(x,y,z)))

func orienter(n,direction,initial):
	var parent=rig.get_bone_parent(idx[n])
	var base=rig.get_bone_global_pose(parent).basis.get_rotation_quaternion()
	rig.set_bone_pose_rotation(idx[n],base.inverse()*Quaternion(initial,direction.normalized()))

func segment(i):
	var p=rig.global_transform*rig.get_bone_global_pose(idx[["SabreL","SabreR"][i]])
	return [p*Vector3(0,.107,0),p*Vector3(0,.107+portee[i],0)]

func animer(dt,marche,etat):
	temps+=dt
	var vitesse=etat.get("vitesse",0.)
	mouvement=move_toward(mouvement,clampf(vitesse/3.2,.35,1.) if marche else 0.,dt*7.)
	phase=fposmod(phase+dt*clampf(vitesse*3.35,5.,15.),TAU)
	var pas=sin(phase)*mouvement
	var cible=etat.get("cible",false)
	var frappe=etat.get("geste",-1.)
	var attaque=sin(PI*clampf(frappe,0.,1.))
	var gauche=etat.get("main",1)==0
	var signe=1. if gauche else -1.
	var pivot=signe*attaque*cos(PI*frappe)
	var repos=.011*sin(temps*2.7)
	position.y=.003+.045*pas*pas-.032*attaque
	tourner("Bass",0.,.09*pas)
	tourner("Buste",.055*mouvement+.11*attaque+repos,-.19*pas+.65*pivot,-.045*pas)
	tourner("Tete",-.06*mouvement-repos,.1*pas-.49*pivot,.025*pas)
	tourner("Natte",.08*pas-.16*mouvement,.08*pivot)
	for i in 2:
		var s=["L","R"][i]
		var k=1. if i==0 else -1.
		var foul=pas*k
		var plie=mouvement*maxf(0.,-cos(phase)*k)*.96+.12*attaque
		tourner("Cuisse"+s,-.62*foul-.40*plie+k*.13*attaque,0.,-.07*k)
		tourner("Genou"+s,plie)
		tourner("Pied"+s,.43*foul-.44*plie,0.,.07*k)
		tourner("Pagne"+s,-.43*foul-.15*plie)
		tourner("Lekku"+s,.06*foul+.14*attaque,0.,.09*pivot)
		var geste=attaque if k==signe else 0.
		var balaye=cos(PI*frappe)
		var bras=Vector3(k*.40,-.88,.08-.45*foul)
		var avant=Vector3(k*.14,-.38-.28*foul,.92)
		var lame=Vector3(k*.70,.39-.33*k,.78)
		if cible:
			bras.z+=.26
			avant.y+=.61
			lame=Vector3(k*.48,.86,.54)
		bras=bras.lerp(Vector3(k*(.07+.97*balaye),-.38,1.),geste)
		avant=avant.lerp(Vector3(k*(balaye*1.35-.34),-.06+.55*balaye,1.),geste)
		lame=lame.lerp(Vector3(k*(balaye*1.85-.24),etat.get("hauteur",-.10)+.91*balaye,1.),geste)
		orienter("Bras"+s,bras,axes["Bras"+s])
		orienter("Coude"+s,avant,axes["Coude"+s])
		# La paume suit l'avant-bras. L'axe de la poignée reste dans le poing.
		tourner("Main"+s,-.06,.08*k)
		orienter("Sabre"+s,lame,Vector3.UP)
		lames[i].scale.y=clampf(temps*3.7,.001,1.)
