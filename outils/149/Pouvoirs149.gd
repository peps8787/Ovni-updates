extends Node3D
# Les libellés et les coûts reprennent le grimoire du Temple.
const NOMS=preload("res://play/Controls.gd").POWERS
const COUTS=[15,15,28,8,18,24,0,18,38,28,45,8,18,18,12]
var m
var corps
var sk
var anim
var mains=[]
var lames=[]
var canon
var sabres=false
var hauteur=0.
var vitesse=0.
var plonge=false
var energie=100.
var bulle=0.
var absorption=0.
var recharge=0.
var bouclier
var utilisations=0
var dernier=""
var avant=Vector3.ZERO
var clip=""
var confus={}
var allies=[]
var tenu={}
var controle
var lame
var cible
var vol=0.
var touches=[]
var marques={}

func installer(mission):
	m=mission
	corps=preload("res://joueur/Joueur2284.glb").instantiate()
	add_child(corps)
	sk=corps.get_node("Skeleton3D")
	anim=corps.get_node("AnimationPlayer")
	anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for n in sk.get_children():
		if not n is MeshInstance3D:continue
		n.visible=n.name not in [&"Crane",&"Squelette_humain"]
		for i in n.mesh.get_surface_count():
			var mat=n.get_active_material(i).duplicate()
			mat.vertex_color_use_as_albedo=true
			n.set_surface_override_material(i,mat)
	for i in 2:
		mains.append(sk.find_bone("RightHand_029" if i==0 else "LeftHand_010"))
		var sabre=Node3D.new()
		add_child(sabre)
		m.decor.tube(sabre,Vector3.ZERO,.033,.29,m.decor.mat("22384b"))
		m.decor.tube(sabre,Vector3.UP*.7,.028,1.14,m.decor.mat("56efff" if i==0 else "abfc9f",true))
		lames.append(sabre)
	canon=Node3D.new()
	add_child(canon)
	m.decor.tube(canon,Vector3.UP*.18,.061,.46,m.decor.mat("1c2a38"))
	m.decor.tube(canon,Vector3.UP*.47,.038,.17,m.decor.mat("587187"))
	m.decor.tube(canon,Vector3.UP*.56,.037,.04,m.decor.mat("56efff",true))
	bouclier=MeshInstance3D.new()
	var forme=SphereMesh.new()
	forme.radius=1.26
	forme.height=2.52
	forme.radial_segments=24
	forme.rings=10
	var mat=m.decor.mat("50dfff",true)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a=.19
	forme.material=mat
	bouclier.mesh=forme
	add_child(bouclier)
	bouclier.hide()
	hide()

func cadrer():
	visible=m.mode==m.Mode.SOL
	if not visible:return
	var oeil=m.position_pilote
	var base=m.regard()
	var recul=base*Vector3(.68,.62,3.55)
	if recul.y<0.:recul*=minf(1.,(oeil.y-.38)/(-recul.y))
	for b in m.front.obstacles:
		var contact=b.grow(.16).intersects_segment(oeil,oeil+recul)
		if contact!=null:recul=(contact-oeil)*.95
	m.cam.position=oeil+recul
	m.cam.look_at(oeil-base.z*22.)
	corps.position=oeil-Vector3.UP*1.65
	corps.rotation.y=m.lacet+PI
	corps.visible=recul.length()>.83
	bouclier.position=oeil-Vector3.UP*.68
	canon.visible=not sabres and corps.visible
	var d=(-base.z+Vector3.UP*.14).normalized()
	for i in 2:
		var main=sk.global_transform*sk.get_bone_global_pose(mains[i])
		var arme=lames[i]
		var axe=(d+Vector3.UP*.87+base.x*(1 if i==0 else -1)*(.38-m.delai*3.)).normalized()
		arme.visible=sabres and corps.visible and (i==1 or vol<=0.)
		arme.transform=Transform3D(Basis(Quaternion(Vector3.UP,axe)),main.origin)
		if i==0:canon.transform=Transform3D(Basis(Quaternion(Vector3.UP,d)),main.origin)

func avancer(dt):
	if m.mode!=m.Mode.SOL:return
	recharge=maxf(0.,recharge-dt)
	bulle=maxf(0.,bulle-dt)
	absorption=maxf(0.,absorption-dt)
	bouclier.visible=bulle>0. or absorption>0.
	energie=clampf(energie+dt*(-7. if bulle>0. else 6.),0.,100.)
	if energie<=0.:bulle=0.
	if hauteur>0. or vitesse!=0.:
		vitesse-=dt*16.
		hauteur=maxf(0.,hauteur+vitesse*dt)
		if hauteur==0.:
			vitesse=0.
			if plonge:
				plonge=false
				onde(8.,true)
	var bouge=avant.distance_squared_to(m.position_pilote)>.00001
	avant=m.position_pilote
	var choix="Combat" if sabres else "Tir"
	if m.delai>0. and sabres:choix="Sabre"
	elif recharge>.29:choix="Force"
	elif bouge:choix="Course"
	if hauteur>0.:choix="Saut" if vitesse>0. else "Chute"
	if choix!=clip:
		clip=choix
		anim.play(clip,.09)
	if anim.current_animation_position+dt>=anim.current_animation_length:anim.seek(0.,true)
	anim.advance(dt)
	if vol>0.:lancer(dt)

func encaisser(points):
	if absorption>0.:
		energie=minf(100.,energie+points*2.)
		return 0
	return points if bulle<=0. else 0

func viser(portee,angle):
	var liste=[]
	for u in m.front.rouges:
		var d=m.centre(u)-m.position_pilote
		if d.length_squared()>portee*portee:continue
		if (-m.regard().z).dot(d.normalized())<angle or not m.accessible(m.centre(u),u):continue
		liste.append(u)
	liste.sort_custom(func(a,b):return score(a,angle)<score(b,angle))
	return liste

func score(u,angle):
	var d=m.centre(u)-m.position_pilote
	return d.length()-(10. if angle>0. else 0.)*d.normalized().dot(-m.regard().z)

func frapper(axe):
	m.delai=.46
	m.tirs+=1
	var avant_ko=m.front.morts
	var touche=false
	for u in m.front.rouges.duplicate():
		var d=m.centre(u)-m.position_pilote
		if d.length()>2.7 or d.normalized().dot(axe)<.15 or not m.accessible(m.centre(u),u):continue
		m.front.toucher(u,3)
		touche=true
	for i in 2:
		var d=m.centre(i)-m.position_pilote
		if m.front.chars[i]>0 and d.length()<6.3 and d.normalized().dot(axe)>.4 and m.accessible(m.centre(i),i):
			m.endommager149(i,2)
			touche=true
	if touche:
		m.touches+=1
		m.temoin=.16
	m.victimes+=m.front.morts-avant_ko

func projeter(u,dir,n):
	if u.camp!="Droideka":
		for i in n:
			var p=u.pos+dir*.36
			if absf(p.x)>36. or p.z< -37. or p.z>22. or not m.front.libre(p,.4):break
			u.pos=p
	u.immobilise=m.front.tick+10

func onde(r,radial):
	for u in viser(r,-1. if radial else .59).slice(0,20):
		var d=u.pos-m.position_pilote
		d.y=0.
		projeter(u,d.normalized(),12)
		m.front.toucher(u,2 if radial else 1)
		m.decor.projectile(m.position_pilote,u.pos+Vector3.UP,0,true)

func convertir(u,temporaire):
	m.front.rouges.erase(u)
	tenu.erase(u)
	u.pos.y=0.
	if temporaire:confus[u]=m.front.tick+120
	else:allies.append(u)
	var signe=m.decor.tube(self,u.pos+Vector3.UP*2.35,.20,.06,m.decor.mat("5affce",true))
	marques[u]=signe

func pas():
	for u in tenu.keys():
		var t=tenu[u]-m.front.tick
		if t<=0 or u.vie<=0:
			tenu.erase(u)
			u.pos.y=0.
			if u.vie>0:m.front.toucher(u,2)
		else:u.pos.y=1.8*minf(1.,minf(t,18-t)*.22)
	for u in confus.keys():
		if confus[u]<=m.front.tick or (m.front.rouges.is_empty() and m.front.reserve.is_empty()):
			confus.erase(u)
			marques[u].queue_free()
			marques.erase(u)
			m.front.rouges.append(u)
	if m.front.tick%12!=0 or m.front.rouges.is_empty():return
	for u in allies+confus.keys():
		if not m.front.rouges:break
		var i=floori(m.front.tick/12.)%m.front.rouges.size()
		var ennemi=m.front.rouges[i]
		if m.centre(u).distance_to(m.centre(ennemi))<24. and m.front.degage(m.centre(u),m.centre(ennemi)):
			m.decor.projectile(m.centre(u),m.centre(ennemi),0,false)
			m.front.toucher(ennemi,1)

func lancer(dt):
	var a=lame.position
	vol+=dt
	lame.position=a.move_toward(cible if vol<.64 else m.position_pilote,dt*38.)
	lame.rotate_y(dt*32.)
	for u in m.front.rouges.duplicate():
		if u in touches or touches.size()>=4:continue
		var p=m.centre(u)
		if Geometry3D.get_closest_point_to_segment(p,a,lame.position).distance_to(p)<1.17 and m.front.degage(a,p):
			m.front.toucher(u,3)
			touches.append(u)
	if vol>=.64 and (lame.position.distance_to(m.position_pilote)<.24 or vol>1.8):
		lame.queue_free()
		vol=0.

func utiliser(i):
	if m.mode!=m.Mode.SOL or m.fin or m.plage.pause or i<0 or i>=NOMS.size():return
	var id=NOMS[i]
	if recharge>0. or energie<COUTS[i] or (id=="Lancer" and vol>0.):
		m.annoncer("Recharge en cours")
		return
	var liste=[]
	if i in [0,3,4,7,8,9,10,13]:
		liste=viser(16. if i==10 else (22. if i==7 else 28.),-1. if i==10 else (.48 if i in [4,7] else .87))
		if liste.is_empty():
			m.annoncer("Aucune cible visible à portée")
			return
	var debut=m.front.morts
	match id:
		"Attirer":
			var u=liste[0]
			var d=m.position_pilote-u.pos
			d.y=0.
			projeter(u,d.normalized(),clampi(int((d.length()-1.6)/.36),0,56))
		"Pousser","360°":onde(11.,id=="360°")
		"Lever","Groupe":
			for u in liste.slice(0,1 if id=="Lever" else 5):
				tenu[u]=m.front.tick+18
				u.immobilise=tenu[u]
		"Soin":
			m.vie=minf(100.,m.vie+22.)
			for u in m.front.bleus:
				if u.pos.distance_to(m.position_pilote)<8.:u.vie=2
		"Bulle":bulle=0. if bulle>0. else 6.
		"Lancer":
			vol=.001
			lame=lames[0].duplicate()
			add_child(lame)
			lame.show()
			lame.position=m.position_pilote
			lame.rotation.z=PI*.5
			cible=m.centre(liste[0])
			touches.clear()
		"Contrôle":
			if controle:
				allies.erase(controle)
				marques[controle].queue_free()
				marques.erase(controle)
				m.front.rouges.append(controle)
			controle=liste[0]
			convertir(controle,false)
		"Éclairs":
			for u in liste.slice(0,4):
				m.decor.projectile(m.position_pilote-Vector3.UP*.22,m.centre(u),0,true)
				m.front.toucher(u,3)
		"Stase","Confusion":
			for u in liste.slice(0,4 if id=="Stase" else 3):convertir(u,id=="Confusion")
		"Saut":
			if hauteur>0.:return
			vitesse=8.
		"Plongeon":
			if hauteur>0.:
				vitesse=-13.
				plonge=true
			else:onde(8.,true)
		"Absorber":absorption=3.
	m.victimes+=m.front.morts-debut
	energie-=COUTS[i]
	recharge=.65
	utilisations+=1
	dernier="Ralliement" if id=="Stase" else id
	m.annoncer(dernier+" • %d / 100"%int(energie),1.2)
