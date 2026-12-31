extends "res://marches126g/Marches.gd"

var temps:=0.
var patrouilleurs:=[]
var flancs:=[]
var rappel:=false
var cap_orbite:=0.
var ordre:=0.
var commande:=false
var attente_duel:=0.

static func travers(v):
	v.set_meta("travers126h",true)
	v.rotation.y=-PI*.5*v.equipe123.cote
	for p in v.passengers:
		p.unit.position=v.equipe123.coque.to_global(p.place123i)
		p.unit.rotation.y=v.rotation.y+p.bord*PI*.5

static func face_depart(terrain):
	var v=terrain.actions.command_ai.launch_transport(Vector3(0,-10.8,81.),["heavy","soldat","commando","soldat","soldat","shield"],true)
	v.position=v.equipe123.horizon
	v.elapsed=8.6
	travers(v)

func avant(operation,dt:float):
	op=operation
	jeu=op.game
	if op.finished or op.frozen or not jeu.actions.moving:return
	temps+=dt
	var g2=jeu.get_general(2)
	commande=valide(g2) and not g2.allied and not g2.suspended and not g2.ragdoll and g2.held_until<=jeu.actions.age
	var cible:Vector3=jeu.walker.position
	var cmd=jeu.actions.command_ai
	if commande and temps>=ordre:
		ordre=temps+1.5
		g2.set_meta("arrogant126h",true)
		g2.set_meta("poste126",cmd.constrain(Vector3(clampf(cible.x,-7.,7.),0.,clampf(cible.z-11.,48.,76.))))
	elif not commande and is_instance_valid(g2) and g2.has_meta("arrogant126h"):
		g2.remove_meta("arrogant126h")
		g2.remove_meta("poste126")
	var percee:bool=cible.z<=80.
	if patrouilleurs.is_empty() and (percee or temps>=(3. if commande else 7.)):
		for s in [-1,1]:
			var v=cmd.launch_transport(Vector3(s*14.,-10.8,104.),["heavy","commando","soldat","soldat"],true,s)
			v.elapsed=9.
			v.equipe123.prochain=INF
			patrouilleurs.append(v)
		if commande:op.say("G2 • Patrouille, couvrez le parvis !")
	if flancs.is_empty() and (percee or temps>=(14. if commande else 21.)):
		var z:=clampf(cible.z-7.,89.,99.) if commande else 96.
		for s in [-1,1]:
			var zone:=Vector3(s*31.,SOL.height_at(z),z)
			var liste:=[]
			for i in 12:liste.append("commando" if i%3==0 else "soldat")
			var troupes=jeu.renforts_temple(liste)
			var v=cmd.launch_transport(zone,troupes,false,s)
			var e=v.equipe123
			e.coque.position=Vector3.ZERO
			e.horizon=zone+Vector3.UP*.72
			# Approche en translation depuis l'extérieur, roulis et tangage nuls.
			e.origine_vol=e.horizon+Vector3(s*26.,9.,0.)
			v.position=e.origine_vol
			e.prochain=9.
			e.depart=9.
			v.bonus=true
			v.set_meta("vague121k",7+flancs.size())
			op.battle.cargo+=troupes.size()
			travers(v)
			for i in v.passengers.size():
				var p=v.passengers[i]
				p.goal=cmd.constrain(zone+Vector3((i%4-1.5)*1.6,0.,p.bord*e.cote*(3.+floorf(i/4.)*1.6)))
			flancs.append(v)
		if commande:op.say("G2 • Posez-vous sur les deux flancs !")
	if rappel:return
	cap_orbite+=dt*(.24 if commande else .16)
	var retour:bool=(monte and t>=5.) or temps>=44.
	for v in patrouilleurs:
		if not is_instance_valid(v) or v.is_queued_for_deletion() or v.has_meta("depart123g"):continue
		var e=v.equipe123
		if retour or v.friendly:
			if e.prochain==INF:
				e.origine_vol=v.position
				v.elapsed=0.
				e.prochain=9.
				e.depart=9.
				for p in v.passengers:p.tir=8.6
			continue
		if not v.is_physics_processing():continue
		var a:=cap_orbite
		var s:float=v.flank_side
		v.position=Vector3(23.*cos(a)*s,11.+2.*s,92.+16.*sin(a)*s)
		v.rotation.y=atan2(16.*sin(a)*s*e.cote,-23.*cos(a)*s*e.cote)
		for p in v.passengers:
			if valide(p.unit):p.unit.rotation.y=v.rotation.y+e.cote*PI*.5
	rappel=retour

func installer(operation):
	super.installer(operation)
	# Conserver la protection de retraite de G1 contre les tirs ordinaires.
	# La capture et la destruction de sa navette restent possibles.
	if valide(chef) and chef.has_meta("extraction126"):chef.remove_meta("extraction126")
	lancer()

func lancer():
	super.lancer()
	en_descente=true
	for v in [appui,sortie]:
		var zone:=POSE
		if v==appui:
			var z:=clampf(jeu.walker.position.z-15.,58.,66.) if commande else 63.
			zone=Vector3(0.,SOL.height_at(z),z)
		v.landing=zone
		var but:=zone+Vector3.UP*(7. if v==appui else .72)
		v.position=but+Vector3(17. if v==appui else -17.,11.,0.)
		vol[v]=[v.position,but,t,4. if v==appui else 6.]
		travers(v)

func pret()->bool:
	if resultat=="" or op.battle.charge<EFFECTIF or op.battle.flank<26:return false
	# Ne pas bloquer la campagne sur une unité coincée loin derrière les marches.
	for u in jeu.guards:
		if not valide(u) or u.allied or u.has_meta("garrison188") or u.deserting:continue
		if u.position.z<37. or u.position.z>116.:continue
		if u.deploying:return false
		if temps-attente_duel<35. or u.position.distance_to(jeu.walker.position)<25.:return false
	return true

func fin(gagne:bool,texte:String):
	super.fin(gagne,texte)
	attente_duel=temps

static func viser(actions,g,ancien):
	var cible=ancien
	var valeur:=INF
	for u in actions.game.guards:
		if not actions.command_ai.active(u) or not u.allied or u.ragdoll or u.is_general:continue
		var d:float=g.centre().distance_to(u.centre())
		var score:float=u.health+d*.15
		if d>55. or score>=valeur or actions.game.get_node("Projection").blocked(g.centre(),u.centre()):continue
		valeur=score
		cible=u
	return cible
