extends "res://embarquement123i/Jet.gd"

# Les positions du trajet sont en mètres dans le monde, sauf dans la porte,
# où le déplacement est relatif au pont mobile.
class Trajet:
	var phase:=1
	var seuil:=Vector3.ZERO
	var bord:=1.
	var choc:=KinematicCollision3D.new()

var pilote:=Trajet.new()
var passagere:=Trajet.new()
var compagne:CharacterBody3D
var transport:Node3D
var retour:=Vector3.ZERO
var epaule_initiale:Node3D

func libre():
	super.libre()
	if is_instance_valid(epaule_initiale) and epaule_initiale.is_inside_tree() and not epaule_initiale.externe and epaule_initiale.game.camera.current:
		epaule_initiale.basculer(false)
	epaule_initiale=null

func disponible(n,g)->bool:
	if not is_instance_valid(n) or not n.is_inside_tree() or not n.is_visible_in_tree() or n.is_queued_for_deletion():return false
	var v=n.get_parent()
	return v.is_in_group("rear_transports") and v.get("world")==g and not v.is_queued_for_deletion() and not v.get_meta("depart123g",false)

func chercher(g):
	var w:CharacterBody3D=g.walker
	var regard:Vector3=-g.camera.global_basis.z
	var meilleur:=-INF
	for n in g.get_tree().get_nodes_in_group("renfort123"):
		if not disponible(n,g) or n.get_meta("modele123",0) not in [1,2]:continue
		if not n.has_meta("pont123i") and not n.get_parent().friendly:continue
		var distance:float=w.global_position.distance_to(n.global_position)
		var direction:Vector3=n.global_position+Vector3.UP-g.camera.global_position
		var vise:=regard.dot(direction.normalized())
		# La visée prime sur une navette plus proche qui passe sur le côté.
		if distance>85. or (vise<.72 and distance>23.):continue
		if n.global_position.z<29. or w.position.z<29.:continue
		var note:=vise*45.-distance*.24
		if vise>.96:note+=25.+(vise-.96)*500.
		if note>meilleur:
			meilleur=note
			nav=n
	if not is_instance_valid(nav):return
	# Un transport allié peut avoir la même coque sans le pont de collision.
	if not nav.has_meta("pont123i"):
		nav.scale/=PONT.FACTEUR
		PONT.monter(nav)
	dernier=w.global_position
	cote=1. if nav.to_local(dernier).x>=0. else -1.
	pilote=Trajet.new()
	pilote.bord=cote
	duree=0.
	etape=1
	g.manual.say("Jetpack • navette "+"BC"[int(nav.get_meta("modele123"))-1])

func ouvert(sens:float)->bool:
	var battant:=nav.get_node_or_null("Porte%d_1"%int(sens))
	return battant==null or battant.position.z>=.92

func trajet(g,corps:CharacterBody3D,r:Trajet,destination:Vector3,pas:float)->bool:
	nav.get_node("Pont123i").force_update_transform()
	var p:=corps.global_position
	var local:=nav.to_local(p)
	var dehors:=nav.to_global(Vector3(r.bord*2.7,.1,0.))
	var but:=dehors
	var sol:float=g.pilot.ground_at(g,p,p.y-g.player_height)
	if r.phase==1:
		# Dégager le ventre avant de monter, sans traverser le plancher.
		if local.x*r.bord<2.48:
			but=nav.to_global(Vector3(r.bord*2.7,local.y,local.z))
			but.y=maxf(p.y,sol+.16)
			if local.y< -1.7:but.y=maxf(but.y,minf(dehors.y-3.25,p.y+2.))
		else:r.phase=2
	if r.phase==2:
		if local.x*r.bord<2.25 and absf(local.z)<2. and local.y<0.:
			r.phase=1
			return true
		# Monter avant d'avancer sur l'escalier. La porte peut bouger pendant le vol.
		var hauteur:=maxf(dehors.y,sol+.14)
		if p.y<hauteur-.1:but=Vector3(p.x,hauteur,p.z)
		elif p.y>dehors.y+.1 and (p-dehors).slide(Vector3.UP).length()>3.:but.y=p.y
	if r.phase==3:
		if not ouvert(r.bord):
			r.phase=2
			return true
		# Remettre le seuil dans le repère courant de la navette avant le pas.
		p=nav.to_global(r.seuil)
		but=nav.to_global(destination+Vector3.UP*.035)
	var cible:=p.move_toward(but,pas)
	var sol_cible:float=g.pilot.ground_at(g,cible,sol)
	if r.phase<3:cible.y=maxf(cible.y,sol_cible+.03)
	var depart:=corps.global_transform
	depart.origin=p
	if corps.test_move(depart,cible-p,r.choc):
		var obstacle=r.choc.get_collider()
		if is_instance_valid(obstacle) and obstacle is Node and obstacle.get_parent()!=nav and obstacle.get_parent().is_in_group("renfort123"):
			# Une autre navette peut couper le trajet un instant.
			return true
		# Décomposer un pas en montée et translation au bord d'une marche.
		if r.phase==3:return false
		cible=Vector3(p.x,maxf(cible.y,sol_cible+.18),p.z)
		if cible.y<=p.y+.001 or corps.test_move(depart,cible-p):return false
	if r.phase==2 and cible.distance_to(dehors)<.02 and ouvert(r.bord):
		r.phase=3
	elif r.phase==3 and cible.distance_to(but)<.02:
		r.phase=4
		cible=nav.to_global(destination)
	r.seuil=nav.to_local(cible)
	corps.global_position=cible
	return true

func suivre(g):
	if is_instance_valid(nav):nav.get_node("Pont123i").force_update_transform()
	super.suivre(g)
	if dedans and is_instance_valid(nav) and transport==nav and passagere.phase==4 and active(g,compagne):
		placer(compagne,nav.to_global(passagere.seuil))

func avancer(pil,g,m:Vector2,dt:float)->bool:
	var ok:=deplacement(pil,g,m,dt)
	if etape or g.jet_on or is_instance_valid(compagne):accompagner(g,dt)
	return ok

func deplacement(pil,g,m:Vector2,dt:float)->bool:
	if not g.manual or g.pro_mode or g.manual.finished or g.pro_hp<=0. or g.manual.soutien188.pilote:
		return super.avancer(pil,g,m,dt)
	if not g.jet_on:verrou=false
	var epaule:bool=g.corps2284!=null and g.corps2284.externe and g.corps2284.vue.current
	if not g.camera.current and not epaule:return super.avancer(pil,g,m,dt)
	if not etape and g.jet_on and not verrou:
		chercher(g)
		verrou=true
	if not etape:return false
	if not disponible(nav,g) or g.walker.global_position.distance_to(dernier)>1.:
		libre()
		return false
	if epaule:
		epaule_initiale=g.corps2284
		g.corps2284.basculer(false)
	if dedans:
		suivre(g)
		return super.avancer(pil,g,m,dt)
	duree+=dt
	if not g.jet_on or duree>10.:
		libre()
		return false
	var cible:=Vector3(cote*.97,0.,0.)
	if not trajet(g,g.walker,pilote,cible,dt*19.):
		libre()
		g.manual.say("Accès obstrué • vise une porte libre")
		return false
	etape=pilote.phase
	poser(g,g.walker.global_position)
	if etape==4:
		place=cible
		dedans=true
		g.jet_on=false
		g.manual.say("À bord • marche ou décolle par la porte")
	return true

# Uniquement le déplacement du corps déjà présent. Son processus, ses ordres,
# sa perception et sa mémoire restent sous le contrôle d'Alina.
func active(g,a)->bool:
	if not is_instance_valid(a) or a.is_queued_for_deletion() or not a.is_physics_processing():return false
	if a.rendu or a.get("vie")==null or a.vie<=0. or a.suspendue or not is_instance_valid(a.alina):return false
	if not g.manual or g.manual.frozen or g.manual.finished or not g.duo or g.duo.actif:return false
	var d=g.get_node_or_null("/root/DiagnosticTemple47")
	return d!=null and d.ouvert60() and d.corps70==a

func placer(a,p:Vector3):
	a.global_position=p
	a.alina.global_position=p
	a.velocity=Vector3.ZERO
	a.dernier_sol=p.y

func accompagner(g,dt:float):
	if not g.manual or g.manual.finished or g.manual.frozen or (g.duo and g.duo.actif):return
	var a=g.get_node_or_null("CorpsChronos70")
	if a and a.suspendue:return
	if not active(g,a):
		compagne=null
		transport=null
		return
	var autorise:bool=a.autonomie in ["Suivre","Libre","Protéger"] and g.pro_hp>0. and not g.manual.soutien188.pilote and not g.pro_mode
	var vol:bool=autorise and (etape>0 or (g.jet_on and g.camera.current)) and g.walker.position.z>=29.
	if compagne!=a:
		if not vol:return
		compagne=a
		retour=a.global_position
		transport=null
	if vol and etape and not sortie:
		if transport!=nav:
			transport=nav
			passagere=Trajet.new()
			passagere.bord=1. if nav.to_local(a.global_position).x>=0. else -1.
		# Laisser l'allée centrale libre pour le joueur.
		if passagere.phase<4:
			if not trajet(g,a,passagere,Vector3(0.,0.,.54),dt*22.):return
		placer(a,nav.to_global(passagere.seuil))
		return
	var but:Vector3=g.walker.global_position
	if is_instance_valid(transport) and transport.is_inside_tree() and passagere.phase>=3:
		# Sortir par le seuil avant de redescendre.
		var seuil:=Vector3(cote*2.58,.08,0.)
		passagere.seuil=passagere.seuil.move_toward(seuil,dt*7.)
		placer(a,transport.to_global(passagere.seuil))
		if passagere.seuil!=seuil:return
	transport=null
	but+=Vector3(1.35,0.,.8).rotated(Vector3.UP,g.yaw)
	if not vol and not a.sur_carte(but):but=g.walker.global_position
	if not autorise or (not vol and not a.sur_carte(but)):but=retour
	var sol:float=a.sol(but)
	# Rester à la hauteur du joueur aussi pendant la descente du jetpack.
	var en_air:bool=autorise and (vol or g.player_height>.05) and but!=retour
	but.y=maxf(but.y,sol) if en_air else sol
	var p:Vector3=a.global_position.move_toward(but,dt*19.)
	p.y=maxf(p.y,a.sol(p))
	placer(a,p)
	if not en_air and p.distance_to(but)<.05:
		placer(a,but)
		compagne=null
