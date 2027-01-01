extends Node3D
## OVNI 135. Lecture du GLB original, animation dans le repère du modèle (+Z).
const FICHIER="res://ahsoka135/[XP]Ahsoka_Model.glb"
const SHA="41d3f229b00d647d714b825276816bab970e060e3c40ba3eead8f359bd43a606"
const ECHELLE=1.83/12.64
const POIGNEE=Vector3(6.379,1.016,.004)
const EMETTEUR=Vector3(6.379,1.776,.004)
const POINTE=Vector3(6.379,6.519,.004)
const COTES=[".L",".R"]
static var source:PackedScene
static var couleurs=[]
var rig:Skeleton3D
var idx={}
var global_repos={}
var local_repos={}
var axes={}
var lames=[]
var rangement=[]
var echec=false
var phase=0.
var mouvement=0.
var temps=0.
var garde=0.

static func charger():
	if source:return source.instantiate()
	if FileAccess.get_sha256(FICHIER)!=SHA:
		push_error("Ahsoka • Le GLB d’origine est absent ou modifié.")
		return null
	var g=GLTFDocument.new()
	var etat=GLTFState.new()
	etat.handle_binary_image=GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	if g.append_from_buffer(FileAccess.get_file_as_bytes(FICHIER),"",etat)!=OK:return null
	var original=g.generate_scene(etat)
	if not original:return null
	# On partage les textures et le maillage entre le laboratoire et les combats.
	var cache=PackedScene.new()
	if cache.pack(original)==OK:source=cache
	return original

func monter():
	var avatar=charger()
	if not avatar:return false
	add_child(avatar)
	avatar.scale=Vector3.ONE*ECHELLE
	var os=avatar.find_children("*","Skeleton3D",true,false)
	if os.size()!=1:return false
	rig=os[0]
	if rig.get_bone_count() not in [1047,1051]:return false # 4.4 crée 4 attaches pour les yeux et les dents.
	for i in rig.get_bone_count():
		var n=String(rig.get_bone_name(i))
		idx[n]=i
		global_repos[n]=rig.get_bone_global_rest(i).basis.get_rotation_quaternion()
		local_repos[n]=rig.get_bone_rest(i).basis.get_rotation_quaternion()
	var elements=avatar.find_children("*","MeshInstance3D",true,false)
	if elements.size()!=29:return false
	for m in elements:
		m.extra_cull_margin=6.
		if "saberShort" in String(m.name):
			lames.append(m)
			rangement.append(m.transform)
	if lames.size()!=2:return false
	for i in 2:
		var s=COTES[i]
		axes["bras"+s]=(pivot("DEF-forearm"+s)-pivot("DEF-upper_arm"+s)).normalized()
		axes["avant"+s]=(pivot("DEF-hand"+s)-pivot("DEF-forearm"+s)).normalized()
	pose_originale(false)
	return true

func pose_originale(active):
	rig.reset_bone_poses()
	phase=0.
	mouvement=0.
	garde=0.
	temps=0.
	position.y=0.
	for i in 2:
		if active:
			lames[i].transform=rangement[i]
			lames[i].set_surface_override_material(1,null)
			continue
		var s=COTES[i]
		var k=1. if i==0 else -1.
		if couleurs.size()==i:
			var lumiere=StandardMaterial3D.new()
			lumiere.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			lumiere.albedo_color=Color("f4ffce") if i==0 else Color("deffed")
			# Halo du matériau sur la surface d'origine, sans cylindre de substitution.
			var halo=ShaderMaterial.new()
			halo.shader=Shader.new()
			halo.shader.code="""
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
uniform vec3 teinte : source_color;
void vertex() {
	vec2 axe=vec2(6.379,0.004);
	VERTEX.xz=axe+(VERTEX.xz-axe)*3.1;
}
void fragment() {
	ALBEDO=teinte;
	ALPHA=0.35*pow(abs(dot(normalize(NORMAL),normalize(VIEW))),5.0);
}
"""
			halo.set_shader_parameter("teinte",Color("b1ff25") if i==0 else Color("00ff62"))
			lumiere.next_pass=halo
			couleurs.append(lumiere)
		lames[i].set_surface_override_material(1,couleurs[i])
	if not active:animer(0.,false,{})

func pivot(n):
	return rig.get_bone_global_rest(idx[n]).origin

# Rotation exprimée dans les axes de repos. Les orientations locales du rig
# sont toutes différentes, même pour les phalanges gauche et droite.
func poser(n,q):
	var r=global_repos[n]
	rig.set_bone_pose_rotation(idx[n],(local_repos[n]*r.inverse()*q*r).normalized())

func segment(i):
	var t=lames[i].global_transform
	return [t*EMETTEUR,t*POINTE]

func bras(i,torse,haut,avant,lame):
	var s=COTES[i]
	var k=1. if i==0 else -1.
	var humerus=Quaternion(axes["bras"+s],haut.normalized())
	var coude=Quaternion(humerus*axes["avant"+s],avant.normalized())*humerus
	poser("DEF-upper_arm"+s,torse.inverse()*humerus)
	poser("DEF-forearm"+s,humerus.inverse()*coude)
	var axe=Vector3(-.14*k,.30,1.).normalized()
	var inclinaison=Quaternion(coude*axe,lame.normalized())
	var main=Quaternion.IDENTITY.slerp(inclinaison,minf(1.,1.16/maxf(.001,inclinaison.get_angle())))*coude
	poser("DEF-hand"+s,coude.inverse()*main)
	var poignet=rig.get_bone_global_pose(idx["DEF-hand"+s]).origin
	var prise=poignet+main*(Vector3(k*2.965,6.76,.054)-pivot("DEF-hand"+s))
	var base=Basis(inclinaison*coude*Quaternion(Vector3.UP,axe))
	lames[i].transform=Transform3D(base,prise-base*POIGNEE)

var moteur
var expression=0.

func animer(dt,marche,etat):
	if not moteur:moteur=preload("res://ahsoka135/ProgrammeCorps.gd").new().ecrire(1)
	temps+=dt
	var vitesse=etat.get("vitesse",0.)
	var code=etat.get("code",{})
	mouvement=move_toward(mouvement,clampf(vitesse/3.2,.35,1.) if marche else 0.,dt*7.)
	phase=fposmod(phase+dt*code.get("rythme",100)*.01*clampf(vitesse*3.35,5.,15.),TAU)
	var pas=sin(phase)*mouvement
	garde=move_toward(garde,1. if etat.get("cible",false) else 0.,dt*5.)
	var f=etat.get("geste",-1.)
	var attaque=sin(PI*clampf(f,0.,1.))
	var main=etat.get("main",1)
	var arc=cos(PI*f)*code.get("elan",100)*.01
	var impulsion=pas*deg_to_rad(code.get("pas",35.5))*(1.-.56*attaque)
	var signaux={"fixe":1.,"pas":pas,"course":mouvement,"garde":garde,"frappe":attaque,"arc":arc,
		"pivot":(1. if main==0 else -1.)*attaque*cos(PI*f),"hauteur":etat.get("hauteur",-.1),
		"souffle":sin(temps*2.7),"veille":sin(temps*1.6)*(1.-garde),"foulee":impulsion,
		"sourire":clampf(etat.get("sourire",expression),0.,1.)}
	for s in COTES:
		var k=1. if s==".L" else -1.
		signaux["flex"+s]=mouvement*(1.-.56*attaque)*maxf(0.,-cos(phase)*k)*deg_to_rad(code.get("genou",55))+.17*attaque+.095*garde
		signaux["leve"+s]=maxf(0.,impulsion*k)
	var v=moteur.calcul(signaux)
	for n in v:
		if n.begins_with("p:"):decaler(n.substr(2),v[n])
		elif idx.has(n):poser(n,Quaternion.from_euler(v[n]))
	var bassin=Quaternion.from_euler(v.bassin)
	var buste=Quaternion.from_euler(v.buste)
	for n in ["DEF-spine","torso"]:poser(n,bassin)
	for n in ["DEF-spine.002","spine_fk.002"]:poser(n,buste)
	for n in ["DEF-spine.006","ORG-spine.006","head"]:poser(n,Quaternion.from_euler(v.tete))
	var sol=INF
	for i in 2:
		var s=COTES[i]
		var k=1. if i==0 else -1.
		var cuisse=Quaternion.from_euler(v["DEF-thigh"+s])
		var genou=Quaternion.from_euler(v["DEF-shin"+s])
		var pied="DEF-foot"+s
		poser(pied,(cuisse*genou).inverse()*Quaternion(Vector3.RIGHT,.32*signaux["flex"+s]*mouvement))
		var contact=rig.get_bone_global_pose(idx[pied])*rig.get_bone_global_rest(idx[pied]).affine_inverse()
		for z in [-.63,1.08]:sol=minf(sol,(contact*Vector3(1.524*k,0.,z)).y)
		var force=attaque if main==i else 0.
		bras(i,bassin*buste,v["haut"+s].lerp(v["attaque"+s],force),v["avant"+s].lerp(v["coupe"+s],force),v["lame"+s].lerp(v["pointe"+s],force))
	position.y=.001-sol*ECHELLE

# Déplacement en unités du fichier, converti dans les axes du parent.
func decaler(n,delta):
	var j=idx[n]
	var parent=rig.get_bone_parent(j)
	var base=rig.get_bone_global_rest(parent).basis
	rig.set_bone_pose_position(j,rig.get_bone_rest(j).origin+base.inverse()*delta)

