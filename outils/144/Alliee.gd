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
const Libre=preload("res://auto134/PartitionLibre.gd")
var geste_appris={}
var horloge={}
var horloge_repos={}
var repos={}
var temps_repos=0.
var delai_repos=0.
var cap_desire=0.
var menace_vue
var couvre=false
var liaison={}
var temps_liaison=0.
var rythme_liaison={}
var reprise_liaison=0.
var main_parade=0
var main_impact=0
var choc=0.
var attente_couverture=0.
var ligne_tir=Vector3.ZERO
var tireur
var cote_parade=0.
var levee=0.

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
	cap_desire=c.cap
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

func interrompre_libre():
	if not horloge:return
	geste=-1.
	horloge={}
	geste_appris={}
	cadence=minf(cadence,.08)

func penser(c,_ami):
	decision=.12
	var tr=aspect.moteur.trajet
	var p=global_position
	var chef=c.global_position
	var but=chef+Vector3(tr.formation*ecart,0,tr.retrait).rotated(Vector3.UP,c.cap)
	var face=Vector3(sin(c.cap),0,cos(c.cap))
	var distance=p.distance_to(chef)
	# Utiliser les deux observations d’Alina sans modifier sa propre cible.
	menace_vue=c.menace
	var u=c.menace
	var permis=c.permis()
	if not permis or not ouvert(c,u) or chef.distance_to(u.global_position)>12.:u=null
	var proche=c.get("proche121")
	if permis and programme and proche!=u and is_instance_valid(proche) and chef.distance_squared_to(proche.global_position)<7.84:
		if (not u or chef.distance_to(u.global_position)>3.2) and ouvert(c,proche):u=proche
	if permis and programme and attente_couverture>0. and is_instance_valid(tireur):
		if (not u or chef.distance_to(u.global_position)>3.2) and chef.distance_squared_to(tireur.global_position)<=144. and ouvert(c,tireur):u=tireur
	couvre=false
	if cible!=u:
		interrompre_libre()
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
			consigne=Programme.agir(programme,"Ahsoka",c.vie,distance,p.distance_to(u.global_position),repetitions>3,repetitions,cadence,geste>=0.)
			var cote=1. if programme.flanc=="droite" else -1.
			if programme.approche=="alternee" and int(duree/1.5)%2:cote=-cote
			if consigne=="inverser":cote=-cote
			if consigne in ["flanc","inverser"]:but=p+face.rotated(Vector3.UP,cote*tr.detour)*tr.contour
			elif consigne=="reculer":but=p-face*1.1
			elif consigne=="suivre":but=chef
			elif consigne=="couvrir":but=chef+vers*minf(1.3,chef.distance_to(u.global_position)*.55)
			elif consigne=="frapper":but=p if p.distance_to(u.global_position)<tr.arret else u.global_position-face*.85
			elif consigne=="approcher":
				var angle=0. if programme.approche=="directe" else cote*tr.angle
				but=u.global_position-vers.rotated(Vector3.UP,angle)*.74
				if chef.distance_to(u.global_position)>5.:but=chef+vers.rotated(Vector3.UP,angle*.35)*4.65
		elif p.distance_to(u.global_position)<1.36:but=p
		var portee=chef.distance_to(u.global_position)
		# Laisser l’alliée charger sur le flanc, sans abandonner sa partenaire.
		# À courte portée, décaler le pied d’appel pour ne pas pousser Alina.
		var urgence=c.vie<=22. or c.epuisee or u!=c.menace or attente_couverture>0.
		couvre=urgence or consigne=="couvrir" or (portee>5. and c.get("action")!="assaut" and c.autonomie!="Menaces")
		if distance>tr.retour or couvre:
			var axe_garde=ligne_tir if attente_couverture>0. and u==tireur else vers
			but=chef+axe_garde*clampf(portee-1.05,.94,1.35)
			if portee<1.85:but=chef+vers.rotated(Vector3.UP,ecart*.96)*.98
			if programme and distance<=tr.retour:consigne="couvrir"
		elif programme and consigne=="approcher" and portee>5.:
			but=chef+vers.rotated(Vector3.UP,ecart*.16)*minf(4.65,programme.rappel-.45)
		elif programme and consigne=="frapper" and geste<0. and cadence>.08 and distance<3.8:
			but=u.global_position-face.rotated(Vector3.UP,.46*ecart)*minf(portee134()-.08,1.06)
	elif distance>2.:face=c.plat(but-p).normalized()
	if distance>7.:but=chef
	if p.z>=38. and but.z<38. and absf(p.x)>3.4:but=Vector3(0,p.y,40.)
	if p.z<=28. and but.z>28. and absf(p.x)>3.4:but=Vector3(0,p.y,26.)
	if p.z>79. and but.z<=79. and absf(p.x)>14.:but=Vector3(signf(p.x)*11.,p.y,81.)
	var v=c.plat(but-p)
	direction=v.normalized() if v.length()>.28 else Vector3.ZERO
	vitesse=6.4 if distance>5. else (4.8 if cible else 3.8)
	if programme and distance<=5.:vitesse=1.25+.65*programme.vitesse
	if not face.is_zero_approx():cap_desire=atan2(face.x,face.z)

# Préparer une parade du côté du tir. Un tir prévu ne donne ni blocage
# ni récompense. Seule la rencontre contrôlée dans defendre les autorise.
func anticiper(c,dt):
	var demande=0.
	attente_couverture=maxf(0.,attente_couverture-dt)
	if programme and c.permis() and parade<=0.:
		var tirs=c.jeu.actions.shots
		var torse=c.global_position+Vector3.UP*1.05
		var devant=global_position+Vector3.UP*1.15+global_basis.z*.69
		var meilleur=INF
		var candidat=null
		var origine
		var passage
		for i in range(tirs.size()-1,maxi(-1,tirs.size()-17),-1):
			var tir=tirs[i]
			if tir.returned or tir.left<=0. or not is_instance_valid(tir.node):continue
			var a=tir.node.global_position
			if a.distance_squared_to(torse)>100. or not c.hostile(tir.source):continue
			var b=a+tir.direction*minf(12.,tir.left)
			if Geometry3D.get_closest_point_to_segment(torse,a,b).distance_squared_to(torse)>.52:continue
			var miss=Geometry3D.get_closest_point_to_segment(devant,a,b)-devant
			var score=miss.length_squared()+.01*a.distance_squared_to(devant)
			if score>=meilleur:continue
			meilleur=score
			candidat=tir
			origine=a
			passage=miss
		if candidat and not c.jeu.manual.blocked(origine,torse):
			if attente_couverture<=0. or tireur!=candidat.source:decision=0.
			tireur=candidat.source
			attente_couverture=.48
			ligne_tir=c.plat(origine-torse).normalized()
			if passage.length_squared()<1.25 and global_basis.z.dot(-candidat.direction)>.1:
				main_parade=0 if passage.dot(global_basis.x)>=0. else 1
				cote_parade=clampf(passage.dot(global_basis.x),-.75,.75)
				demande=1.
	levee=move_toward(levee,demande,dt*(14. if demande>0. else 6.))

func enchainer(ecole,dt,contact):
	reprise_liaison=maxf(0.,reprise_liaison-dt)
	if not contact or not programme or not is_instance_valid(ecole) or geste>=0. or global_position.distance_to(cible.global_position)<=portee134()+.12:
		liaison={}
		return
	if not liaison and reprise_liaison<=0.:
		liaison=ecole.debut_geste(true)
		temps_liaison=0.
		reprise_liaison=.65
		if liaison:rythme_liaison=Libre.horloge(liaison.poses)
	if liaison:
		temps_liaison+=dt
		if temps_liaison>=rythme_liaison.duree:
			liaison={}
			reprise_liaison=.22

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
			main_parade=j
			levee=1.
			if c.jeu.manual.has_method("spark"):c.jeu.manual.spark(points[0])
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
	choc=maxf(0.,choc-dt)
	anticiper(c,dt)
	if (menace_vue!=c.menace and cible!=c.menace) or (is_instance_valid(cible) and not c.hostile(cible)):decision=0.
	# Partenaire117 gère les collisions, les marches et les détours du duo.
	geste_dt=0.
	super.pas(c,null,minf(dt,.04))
	var contact=is_instance_valid(cible) and c.permis() and ouvert(c,cible)
	if contact:
		var regard=c.plat(cible.global_position-global_position)
		if not regard.is_zero_approx():cap_desire=atan2(regard.x,regard.z)
	rotation.y=rotate_toward(rotation.y,cap_desire,dt*(10. if contact else 6.))
	var hauteur=-.1
	if not contact or not programme:interrompre_libre()
	if contact:
		var but=cible.centre()
		if debut.distance_to(but)-global_position.distance_to(but)>.001:avance=.28
		hauteur=clampf((but.y-global_position.y-1.22)*1.3,-.6,.6)
		if absf(angle_difference(rotation.y,cap_desire))<.55 and cadence<=0. and (not horloge or geste<0.) and global_position.distance_to(cible.global_position)<=portee134() and (not programme or consigne in ["frapper","couvrir"]):
			geste=0.
			geste_appris=ecole.debut_geste(false,true) if programme and is_instance_valid(ecole) else {}
			horloge=Libre.horloge(geste_appris.poses) if geste_appris.get("poses",{}).has("rythme") else {}
			cadence=horloge.duree+.08 if horloge else programme.get("tempo",6.3)*.1
			var choix=programme.get("main","alternance")
			main=1-main if choix=="alternance" else int(choix=="droite")
			touche=false
	else:geste=-1.
	if geste>=0.:
		if not programme:
			if horloge:geste=-1.
			horloge={}
			geste_appris={}
		if geste>=0.:geste+=dt/(horloge.duree if horloge else programme.get("coupe",46)*.01)
		if geste>1.:geste=-1.
	var amicale=programme.size()>0 and not contact and attente_couverture<=0. and not marche and c.vie>60. and global_position.distance_to(c.global_position)<aspect.moteur.trajet.salut
	aspect.expression=move_toward(aspect.expression,.75 if amicale else 0.,dt*2.5)
	var poses=geste_appris.get("poses",{})
	var libre=poses.has("rythme")
	var f=geste
	var h=horloge
	# Les gestes amicaux restent disponibles près d’Alina. La marche
	# ou la moindre menace rend immédiatement la main au déplacement du jeu.
	if not contact and amicale and attente_couverture<=0. and not is_instance_valid(c.menace) and is_instance_valid(ecole):
		delai_repos-=dt
		if delai_repos<=0. and not repos:
			repos=ecole.debut_geste(true)
			delai_repos=4.
			if repos:
				temps_repos=0.
				horloge_repos=Libre.horloge(repos.poses)
		if repos:
			temps_repos+=minf(dt,.04)
			h=horloge_repos
			f=temps_repos/h.duree
			poses=repos.poses
			if f>=1.:
				repos={}
				f=-1.
				delai_repos=4.
	else:repos={}
	# Superposition temporaire des pistes de garde pendant la course. Le temps
	# d'attaque (geste) reste négatif, même si une pointe passe près d'un ennemi.
	enchainer(ecole,dt,contact)
	if liaison:
		poses=liaison.poses
		h=rythme_liaison
		f=temps_liaison/h.duree
	var pas_local=global_basis.inverse()*c.plat(global_position-debut)/maxf(dt,.001)
	aspect.animer(dt,marche,{"vitesse":pas_local.length(),"cible":contact,"geste":f,"main":main,"hauteur":hauteur,"code":programme,"poses":poses,"horloge":h,
		"duel":contact or levee>0. or parade>0.,"pas_local":pas_local,"liaison":not liaison.is_empty(),"couvre":couvre,
		"levee":levee,"parade":parade,"main_parade":main_parade,"cote_parade":cote_parade,"choc":choc,"main_impact":main_impact})
	if aspect.temps<.28:return
	defendre(c)
	if not contact or touche or geste<0.:return
	if libre:
		if minf(geste,1.-geste)*horloge.duree<Libre.BORD:return
	elif geste<.32 or geste>.68:return
	var point=cible.centre()
	for bras in ([0,1] if libre else [main]):
		var lame=aspect.segment(bras)
		if Geometry3D.get_closest_point_to_segment(point,lame[0],lame[1]).distance_to(point)>.48:continue
		if c.jeu.manual.blocked(lame[0],point) or c.en_travers(c.global_position+Vector3.UP,lame[0],point):continue
		if c.en_travers(c.jeu.walker.global_position+Vector3.UP,lame[0],point):continue
		touche=true
		var pv=cible.health
		c.jeu.manual.slice_target(cible,lame[0],(point-lame[0]).normalized(),14.,"Ahsoka",-133)
		if is_instance_valid(cible) and cible.health<pv:
			impacts+=1
			choc=.23
			main_impact=bras
			if geste_appris and is_instance_valid(ecole):
				geste_appris.impacts+=1
				ecole.pending=true
			signaler(c,"frappe")
		break
