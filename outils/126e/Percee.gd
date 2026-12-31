extends "res://fuite126/Course.gd"

# Une seule horloge de combat pour les deux parcours. Le duel et le hangar
# continuent à appartenir à l'opération principale.
const EFFECTIF:=45
const TOUR:=15.
const APPROCHE:=3.
const DEPART:=2.8
var autonome:=false
var manifeste:=[]
var prochain:=0.
var front:=0.
const COLONNES:=[0.,-3.,3.,-6.,6.,-9.,9.,-12.,12.]
var remplissage:=-1.
var centre:=Vector3.ZERO
var patrouille:=-1.
var en_descente:=false
var escorte:=[]
var ordre_repli:=-1.
var message:=""
var repere:Label3D

func installer(operation):
	autonome=operation.fuite126==self
	op=operation
	jeu=op.game
	chef=jeu.get_general(1)
	front=clampf(jeu.walker.position.z-9.,51.,72.)
	manifeste=jeu.actions.command_ai.temple_manifest188()
	manifeste.append_array(["commando","shield","heavy","soldat","assault"])
	op.battle.charge_clock=0.
	if autonome:
		super.installer(operation)
	elif valide(chef) and not chef.allied:
		chef.set_meta("fuite93",true)
		chef.set_meta("extraction126",true)
		repere=Label3D.new()
		repere.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		repere.modulate=Color("ffcc75")
		repere.font_size=40
		repere.pixel_size=.012
		repere.position.y=2.65
		chef.add_child(repere)
	op.say("Percée ! 45 soldats du Temple • intercepte G1")

func valide(u)->bool:
	return is_instance_valid(u) and not u.is_queued_for_deletion() and u.health>0. and not u.escaped

func objectif(texte:String):
	message=texte
	if autonome:super.objectif(texte)
	elif is_instance_valid(repere):repere.text="G1 • %d PV"%ceili(chef.health)

# Ne pas attendre la file des transports, qui interdit les entrées à moins
# de huit mètres. Les emplacements occupés ou masqués sont réessayés.
func renfort():
	var i:int=op.battle.charge
	if i>=EFFECTIF or t<prochain:return
	var cmd=jeu.actions.command_ai
	# Les marches offrent une seconde sortie si le haut du parvis est encombré.
	for essai in 90:
		var case_sol:=(i+essai)%45
		var x:float=COLONNES[case_sol%9]
		var z:=47.-floorf(case_sol/9.)*1.9 if essai<45 else 49.5+floorf(case_sol/9.)*1.9
		var point:Vector3=cmd.constrain(Vector3(x,0.,z))
		if point.distance_squared_to(jeu.walker.position)<25.:continue
		if op.blocked(point+Vector3.UP*2.,point+Vector3.UP*.15):continue
		var occupe:=false
		for u in jeu.guards:
			if valide(u) and u.position.distance_squared_to(point)<1.55:
				occupe=true
				break
		if occupe:continue
		var tenue:String=["212","Blanc","501"][i%3]
		var soldat=jeu.spawn_unit(false,manifeste[i]+"@"+tenue,point)
		var rang:=floori(i/9.)
		var poste:Vector3=cmd.constrain(Vector3(COLONNES[i%9]*.78+(.65 if rang%2 else 0.),0.,front-rang*2.35))
		soldat.set_meta("vague121k",1)
		soldat.set_meta("poste126",poste)
		soldat.set_meta("rush53",jeu.actions.age+8.)
		soldat.set_meta("barrage126e",true)
		op.battle.charge+=1
		prochain=t+.095
		if op.battle.charge==EFFECTIF:remplissage=t
		return
	prochain=t+.15

func objectif_vol()->Vector3:
	var p:Vector3=jeu.walker.position
	return Vector3(clampf(p.x,-7.,7.),0.,clampf(p.z,64.,91.))

func lancer():
	centre=objectif_vol()
	patrouille=t
	appui=appeler(true)
	sortie=appeler(false)
	ouvrir(1.)
	monte=true
	embarque=true
	for v in [appui,sortie]:
		var cote:=1. if v==appui else -1.
		v.position=centre+Vector3(cote*33.,16.,-21.)
		vol[v][0]=v.position
		# La porte intérieure reste dégagée pour la couverture pendant le tour.
		for p in v.passengers:p.tir=t+2.6+p.ordre*.34
	op.say("Deux canonnières couvrent le repli de G1")

func disponible(v)->bool:
	return is_instance_valid(v) and not v.is_queued_for_deletion() and not v.friendly

func orbite(v,dt:float):
	if not disponible(v) or not v.is_physics_processing():return
	var cote:=1. if v==appui else -1.
	var angle:=TAU*clampf((t-patrouille-APPROCHE)/TOUR,0.,1.)
	var p:=centre+Vector3(cote*20.*cos(angle),0.,cote*16.*sin(angle))
	p.y=maxf(SOL.height_at(p.z)+11.,6.)+(3. if v==appui else 0.)
	v.position=vol[v][0].lerp(p,smoothstep(0.,APPROCHE,t-patrouille))
	v.elapsed=t-patrouille
	v.rotation.y=-atan2(sin(angle)*16.,cos(angle)*20.)
	var n=v.equipe123.coque
	var jet=jeu.pilot.cabine123e
	if jet.nav==n and jet.dedans:jet.suivre(jeu)
	for psg in v.passengers.duplicate():
		var u=psg.unit
		if not valide(u) or u.ragdoll or u.suspended:
			enlever(v,psg)
			continue
		u.position=n.to_global(psg.place123i)
		var delta:Vector3=jeu.walker.position-u.position
		u.rotation.y=atan2(delta.x,delta.z)
		if psg.ordre<4 and psg.bord*cote<0. and t>=psg.tir and not jeu.actions.spectator and u.held_until<=jeu.actions.age:
			psg.tir=t+1.85
			tirer(u)

func descendre():
	en_descente=true
	for v in [appui,sortie]:
		if not disponible(v):continue
		v.rotation.y=0.
		var zone:=POSE
		if v==appui:
			zone=Vector3(12.,0.,clampf(jeu.walker.position.z-13.,48.,72.))
			zone.y=SOL.height_at(zone.z)
		v.landing=zone
		var but:=zone+Vector3.UP*(7. if v==appui else .72)
		vol[v]=[v.position,but,t,3.8 if v==appui else 5.2]
		for p in v.passengers:
			var seuil:Vector3=but+v.equipe123.coque.basis*(p.porte+Vector3.RIGHT*p.bord*.29)
			p.goal=Vector3(seuil.x,SOL.height_at(seuil.z),seuil.z)
	op.say("Les navettes descendent devant le Temple • bloque G1")

func preparer_escorte():
	ordre_repli=t
	var candidats:=renforts.filter(func(u):return apte(u))
	candidats.sort_custom(func(a,b):return a.position.distance_squared_to(POSE)<b.position.distance_squared_to(POSE))
	for i in mini(3,candidats.size()):
		var u=candidats[i]
		u.set_meta("fuite93",true)
		escorte.append({"unit":u,"rang":i,"etape":0,"place":Vector3(-.8 if i<2 else .8,0.,-.56 if i%2 else .56)})

func apte(u)->bool:
	return valide(u) and not u.allied and not u.ragdoll and not u.suspended and u.held_until<=jeu.actions.age and u not in op.grip

func detacher(u):
	if not is_instance_valid(u):return
	for cle in ["fuite93","cabine123i","a_bord123"]:
		if u.has_meta(cle):u.remove_meta(cle)
	u.deploying=false

func embarquer_escorte(dt:float):
	var n=sortie.equipe123.coque
	for passager in escorte.duplicate():
		var u=passager.unit
		if not apte(u):
			detacher(u)
			escorte.erase(passager)
			continue
		if passager.etape==2:
			u.position=n.to_global(passager.place)
			continue
		if t-ordre_repli<passager.rang*.45:continue
		var bord:=1. if u.position.x>=POSE.x else -1.
		var but:Vector3=n.to_global(Vector3(bord*2.18,0.,0.)) if passager.etape==0 else n.to_global(passager.place)
		if passager.etape==0:but.y=SOL.height_at(but.z)+.012
		var vers:Vector3=but-u.position
		u.rotation.y=atan2(vers.x,vers.z)
		u.walking=true
		u.running=true
		u.position=u.position.move_toward(but,dt*4.8)
		if u.position.distance_to(but)<.05:
			passager.etape+=1
			if passager.etape==2:
				u.walking=false
				u.running=false
				u.deploying=true
				u.set_meta("cabine123i",true)
				u.set_meta("a_bord123",true)

func evacuer(u):
	if not valide(u):return
	u.escaped=true
	u.hide()
	if is_instance_valid(u.proxy):u.proxy.collision_layer=0

func fin(gagne:bool,texte:String):
	if resultat!="":return
	if is_instance_valid(repere):repere.queue_free()
	for passager in escorte:
		if not gagne and passager.etape==2:evacuer(passager.unit)
		detacher(passager.unit)
	if is_instance_valid(chef):
		if chef.has_meta("fuite93"):chef.remove_meta("fuite93")
		if gagne and valide(chef) and not chef.allied:
			if texte=="Extraction empêchée":
				chef.position=jeu.actions.command_ai.constrain(chef.position)
			else:evacuer(chef)
	if autonome:
		super.fin(gagne,texte)
		return
	# Dans TEST 188, rendre les vols encore actifs à leur pilote ordinaire.
	# La poursuite est secondaire, elle ne valide jamais le hangar.
	ouvrir(1.)
	for v in [appui,sortie]:
		if not is_instance_valid(v) or v.is_queued_for_deletion():continue
		v.remove_meta("vol126")
		v.elapsed=19.
		v.last_drop=19.
		v.landing=jeu.actions.command_ai.constrain(v.position)
		for p in v.passengers:
			if not p.sorti:p.goal=jeu.actions.command_ai.constrain(v.landing+Vector3(p.ordre%4-1.5,0.,floorf(p.ordre/4.))*2.)
	resultat=texte
	op.say(texte+" • poursuis l’assaut du Temple")

func avancer(dt:float):
	if op.finished or op.frozen or jeu.enemies_static() or not jeu.actions.moving:return
	if resultat!="" and op.battle.charge==EFFECTIF:return
	t+=dt
	op.battle.charge_clock=t
	renfort()
	if resultat!="":return
	if not valide(chef) or chef.allied:
		fin(true,"G1 intercepté")
		return
	if not monte and remplissage>=0. and t-remplissage>=.65:lancer()
	if embarque:
		if not disponible(sortie):
			fin(true,"Extraction empêchée")
			return
		if not en_descente:
			# Quand le joueur embarque, ne jamais faire suivre la navette par elle-même.
			if not jeu.pilot.cabine123e.dedans:centre=centre.move_toward(objectif_vol(),dt*4.)
			orbite(appui,dt)
			orbite(sortie,dt)
			if t-patrouille>=APPROCHE+TOUR:descendre()
		if en_descente:
			equipage(appui,dt)
			equipage(sortie,dt)
			if ordre_repli>=0.:embarquer_escorte(dt)
	if chef.suspended or chef in op.grip or chef.ragdoll or chef.held_until>jeu.actions.age:
		capture+=dt
		objectif("Maintiens la prise sur G1")
		if capture>=1. or chef.position.distance_to(jeu.walker.position)<2.2:fin(true,"G1 capturé")
		return
	capture=0.
	if embarque and not sortie.is_physics_processing():
		objectif("Navette saisie • vise le sol")
		return
	match phase:
		0:
			objectif("Percée • %d/45 • poursuis G1"%op.battle.charge)
			if courir(Vector3(2.,.012,46.),dt,3.3):
				phase=1
				if autonome:op.stage=1
		1:
			chef.running=false
			chef.walking=false
			objectif("Coupe la retraite • %d/12 débarqués"%poses if en_descente else "Le Temple couvre G1 • %d/45"%op.battle.charge)
			if en_descente and sortie.elapsed>6.1 and sortie.passengers.is_empty():
				preparer_escorte()
				phase=2
				if autonome:op.stage=2
		2:
			objectif("G1 embarque avec son escorte !")
			var cible:Vector3=sortie.equipe123.coque.to_global(Vector3(.5,0,0))
			if courir(cible,dt,3.35):
				phase=3
				depuis=t
				chef.running=false
				chef.walking=false
		3:
			var jet=jeu.pilot.cabine123e
			if jet.nav==sortie.equipe123.coque and jet.dedans:
				fin(true,"Interception à bord")
				return
			objectif("Décollage dans %.1f s"%maxf(0.,DEPART-(t-depuis)))
			ouvrir(1.-smoothstep(1.7,DEPART,t-depuis))
			if t-depuis>=DEPART:
				for passager in escorte.duplicate():
					if passager.etape!=2:
						detacher(passager.unit)
						escorte.erase(passager)
				sortie.set_meta("depart123g",true)
				phase=4
				depuis=t
		4:
			objectif("G1 décolle")
			sortie.position=POSE+Vector3.UP*.72+Vector3(-9.,18.,4.)*smoothstep(0.,3.2,t-depuis)
			chef.position=sortie.equipe123.coque.to_global(Vector3(.5,0,0))
			embarquer_escorte(0.)
			if t-depuis>=3.2:
				evacuer(chef)
				sortie.queue_free()
				fin(false,"G1 s’est échappé")
