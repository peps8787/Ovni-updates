extends "res://ovni/Partenaire117.gd"

var leader
var cible
var geste=-1.
var main=0
var touche=false
var parade=0.
var avance=0.
var impacts=0
var blocages=0
const Programme=preload("res://auto134/Programme.gd")
var programme={}
var consigne=""

func portee134():
	return programme.get("distance",16.4)*.1

func installer(c):
	name="Ahsoka"
	leader=c
	aspect.free()
	aspect=preload("res://ahsoka133/Corps.gd").new()
	collision_layer=0
	collision_mask=6
	motion_mode=MOTION_MODE_FLOATING
	var volume=CollisionShape3D.new()
	volume.shape=CapsuleShape3D.new()
	volume.shape.height=1.65
	volume.shape.radius=.29
	volume.position.y=.92
	add_child(volume)
	add_child(aspect)
	ecart=-1.
	if not aspect.monter():return false
	if not placer(c,null):
		ecart=1.
		if not placer(c,null):return false
	rotation.y=c.cap
	return true

func ouvert(c,u):
	return c.hostile(u) and not c.jeu.manual.blocked(global_position+Vector3.UP*1.1,u.centre())

func soutient(c):
	if not is_visible_in_tree() or c!=leader or not is_instance_valid(cible) or c.menace!=cible:return false
	if not c.permis() or c.jeu.manual.frozen or c.jeu.manual.finished or c.jeu.duo.actif:return false
	if global_position.distance_to(c.global_position)>6.5 or not ouvert(c,cible) or not c.degage(cible):return false
	if c.jeu.manual.blocked(c.global_position+Vector3.UP,global_position+Vector3.UP):return false
	return global_position.distance_to(cible.global_position)<2.05 or avance>0.

func penser(c,_ami):
	decision=.12
	var tr=aspect.moteur.trajet
	var p=global_position
	var chef=c.global_position
	var but=chef+Vector3(tr.formation*ecart,0,tr.retrait).rotated(Vector3.UP,c.cap)
	var face=Vector3(sin(c.cap),0,cos(c.cap))
	var distance=p.distance_to(chef)
	var u=c.menace
	if not c.permis() or not ouvert(c,u) or chef.distance_to(u.global_position)>12.:u=null
	if cible!=u:
		geste=-1.
		avance=0.
		cible=u
	if is_instance_valid(u):
		face=c.plat(u.global_position-p).normalized()
		var vers=c.plat(u.global_position-chef).normalized()
		var axe=vers.rotated(Vector3.UP,.40*ecart)
		but=chef+axe*minf(4.5,chef.distance_to(u.global_position))
		if chef.distance_to(u.global_position)<6.:
			but=u.global_position-axe.rotated(Vector3.UP,.42*ecart)*1.12
		consigne=""
		if programme:
			consigne=Programme.decider(Programme.regles(programme,"Ahsoka"),c.vie,distance,p.distance_to(u.global_position),repetitions>3)
			var cote=1. if programme.flanc=="droite" else -1.
			if programme.approche=="alternee" and int(duree/1.5)%2:cote=-cote
			if consigne=="flanc":but=p+face.rotated(Vector3.UP,cote*tr.detour)*tr.contour
			elif consigne=="suivre":but=chef
			elif consigne=="couvrir":but=chef+vers*minf(1.3,chef.distance_to(u.global_position)*.55)
			elif consigne=="frapper":but=p if p.distance_to(u.global_position)<tr.arret else u.global_position-face*.85
			elif consigne=="approcher":
				var angle=0. if programme.approche=="directe" else cote*tr.angle
				but=u.global_position-vers.rotated(Vector3.UP,angle)*.74
				if chef.distance_to(u.global_position)>5.:but=chef+vers.rotated(Vector3.UP,angle*.35)*4.65
		elif p.distance_to(u.global_position)<1.36:but=p
		if distance>tr.retour or c.vie<=22. or c.epuisee:but=chef+vers*1.25
	elif distance>2.:face=c.plat(but-p).normalized()
	if distance>7.:but=chef
	if p.z>=38. and but.z<38. and absf(p.x)>3.4:but=Vector3(0,p.y,40.)
	if p.z<=28. and but.z>28. and absf(p.x)>3.4:but=Vector3(0,p.y,26.)
	if p.z>79. and but.z<=79. and absf(p.x)>14.:but=Vector3(signf(p.x)*11.,p.y,81.)
	var v=c.plat(but-p)
	direction=v.normalized() if v.length()>.28 else Vector3.ZERO
	vitesse=6.4 if distance>5. else (4.8 if cible else 3.8)
	if programme and distance<=5.:vitesse=1.25+.65*programme.vitesse
	if not face.is_zero_approx():rotation.y=atan2(face.x,face.z)

func defendre(c):
	if parade>0. or not c.permis():return
	var tirs=c.jeu.actions.shots
	for i in range(tirs.size()-1,maxi(-1,tirs.size()-17),-1):
		var tir=tirs[i]
		if tir.returned or not is_instance_valid(tir.node) or not c.hostile(tir.source) or tir.left<=0.:continue
		var a=tir.node.global_position
		if global_position.distance_squared_to(a)>12.:continue
		var b=a+tir.direction*minf(tir.left,.8)
		for j in 2:
			var segment=aspect.segment(j)
			var points=Geometry3D.get_closest_points_between_segments(a,b,segment[0],segment[1])
			if points[0].distance_to(points[1])>.37 or c.jeu.manual.blocked(segment[0],a):continue
			c.jeu.obo.release_object("tir",tir.node)
			tirs.remove_at(i)
			parade=.36
			blocages+=1
			signaler(c,"parade")
			return

func signaler(c,quoi):
	var n=c.neurones120
	if n and n.pilote.has_method("observer133"):n.pilote.observer133(self,c,quoi)

func jouer(c,dt):
	var ecole=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
	if ecole and programme:aspect.moteur=ecole.corps.moteur
	var debut=global_position
	avance=maxf(0.,avance-dt)
	parade-=dt
	if cible!=c.menace or not is_instance_valid(cible) or not c.hostile(cible):decision=0.
	# Partenaire117 gère les collisions, les marches et les détours du duo.
	geste_dt=0.
	super.pas(c,null,minf(dt,.04))
	var contact=is_instance_valid(cible) and c.permis() and ouvert(c,cible)
	var hauteur=-.1
	if contact:
		var but=cible.centre()
		if debut.distance_to(but)-global_position.distance_to(but)>.001:avance=.28
		hauteur=clampf((but.y-global_position.y-1.22)*1.3,-.6,.6)
		if cadence<=0. and global_position.distance_to(cible.global_position)<=portee134() and (not programme or consigne in ["frapper","couvrir"]):
			geste=0.
			cadence=programme.get("tempo",6.3)*.1
			var choix=programme.get("main","alternance")
			main=1-main if choix=="alternance" else int(choix=="droite")
			touche=false
	else:geste=-1.
	if geste>=0.:
		geste+=minf(dt,.04)/(programme.get("coupe",46)*.01)
		if geste>1.:geste=-1.
	var amicale=programme.size()>0 and not contact and not marche and c.vie>60. and global_position.distance_to(c.global_position)<aspect.moteur.trajet.salut
	aspect.expression=move_toward(aspect.expression,.75 if amicale else 0.,dt*2.5)
	aspect.animer(dt,marche,{"vitesse":vitesse,"cible":contact,"geste":geste,"main":main,"hauteur":hauteur,"code":programme})
	if aspect.temps<.28:return
	defendre(c)
	if not contact or touche or geste<.32 or geste>.68:return
	var lame=aspect.segment(main)
	var point=cible.centre()
	if Geometry3D.get_closest_point_to_segment(point,lame[0],lame[1]).distance_to(point)>.48:return
	if c.jeu.manual.blocked(lame[0],point) or c.en_travers(c.global_position+Vector3.UP,lame[0],point):return
	if c.en_travers(c.jeu.walker.global_position+Vector3.UP,lame[0],point):return
	touche=true
	var pv=cible.health
	c.jeu.manual.slice_target(cible,lame[0],(point-lame[0]).normalized(),14.,"Ahsoka",-133)
	if is_instance_valid(cible) and cible.health<pv:
		impacts+=1
		signaler(c,"frappe")
