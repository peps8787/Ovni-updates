extends Node3D
# Groupe du joueur, indépendant des 203 soldats et des compteurs du Temple.
const PARTITION=preload("res://ovni/Partition117.gd")
const LIBRE=preload("res://auto134/PartitionLibre.gd")
const PROG=preload("res://auto134/Programme.gd")
const NOMS=["Alina","Ahsoka","B2","212"]
const MEMOIRE="user://equipe_iska149.cfg"
var m
var active=false
var membres=[]
var corps=[]
var codes=[{},{},{},{}]
var ecole
var impacts=[0,0,0,0]
var essais=0
var soins=0
var delais=[6,0,13,16]
var secourir=0
var action=-1.
var choix={}
var horloge={}
var touche=false
var style=0
var sessions=0
var valeurs=[0.,0.]
var memoire=ConfigFile.new()
var secteur=""
var grille=AStarGrid2D.new()
var arme

var cibles=[null,null,null,null]

func installer(mission):
	m=mission
	active=true
	secteur=("bleu" if m.plage.variante149 else "atelier" if m.front.plan else "plage")+str(m.plage.depart149)
	if memoire.load(MEMOIRE) not in [OK,ERR_FILE_NOT_FOUND]:
		memoire=null
	if not memoire:m.sauve149=false
	if memoire:
		var v=memoire.get_value(secteur,"scores",[0.,0.])
		var n=memoire.get_value(secteur,"sessions",0)
		if v is Array and v.size()==2 and v.all(func(x):return (x is int or x is float) and x>=0. and x<=100.) and n is int and n>=0:
			valeurs=v
			sessions=n
			style=choisir()
	ecole=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
	var versions=[]
	if ecole and ecole.autorise():
		versions=ecole.s.a.duo117.carnet.etat.versions
		for i in range(1,4):codes[i]=ecole.code(NOMS[i])
	var a=preload("res://best/Partenaire.gd").new()
	var h=preload("res://ahsoka133/Corps.gd").new()
	var modele=preload("res://ovni/Modele117.gd")
	corps=[a,h,modele.new(),modele.new()]
	for i in 4:
		var n=Node3D.new()
		n.name=NOMS[i]
		add_child(n)
		membres.append(n)
		n.add_child(corps[i])
		n.position=m.front.case_libre(Vector3([-1.9,1.9,-3.3,3.3][i],0,9.+i),.45)
		n.rotation.y=PI
		var ok=true
		if i==0:
			a.pilote_duo=true
			a.monter(true)
			arme=Node3D.new()
			add_child(arme)
			m.decor.tube(arme,Vector3.UP*.13,.05,.38,m.decor.mat("192835"))
			m.decor.tube(arme,Vector3.UP*.36,.034,.09,m.decor.mat("66e8f4",true))
		elif i==1:
			if codes[i] and ecole.corps and ecole.corps.moteur:h.moteur=ecole.corps.moteur
			ok=h.monter()
		else:ok=corps[i].monter(NOMS[i],PARTITION.compiler(versions,NOMS[i]))
		if not ok:
			n.hide()
			continue
		var l=Label3D.new()
		l.text=NOMS[i]
		l.position.y=2.24
		l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		l.pixel_size=.0033
		l.font_size=42
		l.outline_size=11
		l.modulate=Color("70ffdf" if i!=1 else "ffcb7a")
		l.visibility_range_end=23.
		n.add_child(l)
	grille.region=Rect2i(-36,-37,73,61)
	grille.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grille.update()
	for b in m.front.obstacles:
		var obstacle=b.grow(.58)
		for x in range(floori(obstacle.position.x),ceili(obstacle.end.x)+1):
			for z in range(floori(obstacle.position.z),ceili(obstacle.end.z)+1):
				if grille.is_in_bounds(x,z) and obstacle.has_point(Vector3(x,0,z)):grille.set_point_solid(Vector2i(x,z))
	for i in 4:
		if membres[i].visible:animer(i,false,null)

func choisir():
	# Alterner au départ, puis réessayer la formation opposée tous les six essais.
	if sessions<2:return sessions
	var meilleure=1 if valeurs[1]>valeurs[0] else 0
	return 1-meilleure if sessions%6==5 else meilleure

func enregistrer():
	if not active or not memoire or m.front.tick<100:return
	var score=clampf((impacts[0]+impacts[1]+impacts[2]+impacts[3]+soins)*40./m.front.horloge,0.,40.)
	score+=minf(30.,m.front.morts*30./350.)+(30. if m.issue=="Victoire" else 0.)
	valeurs[style]=lerpf(valeurs[style],score,.4) if sessions>=2 else score
	sessions+=1
	memoire.set_value(secteur,"scores",valeurs)
	memoire.set_value(secteur,"sessions",sessions)
	if memoire.save(MEMOIRE)!=OK:m.sauve149=false

func case_sol(p):
	var v=Vector2i(clampi(roundi(p.x),-36,36),clampi(roundi(p.z),-37,23))
	if not grille.is_point_solid(v):return v
	for r in range(1,7):
		for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q=v+dir*r
			if grille.is_in_boundsv(q) and not grille.is_point_solid(q):return q
	return v

func rejoindre(n,but):
	var p=n.position
	var direction=but-p
	if direction.length()<.23:return false
	if not m.front.degage(p,but):
		var trajet=grille.get_id_path(case_sol(p),case_sol(but))
		for j in range(mini(4,trajet.size()-1),-1,-1):
			var q=Vector3(trajet[j].x,0,trajet[j].y)
			if m.front.degage(p,q):
				direction=q-p
				break
	n.position=m.front.marcher(p,direction.limit_length(.53))
	if n.position.distance_to(p)<.025:
		var cote=direction.normalized().cross(Vector3.UP)
		n.position=m.front.marcher(p,cote*(.34 if n.position.x<0. else -.34))
	return n.position.distance_to(p)>.025

func au_poste():
	return active and membres[0].position.distance_to(m.front.POSTE)<=4.

func objectif(i):
	var u=cibles[i]
	var p=membres[i].position+Vector3.UP*1.23
	var f=m.front
	if f.tick%4!=i and u and u.vie>0 and u in f.rouges and f.degage(p,m.centre(u)):return u
	var dist=324. if i==1 else 576.
	u=null
	for e in f.rouges:
		var d=p.distance_squared_to(e.pos)
		if d<dist and f.degage(p,m.centre(e)):
			u=e
			dist=d
	cibles[i]=u
	return u

func pas():
	if not active:return
	if m.front.tick%10==0 and ecole and not ecole.autorise():
		codes=[{},{},{},{}]
	var chef=m.position_pilote
	chef.y=0.
	if m.mode!=m.Mode.SOL and not m.pret():
		chef=Vector3(clampf(chef.x,-15.,15.),0,minf(chef.z,6.-m.front.morts*.072))
	if m.pret() and m.distance_poste()<=6.:chef=m.front.POSTE
	secourir-=1
	for i in 4:
		var n=membres[i]
		if not n.visible:continue
		delais[i]-=1
		var cible=objectif(i)
		var x=[-1.6,1.6,-3.1,3.1][i]*(1. if style==0 else 1.65)
		var but=chef+Vector3(x,0,-1.7 if i<2 else 1.1).rotated(Vector3.UP,m.lacet if m.mode==m.Mode.SOL else 0.)
		var proche=cible and cible.pos.distance_to(chef)<(16. if style==0 else 19.)
		if i==1 and proche:
			but=cible.pos+(n.position-cible.pos).normalized()*1.04
		if i==0 and m.pret() and chef==m.front.POSTE:but=chef
		but.y=0.
		var marche=rejoindre(n,m.front.case_libre(but,.42))
		var d=cible.pos-n.position if cible else but-n.position
		if d.length()>.28:n.rotation.y=lerp_angle(n.rotation.y,atan2(d.x,d.z),.56)
		if n.position.distance_to(chef)<.85 and m.mode==m.Mode.SOL and not m.pret():
			n.position=m.front.marcher(n.position,(n.position-chef).normalized()*.22)
		animer(i,marche,cible)
		if not cible or delais[i]>0 or i==1:continue
		var p=n.position+Vector3.UP*1.32
		var q=m.centre(cible)
		if p.distance_to(q)>codes[i].get("salve",24) or not m.front.degage(p,q):continue
		delais[i]=clampi(int(codes[i].get("tempo",16)),8,25)
		m.decor.projectile(p,q,0,false)
		m.front.toucher(cible,1)
		impacts[i]+=1
	if m.mode==m.Mode.SOL and secourir<=0:
		for i in [3,2]:
			var n=membres[i]
			if n.visible and m.vie<=codes[i].get("soin",60) and n.position.distance_to(chef)<8. and m.front.degage(n.position+Vector3.UP,m.position_pilote):
				m.vie=minf(100.,m.vie+8.)
				soins+=1
				secourir=110
				m.annoncer(NOMS[i]+" • Soin +8",1.3)
				break

func animer(i,marche,cible):
	var a=corps[i]
	if i==0:
		a.restaurer()
		a.anim.advance(.1)
		if marche:
			a.promenade(.1)
			a.position=Vector3.ZERO
			a.rotation.y=0.
		var inv=a.sk.global_basis.inverse()*a.global_basis
		var b=a.bras[0]
		a.orienter(b[0],b[1],inv*Vector3(-.2,-.38,.8))
		a.orienter(b[1],b[2],inv*Vector3(.1,.32,1))
		arme.position=a.sk.global_transform*a.sk.get_bone_global_pose(b[2]).origin
		arme.basis=Basis(Quaternion(Vector3.UP,a.global_basis.z.normalized()))
	elif i==1:sabres(a,marche,cible)
	else:a.animer(.1,marche,PROG.geste(codes[i],"Tir" if cible else "Marche") if codes[i] else {})

func sabres(a,marche,cible):
	var distance=membres[1].position.distance_to(cible.pos) if cible else INF
	if choix and (not ecole or not ecole.autorise()):
		action=-1.
		choix={}
		horloge={}
	if action<0. and delais[1]<=0 and distance<1.84:
		choix=ecole.debut_geste(false,true) if codes[1] and ecole and ecole.autorise() else {}
		horloge=LIBRE.horloge(choix.poses) if choix.get("poses",{}).has("rythme") else {}
		touche=false
		action=0.
		essais+=1
	var duree=horloge.get("duree",codes[1].get("coupe",54)*.01)
	if action>=0.:
		action+=.1/duree
		if action>1.:
			action=-1.
			delais[1]=3
	a.animer(.1,marche,{"vitesse":4. if marche else 0.,"cible":cible!=null,"geste":action,"main":essais%2,
		"code":codes[1],"poses":choix.get("poses",{}),"horloge":horloge})
	if not cible or touche or distance>2.2 or action<0.:return
	if horloge:
		if minf(action,1.-action)*duree<LIBRE.BORD:return
	elif action<.32 or action>.68:return
	var point=m.centre(cible)
	for j in 2:
		var lame=a.segment(j)
		var sur_lame=Geometry3D.get_closest_point_to_segment(point,lame[0],lame[1])
		if sur_lame.distance_to(point)>.52 or not m.front.degage(lame[0],point):continue
		var avant=cible.vie
		m.front.toucher(cible,2)
		if cible.vie<avant:
			touche=true
			impacts[1]+=1
			if choix and ecole and ecole.autorise():
				choix.impacts+=1
				ecole.pending=true
		break
