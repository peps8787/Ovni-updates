extends RefCounted
# Capacités du menu, attraction groupée et suites de télékinésie.
# Le soin reste conditionné aux PV dans le duel et dans la Tribune.
const PORTEE := {"Saut":3.8,"Plongeon":5.5,"360°":6.6,"Bulle":6.6,"Absorber":13.,
	"Attirer":12.,"Pousser":9.,"Lever":9.,"Groupe":6.6,"Attraction":13.,
	"Lancer":15.,"Contrôle":12.,"Confusion":12.,"Stase":13.,"Éclairs":12.,
	"Écraser":9.,"Télékinésie":14.}
var dernier := ""
var usages := {}
var prochain := {}
var prochain_choix := 0.
var objet
var but:Vector3
var precedent:Vector3
var portage := 0.
var vol := 0.

func disponible(d):
	if is_instance_valid(objet):return null
	for p in d.jeu.props:
		if not is_instance_valid(p) or not p is RigidBody3D or not p.has_method("begin_lift") or not p.has_method("launch"):continue
		if p.suspended or p in d.op.grip or p==d.jeu.actions.held or p.linear_velocity.length()>4.:continue
		if p.global_position.distance_squared_to(d.boss.global_position)>144. or d.op.blocked(d.boss.centre(),p.global_position):continue
		return p
	return null

func choisir(d,distance:float,liste:Array)->float:
	if d.temps<prochain_choix:return float(PORTEE.get(d.pouvoir121s,6.6))
	prochain_choix=d.temps+.28
	var proches:=0
	var soldats:=0
	for u in liste:
		if u.global_position.distance_squared_to(d.boss.global_position)<49.:proches+=1
		if u!=d.jeu.walker and u!=d.alina() and u.has_method("take_damage"):soldats+=1
	var choix:=""
	var meilleur:=-INF
	for art in PORTEE:
		if art==dernier or d.temps<prochain.get(art,0.) or distance>PORTEE[art]:continue
		if art in ["Contrôle","Confusion","Stase"] and not soldats and not d.has_method("esprit121u"):continue
		if art=="Télékinésie" and not disponible(d):continue
		var note:float=randf_range(0.,.75)-2.*float(usages.get(art,0))
		if proches>=3 and art in ["360°","Groupe","Bulle","Plongeon"]:note+=1.
		if distance>=7. and art in ["Lancer","Éclairs","Attraction","Télékinésie"]:note+=.8
		if d.boss.health<42. and art in ["Bulle","Absorber"]:note+=.8
		if note>meilleur:
			meilleur=note
			choix=art
	if choix!="":d.pouvoir121s=choix
	return float(PORTEE.get(d.pouvoir121s,6.6))

func special(d,liste:Array)->bool:
	var art:String=d.pouvoir121s
	dernier=art
	usages[art]=int(usages.get(art,0))+1
	prochain[art]=d.temps+(8. if art in ["Absorber","Bulle","Contrôle","Stase","Confusion"] else 3.)
	prochain_choix=0.
	if art not in ["Écraser","Télékinésie"]:return false
	for u in liste:
		var point:Vector3=u.global_position+Vector3.UP
		if d.boss.centre().distance_to(point)>PORTEE[art] or d.op.blocked(d.boss.centre(),point):continue
		if art=="Télékinésie":
			var p=disponible(d)
			if not p or d.op.blocked(p.global_position,point):continue
			p.begin_lift()
			objet=p
			but=point
			portage=.4
			vol=1.2
		else:
			if u==d.jeu.walker:
				if d.op.absorption<=0.:
					d.jeu.pilot.lift=-8.
					d.jeu.pro_damage(4. if d.op.defending else 15.)
			elif u==d.alina():u.intercepter107(d.boss,d.boss.centre(),point,3.,true)
			else:
				u.take_damage(15.,d.boss.index,art)
				if u.health>0. and u.has_method("launch"):u.launch(Vector3.DOWN*10.,Vector3.RIGHT*2.,d.boss.index,art)
			d.op.trace(d.boss.centre(),point,Color("65d9ff"))
		d.op.say(art)
		return true
	# Une cible peut sortir de portée pendant la préparation.
	return true

func avancer(d,dt:float):
	if not is_instance_valid(objet):return
	if d.boss.health<=0.:
		finir()
		return
	if portage>0.:
		portage-=dt
		if portage>0.:
			objet.update_lift(dt,objet.global_position+Vector3.UP*.65,Vector3.FORWARD)
			return
		precedent=objet.global_position
		objet.launch((but-precedent).normalized()*23.+Vector3.UP*2.,Vector3(2.,3.,1.))
		return
	vol-=dt
	var point:Vector3=objet.global_position
	if vol<=0. or d.op.blocked(precedent,point):
		objet=null
		return
	for u in d.cibles():
		var torse:Vector3=u.global_position+Vector3.UP
		var contact:=Geometry3D.get_closest_point_to_segment(torse,precedent,point)
		if contact.distance_squared_to(torse)>1. or d.op.blocked(contact,torse):continue
		if u==d.jeu.walker:
			if d.op.absorption<=0.:d.jeu.pro_damage(4. if d.op.defending else 15.)
		elif u==d.alina():u.intercepter107(d.boss,d.boss.centre(),torse,3.,true)
		else:u.take_damage(15.,d.boss.index,"Télékinésie")
		objet=null
		return
	precedent=point

func finir():
	if is_instance_valid(objet) and objet.suspended:objet.drop_lift()
	objet=null
