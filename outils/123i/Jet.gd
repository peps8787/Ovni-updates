extends "res://renfort123/Jet123e.gd"
const PONT=preload("res://embarquement123i/Pont.gd")
const PORTEE:=36.
var sortie:=false

func libre():
	super.libre()
	sortie=false

func demander():
	verrou=false

func chercher(g):
	var w:CharacterBody3D=g.walker
	var regard:Vector3=-g.camera.global_basis.z
	var meilleur:=-INF
	for n in g.get_tree().get_nodes_in_group("renfort123"):
		if not n.has_meta("pont123i") or not n.is_visible_in_tree():continue
		var v=n.get_parent()
		if not ("world" in v and "landing" in v and "passengers" in v) or v.world!=g:continue
		if v.is_queued_for_deletion() or v.get_meta("depart123g",false):continue
		var pos:Vector3=n.to_local(w.global_position)
		var s:=1. if pos.x>=0. else -1.
		var porte:Vector3=n.to_global(Vector3(s*PONT.BORD,.72,0))
		var direction:Vector3=porte-g.camera.global_position
		var distance:=direction.length()
		var futur:Vector3=v.landing+n.global_basis*Vector3(s*PONT.BORD,0.,0.)
		var proche:=minf(distance,futur.distance_to(w.global_position))
		if proche>PORTEE or distance>62. or pos.y>2.3:continue
		var note:=regard.dot(direction.normalized())*8.-proche-distance*.32
		if note>meilleur:
			meilleur=note
			nav=n
			cote=s
	if not is_instance_valid(nav):return
	dernier=w.global_position
	duree=0.
	etape=1
	g.manual.say("Jetpack • ouverture "+"BC"[int(nav.get_meta("modele123"))-1])

func poser(g,p:Vector3):
	var w:CharacterBody3D=g.walker
	w.global_position=p
	w.velocity=Vector3.ZERO
	dernier=p
	var sol:float=g.pilot.ground_at(g,w.position,w.position.y-g.player_height)
	g.player_height=maxf(0.,w.position.y-sol)
	g.pilot.lift=0.

func suivre(g):
	if is_instance_valid(nav) and dedans and dernier.distance_squared_to(g.walker.global_position)<1.:
		poser(g,nav.to_global(place))

func deplacer(g,cible:Vector3)->bool:
	var w:CharacterBody3D=g.walker
	var delta:=cible-w.global_position
	if delta.length_squared()<.000001:return true
	if w.test_move(w.global_transform,delta):return false
	poser(g,cible)
	return true

func monter(g,cible:Vector3)->bool:
	if deplacer(g,cible):return true
	# Ne jamais forcer le passage à travers un obstacle.
	libre()
	g.manual.say("Passage bloqué • décale-toi et relance le jetpack")
	return false

func avancer(pil,g,m:Vector2,dt:float)->bool:
	var w:CharacterBody3D=g.walker
	if not g.jet_on:verrou=false
	if not g.manual or g.pro_mode or g.manual.finished or g.pro_hp<=0. or not g.camera.current or g.manual.soutien188.pilote:
		if etape:libre()
		return false
	if not etape and g.jet_on and not verrou:
		chercher(g)
		verrou=true
	if not etape:return false
	if not is_instance_valid(nav) or not nav.is_inside_tree() or not nav.is_visible_in_tree() or nav.get_parent().is_queued_for_deletion() or w.global_position.distance_to(dernier)>1.:
		libre()
		return false
	if not dedans:
		duree+=dt
		if not g.jet_on or duree>8.:
			libre()
			return false
		# Contourner le ventre avant de monter, puis traverser à hauteur du seuil.
		var local:Vector3=nav.to_local(w.global_position)
		var but:=Vector3(cote*2.52,.11,0.)
		# Monter au-dessus des bordures du parvis, en laissant la place de la capsule sous le ventre.
		if etape==1 and local.y< -1.65:
			var palier:=Vector3(local.x,-1.62,local.z)
			return monter(g,w.global_position.move_toward(nav.to_global(palier),dt*16.))
		if etape==1 and local.x*cote<2.31:
			if absf(local.z)>1.65:but.z=local.z
			but.y=local.y
		elif etape==1:etape=2
		if etape==3:but=Vector3(cote*.97,.025,0.)
		var objectif:Vector3=nav.to_global(but)
		var cible:=w.global_position.move_toward(objectif,dt*16.)
		if not monter(g,cible):return false
		if cible.is_equal_approx(objectif):
			if etape<3:etape+=1
			else:
				place=Vector3(.97*cote,0.,0.)
				dedans=true
				etape=4
				g.jet_on=false
				poser(g,nav.to_global(place))
				g.manual.say("À bord • marche vers une porte ou relance le jetpack")
		return true
	if g.jet_on and not sortie:
		cote=1. if place.x>=0. else -1.
		sortie=true
	if sortie:
		var cible:=Vector3(place.x,0.,0.) if absf(place.z)>.01 else Vector3(cote*2.48,.06,0.)
		var pas:=place.move_toward(cible,dt*6.2)
		if not deplacer(g,nav.to_global(pas)):
			sortie=false
			g.jet_on=false
			g.manual.say("Sortie encombrée • rejoins l’allée centrale")
			return true
		place=pas
	else:
		var pas:=Vector3(m.x,0.,m.y).limit_length().rotated(Vector3.UP,g.yaw)*dt*4.65
		var local:Vector3=nav.global_basis.inverse()*pas
		for axe in [Vector3.RIGHT,Vector3.BACK]:
			var prochain:=PONT.limiter(place+axe*local.dot(axe))
			if deplacer(g,nav.to_global(prochain)):place=prochain
	if absf(place.x)>(2.35 if sortie else PONT.BORD+.03):
		libre()
		g.manual.say("Sortie • vol libre" if g.jet_on else "Sortie de la navette")
	return true
