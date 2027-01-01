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
	get_child(0).rotation.y=0.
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

const Libre=preload("res://auto134/PartitionLibre.gd")
var moteur
var expression=0.

# Couche physique du Temple. Le laboratoire, le banc et le carnet conservent
# les postures originales. +Z avant, +X gauche du personnage dans ce modèle.
var engagement=0.
var pas_duel=Vector3.ZERO
var amorce=0.
var dernier_angle=0.
var fin_liaison=0.
var pose_liaison={}
var lacet_liaison=0.

func duel(v,racine,etat,dt,libre,attaque,pas):
	var actif=etat.get("duel",false)
	engagement=move_toward(engagement,1. if actif else 0.,dt*7.)
	var lien=etat.get("liaison",false)
	var part=racine.z if libre else attaque
	var appui=etat.get("pas_local",Vector3.ZERO).limit_length(4.)*.25
	pas_duel=pas_duel.lerp(appui,1.-exp(-dt*13.))
	var r=engagement
	var preparation=0.
	var coupe=attaque
	if libre and actif:
		var h=etat.horloge
		var instant=etat.geste*h.duree
		var poids=smoothstep(0.,Libre.BORD,instant)
		var sortie=smoothstep(0.,Libre.BORD,h.duree-instant)
		preparation=sin(PI*poids)
		# Accentuer le transfert au moment où la lame se présente à la cible.
		var portee=maxf(v["lame.L"].z,v["lame.R"].z)
		coupe=part*smoothstep(.35,.98,portee)*smoothstep(-.1,.9,cos(racine.x))
		if lien:
			# Pendant la course, éviter qu’une rotation complète ne tourne le
			# dos à l'ennemi. Les deux bras gardent leurs propres courbes.
			racine.x*=.32
			racine.y*=.32
			coupe*=.25
		elif etat.poses.saut:
			var corps=h.duree-2.*Libre.BORD
			var sommet=corps*(.10+.16*etat.poses.saut)
			var bord=minf(.3,minf(sommet,corps-sommet))
			var sol=absf(instant-Libre.BORD-sommet)-bord
			preparation+=smoothstep(-.12,0.,sol)*(1.-smoothstep(0.,.20,sol))*poids*sortie
	var k=1. if etat.main==0 else -1.
	var pivot=clampf(angle_difference(dernier_angle,racine.x)/maxf(.001,dt),-7.,7.)
	dernier_angle=racine.x
	amorce=lerpf(amorce,pivot/7.,1.-exp(-dt*16.))
	var retrait=etat.get("choc",0.)/.23
	var retour=sin(PI*retrait)
	var defense=etat.get("levee",0.)
	var choc=clampf(etat.get("parade",0.)/.36,0.,1.)
	var renvoi=sin(PI*choc)
	if lien:
		# Une parade imminente redresse le pivot du geste de couverture.
		racine.x*=1.-maxf(defense,renvoi)
		racine.y*=1.-maxf(defense,renvoi)
	var cote=1. if etat.get("main_parade",0)==0 else -1.
	var libre_garde=(1.-part)*r
	var allure=pas_duel.length()
	var balancier=sin(temps*4.4)*.035
	# Genoux, bassin et buste démarrent le coup. La tête compense le pivot.
	v.bassin+=Vector3(.028,r*(k*(.11*coupe-.09*preparation)+.115*amorce),-.04*pas_duel.x)*r
	v.buste+=Vector3(.092+.10*coupe+.06*preparation-.13*retour-.09*renvoi+balancier,
		-.19*amorce+.14*k*(preparation-coupe)+.15*cote*renvoi,
		-.11*pas_duel.x-.06*k*coupe+.07*cote*defense)*r
	v.tete+=Vector3(-.09-.065*coupe,-clampf(.42*racine.x+.55*v.buste.y,-.65,.65),.06*pas_duel.x)*r
	for i in 2:
		var s=COTES[i]
		var signe=1. if i==0 else -1.
		var devant=signe*k
		var pli=r*(.25+.22*preparation+.12*coupe+.16*renvoi)*(1.-.52*allure)
		# Une jambe reste porteuse. Décaler l’autre dans la vraie direction
		# du déplacement, y compris lors des esquives et des pas en arrière.
		var jambe="DEF-thigh"+s
		var genou="DEF-shin"+s
		if libre and part>0.:
			var course=part*allure*(1. if lien else .70)
			v[jambe].x=lerpf(v[jambe].x,-.44*signe*pas*pas_duel.z-.18,course)
			v[genou].x=lerpf(v[genou].x,.35+.38*maxf(0.,-cos(phase)*signe),course)
		elif allure>.01:
			v[jambe].x+=signe*pas*.44*(1.-pas_duel.z)*r
		v[jambe]+=Vector3(-.5*pli-devant*(.11+.10*coupe)*(1.-.68*allure),0.,
			-signe*(.11+.07*coupe)+signe*pas*pas_duel.x*.31)*r
		v[genou].x=minf(1.48,v[genou].x+pli)
		# Garde asymétrique. La main libre couvre le centre pendant l'armé.
		var garde_haute=.5+.5*devant
		var presentation=Vector3(signe*(.27+.24*garde_haute),-.56+.18*garde_haute,.68)
		var parade=Vector3(signe*(.63-.93*garde_haute),-.06+.89*garde_haute,.72)
		var poids_garde=clampf(libre_garde*.74+(part*.34 if lien else 0.),0.,1.)
		v["haut"+s]=v["haut"+s].lerp(presentation,poids_garde)
		v["avant"+s]=v["avant"+s].lerp(Vector3(-.30*signe,.23+.17*garde_haute,.92),poids_garde)
		v["lame"+s]=v["lame"+s].lerp(parade,poids_garde)
		if libre:
			# Les poignets suivent le pivot avec un léger retard.
			v["lame"+s].x-=amorce*.16*part
			v["avant"+s].y+=.12*preparation-.09*coupe
		if i==etat.get("main_impact",0):
			v["avant"+s]+=Vector3(signe*.12,.21,-.19)*retour
			v["lame"+s]+=Vector3(signe*.25,.26,-.12)*retour
		if i==etat.get("main_parade",0) and (defense>0. or choc>0.):
			# La lame vient couper le rayon puis chasse vers l'extérieur.
			var vers=etat.get("cote_parade",0.)
			var poids=maxf(defense,renvoi)
			v["haut"+s]=v["haut"+s].lerp(Vector3(vers,-.62,.76),poids)
			v["avant"+s]=v["avant"+s].lerp(Vector3(vers*.75-.48*signe,-.14,.91),poids)
			v["lame"+s]=v["lame"+s].lerp(Vector3(vers*.35+signe*(1.14*renvoi-.30),.93,.34-.47*renvoi),poids)
	# Raccorder la dernière garde à l’attaque sans décaler la fenêtre de dégâts.
	if lien:
		pose_liaison.clear()
		for s in COTES:
			for n in ["haut","avant","lame"]:pose_liaison[n+s]=v[n+s]
		lacet_liaison=racine.x
		fin_liaison=1.
	elif fin_liaison>0.:
		fin_liaison=maxf(0.,fin_liaison-dt/.12)
		var q=smoothstep(0.,1.,fin_liaison)
		for n in pose_liaison:v[n]=v[n].lerp(pose_liaison[n],q)
		racine.x=lerpf(racine.x,lacet_liaison,q)
	return racine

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
	var libre=f>=0. and f<=1. and etat.get("poses",{}).has("rythme")
	var attaque=0. if libre else sin(PI*clampf(f,0.,1.))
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
	var racine=Vector3.ZERO
	if libre:
		var h=etat.get("horloge",{})
		if not h:h=Libre.horloge(etat.poses)
		racine=Libre.appliquer(v,etat.poses,f,h,etat.get("duel",false))
	elif f>=0. and f<=1. and etat.get("poses",{}):
		preload("res://auto134/Geste.gd").appliquer(v,etat.poses,f,main)
	if etat.has("duel") and (etat.duel or engagement>0. or fin_liaison>0.):
		racine=duel(v,racine,etat,dt,libre,attaque,pas)
	get_child(0).rotation.y=racine.x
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
		poser(pied,(cuisse*genou).inverse()*Quaternion(Vector3.RIGHT,.32*signaux["flex"+s]*mouvement*(1.-racine.z)))
		var contact=rig.get_bone_global_pose(idx[pied])*rig.get_bone_global_rest(idx[pied]).affine_inverse()
		for z in [-.63,1.08]:sol=minf(sol,(contact*Vector3(1.524*k,0.,z)).y)
		if libre:
			bras(i,bassin*buste,v["haut"+s],v["avant"+s],v["lame"+s])
			continue
		var force=attaque if main==i else 0.
		if i==etat.get("main_parade",-1):force*=1.-etat.get("levee",0.)
		bras(i,bassin*buste,v["haut"+s].lerp(v["attaque"+s],force),v["avant"+s].lerp(v["coupe"+s],force),v["lame"+s].lerp(v["pointe"+s],force))
	position.y=.001-sol*ECHELLE+racine.y
	if etat.has("duel"):tracer(dt,etat.duel and (f>=0. or etat.parade>0. or etat.levee>0.))

# Déplacement en unités du fichier, converti dans les axes du parent.
func decaler(n,delta):
	var j=idx[n]
	var parent=rig.get_bone_parent(j)
	var base=rig.get_bone_global_rest(parent).basis
	rig.set_bone_pose_position(j,rig.get_bone_rest(j).origin+base.inverse()*delta)


# Un seul ruban dynamique pour les deux lames, sans lumière ni collision.
# Échantillons en coordonnées monde pour ne pas déplacer la trace avec le bras.
const PERSISTANCE=.075
var traines=[]
var surface_duel:ImmediateMesh
var reflet:StandardMaterial3D

func tracer(dt,actif):
	if surface_duel:surface_duel.clear_surfaces()
	if not actif or dt<=0. or dt>PERSISTANCE:
		traines.clear()
		return
	var paire=[segment(0),segment(1)]
	for tr in traines:tr.age+=dt
	while traines and (traines[0].age>PERSISTANCE or traines.size()>=6):traines.pop_front()
	traines.append({"age":0.,"paire":paire})
	var dessine=false
	for i in range(traines.size()-1,0,-1):
		var recent=traines[i]
		var ancien=traines[i-1]
		for main in 2:
			var a=recent.paire[main]
			var b=ancien.paire[main]
			var deplacement=a[1].distance_to(b[1])
			if deplacement>.75:continue
			var vitesse=deplacement/maxf(.001,ancien.age-recent.age)
			if vitesse<2.8:continue
			if not dessine:
				if not surface_duel:
					surface_duel=ImmediateMesh.new()
					reflet=StandardMaterial3D.new()
					reflet.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
					reflet.cull_mode=BaseMaterial3D.CULL_DISABLED
					reflet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
					reflet.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
					reflet.vertex_color_use_as_albedo=true
					var ruban=MeshInstance3D.new()
					ruban.name="Sillage"
					ruban.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					ruban.mesh=surface_duel
					add_child(ruban)
				surface_duel.surface_begin(Mesh.PRIMITIVE_TRIANGLES,reflet)
				dessine=true
			var couleur=Color("caff62") if main==0 else Color("57ffb0")
			var intensite=.34*smoothstep(2.8,7.5,vitesse)
			for indice in [0,1,2,2,1,3]:
				var brin=a if indice<2 else b
				var age=recent.age if indice<2 else ancien.age
				couleur.a=intensite*(1.-age/PERSISTANCE)*(.12 if indice%2==0 else 1.)
				surface_duel.surface_set_color(couleur)
				surface_duel.surface_add_vertex(to_local(brin[indice%2]))
	if dessine:surface_duel.surface_end()
