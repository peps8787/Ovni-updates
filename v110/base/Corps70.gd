extends CharacterBody3D
# Sonde de déplacement de Chronos. Un seul rendu, celui déjà chargé par DeuxMains.
var jeu
var alina
var autonomie := "Libre"
var intention := "Observer"
var yeux := false
var distance := INF
var decision := 0.
var pause := 0.
var allure := 0.
var phase := 0.
var direction := Vector3.ZERO
var objectif := Vector3.ZERO
var derniere := Vector3.ZERO
var memoire := 0.
var cap := 0.
var cote := 1.
var blocage := 0.
var intention_fin := 0.
var geste := 0.
var suspendue := false
var dernier_sol := 0.
var deplacement := 0.
var choix := 0
var libre := RandomNumberGenerator.new()
var origine:Transform3D
var ancien_process:bool
var rendu := false

func lier(g,p):
	jeu=g
	alina=p
	origine=p.global_transform
	ancien_process=p.is_processing()
	name="CorpsChronos70"
	collision_layer=0
	collision_mask=6
	motion_mode=MOTION_MODE_FLOATING
	process_mode=Node.PROCESS_MODE_PAUSABLE
	var forme:=CapsuleShape3D.new()
	forme.height=1.65
	forme.radius=.31
	var volume:=CollisionShape3D.new()
	volume.position.y=.92
	volume.shape=forme
	add_child(volume)
	g.add_child(self)
	libre.randomize()
	global_position=p.global_position
	dernier_sol=global_position.y
	objectif=global_position
	cap=p.rotation.y
	p.set_process(false)
	p.restaurer()

func quitter():
	if rendu:return
	rendu=true
	set_physics_process(false)
	if is_instance_valid(alina):
		if not (is_instance_valid(jeu) and is_instance_valid(jeu.duo) and jeu.duo.actif):
			alina.restaurer()
			alina.global_transform=origine
		alina.set_process(ancien_process)
	queue_free()

func demander(mode:String,temporaire:=false):
	if mode not in ["Libre","Suivre","Attendre","Observer","Saluer"]:return
	if mode=="Saluer":
		geste=4.8
	else:
		autonomie=mode
		geste=0.
		direction=Vector3.ZERO
		velocity=Vector3.ZERO
		pause=0.
		objectif=global_position
		intention_fin=9. if temporaire else 0.
	decision=0.

func regard():
	var source:=global_position+Vector3.UP*1.45
	var point:Vector3=jeu.walker.global_position+Vector3.UP*1.42
	var ecart:=point-source
	distance=ecart.length()
	yeux=false
	if distance>36. or distance<.01:return
	if distance>2. and Vector3(sin(cap),0,cos(cap)).dot(ecart.normalized())<.12:return
	var ray:=PhysicsRayQueryParameters3D.create(source,point,4)
	yeux=get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	if yeux:
		derniere=jeu.walker.global_position
		memoire=5.0

func observation()->String:
	if suspendue:return "Deux mains utilise mon corps. Je reprendrai à la sortie."
	var lieu:="sur le parvis" if position.z>79. else "sur les marches" if position.z>49. else "au seuil du Temple" if position.z>24. else "dans le Temple"
	var vue:="Je te vois à %.1f m."%distance if yeux else "Je ne t’ai pas en vue."
	return "Je suis "+lieu+". "+vue+" Action • "+intention+"."

func sol(p:Vector3)->float:
	return jeu.pilot.ground_at(jeu,p,dernier_sol)

func sur_carte(p:Vector3)->bool:
	if p.z>117.5 or p.z< -54.:return false
	if p.z>79.:return absf(p.x)<39.
	if p.z>49.:return absf(p.x)<12.+.15*(p.z-49.)
	if p.z>38.:return absf(p.x)<23.
	if p.z>28.:return absf(p.x)<4.4
	return absf(p.x)<42.

func voie(v:Vector3)->Vector3:
	if v.length_squared()<.01:return Vector3.ZERO
	var t:=global_transform
	for angle in [0.,.52,-.52,1.04,-1.04,1.55,-1.55]:
		var d:=v.normalized().rotated(Vector3.UP,float(angle)*cote)
		var dest:=global_position+d*1.12
		if not sur_carte(dest):continue
		if dest.z<39. and jeu.manual.flux and not jeu.manual.flux.ia_active and position.z>=39.:continue
		var marche:=sol(dest)-dernier_sol
		if not is_finite(marche) or absf(marche)>.76:continue
		if not test_move(t,d*1.12+Vector3.UP*marche):return d
	return Vector3.ZERO

func choisir():
	choix+=1
	regard()
	var p:=global_position
	var d:=Vector3.ZERO
	intention="Observer"
	if geste>0.:
		intention="Saluer"
	elif autonomie=="Attendre":
		intention="Rester ici"
	elif autonomie=="Observer":
		pass
	elif autonomie=="Suivre":
		if yeux and distance>2.25:
			d=derniere-p
			intention="Te suivre"
		elif not yeux:intention="Te chercher du regard"
	elif pause<=0.:
		# La décision continue même en l’absence de modèle de langage.
		if memoire>0. and p.distance_to(derniere)>7. and derniere.z<p.z-3.:
			objectif=derniere
			intention="Te rejoindre"
		elif Vector2(p.x-objectif.x,p.z-objectif.z).length()<1.45 or blocage>.8 or (memoire>0. and objectif.distance_to(derniere)<.3 and p.distance_to(derniere)<6.):
			if blocage>.8:
				cote=-cote
				blocage=0.
			if choix>1 and libre.randf()<.2:
				pause=libre.randf_range(.8,2.1)
			var largeur:=3. if p.z<53. and p.z>23. else 8.
			var z:=p.z-libre.randf_range(5.,11.)
			if p.z<24.:z=clampf(p.z+libre.randf_range(-10.,10.),-44.,22.)
			if jeu.manual.flux and not jeu.manual.flux.ia_active and p.z>=39.:z=maxf(40.,z)
			objectif=Vector3(libre.randf_range(-largeur,largeur),p.y,z)
		if pause<=0.:
			d=objectif-p
			if intention=="Observer":intention="Explorer"
			if yeux and distance<1.85:
				objectif=p+Vector3(cote*3.,0.,-5.)
				d=objectif-p
				intention="Te laisser passer"
	d.y=0.
	direction=voie(d)
	if direction.is_zero_approx() and not d.is_zero_approx():
		intention="Chercher un passage"
		blocage+=.21

func _physics_process(dt:float):
	if rendu:return
	if not is_instance_valid(jeu) or not is_instance_valid(alina) or not is_instance_valid(jeu.manual) or jeu.manual.finished:
		quitter()
		return
	if jeu.duo.actif or jeu.manual.frozen:
		suspendue=true
		velocity=Vector3.ZERO
		return
	if suspendue:
		suspendue=false
		decision=0.
		alina.restaurer()
	memoire=maxf(0.,memoire-dt)
	pause=maxf(0.,pause-dt)
	if intention_fin>0.:
		intention_fin-=dt
		if intention_fin<=0.:demander("Libre")
	decision-=dt
	if decision<=0.:
		decision=.2
		choisir()
	var vitesse:=4.1 if intention in ["Te rejoindre","Te suivre"] else 2.45
	velocity=velocity.move_toward(direction*vitesse,dt*11.)
	if direction==Vector3.ZERO:velocity=Vector3.ZERO
	var avant:=global_position
	if velocity.length_squared()>.001:
		var pas:=velocity*dt
		var y:=sol(avant+pas)
		if is_finite(y) and absf(y-dernier_sol)<.32 and sur_carte(avant+pas):
			velocity.y=(y-avant.y)/dt
			move_and_slide()
			velocity.y=0.
			var hauteur:=sol(global_position)
			if not is_finite(hauteur) or absf(hauteur-dernier_sol)>.32:global_position=avant
			else:
				dernier_sol=hauteur
				global_position.y=hauteur
		var trajet:=global_position.distance_to(avant)
		deplacement+=trajet
		if trajet<dt*.18:blocage+=dt
		else:blocage=0.
		if blocage>.48:decision=0.
	var axe:=global_position-avant
	if axe.length_squared()>.000001:cap=lerp_angle(cap,atan2(axe.x,axe.z),minf(1.,dt*8.))
	elif yeux and autonomie!="Attendre":
		axe=derniere-global_position
		cap=lerp_angle(cap,atan2(axe.x,axe.z),minf(1.,dt*5.))
	elif autonomie in ["Observer","Suivre"]:cap+=dt*.84
	avancer_pose(dt,global_position.distance_to(avant))

func avancer_pose(dt:float,longueur:float):
	allure=move_toward(allure,clampf(longueur/maxf(dt,.001)/1.9,0.,1.),dt*6.)
	phase=fmod(phase+longueur*3.92,TAU)
	alina.global_position=global_position+Vector3.UP*(.012-.016*cos(phase*2.))*allure
	alina.rotation.y=cap
	if geste>0.:
		geste=maxf(0.,geste-dt)
		alina.interpreter(dt,1,4.8-geste,1.)
		return
	alina.restaurer()
	alina.anim.advance(dt)
	if allure<.015:return
	var sk:Skeleton3D=alina.sk
	var inv:Basis=sk.global_basis.inverse()*alina.global_basis
	for i in alina.jambes.size():
		var chaine=alina.jambes[i]
		var signe:float=1.-i*2.
		var pli:=.14+.39*maxf(0.,cos(phase)*signe)
		var angle:float=.34*sin(phase)*signe+.08
		var bras=alina.bras[i]
		var pied:=sk.get_bone_global_pose(chaine[2])
		var directions:=[Vector3(.04*signe,-cos(angle),sin(angle)),Vector3(.012*signe,-cos(angle-pli),sin(angle-pli)),Vector3(-signe*.2,-1.,.24*signe*sin(phase)-.13),Vector3(signe*.09,-1.,.3*signe*sin(phase)+.29)]
		for j in 4:
			var segment=chaine if j<2 else bras
			var os:int=segment[j%2]
			var enfant:int=segment[1+j%2]
			var v:=sk.get_bone_global_pose(enfant).origin-sk.get_bone_global_pose(os).origin
			alina.orienter(os,enfant,v.normalized().lerp((inv*directions[j]).normalized(),allure))
		pied.origin=sk.get_bone_global_pose(chaine[2]).origin
		sk.set_bone_global_pose(chaine[2],pied)
