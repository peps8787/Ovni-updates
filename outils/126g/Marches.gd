extends "res://percee126e/Percee.gd"
const VOL=preload("res://marches126g/Vol.gd")
var au_seuil:=false

func bord(v)->float:
	return -1. if v==appui else 1.

func renfort():
	# TEST 188 déclenche la vague au franchissement, avec les deux transports.
	# La mission indépendante conserve son remplissage avant extraction.
	super.renfort()
	if not autonome and not monte and resultat=="" and valide(chef) and not chef.allied:
		lancer()

func lancer():
	super.lancer()
	for v in [appui,sortie]:
		var s:=bord(v)
		v.equipe123.cote=s
		VOL.face(v,s,2.)
		for p in v.passengers:
			# Les deux gardes de l'appui restent en hauteur. À l'extraction
			# les deux derniers couvrent les dix autres avant de les rejoindre.
			p.poste=p.ordre<2 if v==appui else p.ordre>=10
			if p.poste:
				VOL.placer(p,s,p.ordre)
				p.tir=t+2.6+(p.ordre%2)*.72+(.34 if v==sortie else 0.)
			else:
				var x:=1.05-.50*floorf(p.ordre/2.)
				p.place123i=Vector3(x*s,0.,-.55 if p.ordre%2==0 else .55)
				p.bord=s
				p.porte=Vector3(s*PONT.BORD,0.,-.15 if p.ordre%2==0 else .15)
			p.unit.position=v.equipe123.coque.to_global(p.place123i)

func ouvrir(k:float):
	# Les portes se ferment uniquement au départ du général.
	super.ouvrir(1. if phase<3 else k)

func tirer(u):
	if jeu.actions.spectator or not valide(u) or u.ragdoll or u.suspended or u.held_until>jeu.actions.age:return
	super.tirer(u)

func couvrir(p):
	if p.poste and not p.sorti and t>=p.tir:
		p.tir=t+1.85
		tirer(p.unit)

func orbite(v,dt:float):
	if not disponible(v) or not v.is_physics_processing():return
	# Trajectoire de la 126e, visée sur la position réelle du joueur.
	var angle:=TAU*clampf((t-patrouille-APPROCHE)/TOUR,0.,1.)
	var p:=centre-Vector3(20.*cos(angle),0.,16.*sin(angle))*bord(v)
	p.y=maxf(SOL.height_at(p.z)+11.,6.)+(3. if v==appui else 0.)
	v.position=vol[v][0].lerp(p,smoothstep(0.,APPROCHE,t-patrouille))
	v.elapsed=t-patrouille
	if jeu.pilot.cabine123e.nav==v.equipe123.coque and jeu.pilot.cabine123e.dedans:
		# Une fois à bord, garder la rotation naturelle autour du parvis.
		v.rotation.y=rotate_toward(v.rotation.y,-atan2(16.*sin(angle),20.*cos(angle)),dt*1.9)
	else:VOL.face(v,bord(v),dt)
	var n=v.equipe123.coque
	var jet=jeu.pilot.cabine123e
	if jet.nav==n and jet.dedans:jet.suivre(jeu)
	for passager in v.passengers.duplicate():
		var u=passager.unit
		if not valide(u) or u.ragdoll or u.suspended:
			enlever(v,passager)
			continue
		u.position=n.to_global(passager.place123i)
		var d:Vector3=jeu.walker.position-u.position
		u.rotation.y=atan2(d.x,d.z)
		couvrir(passager)

func descendre():
	var caps:={}
	for v in [appui,sortie]:
		if disponible(v):caps[v]=v.rotation.y
	super.descendre()
	for v in caps:v.rotation.y=caps[v]

func equipage(v,dt:float):
	if not is_instance_valid(v) or v.is_queued_for_deletion() or not v.is_physics_processing():return
	var plan:Array=vol[v]
	if t-plan[2]<=plan[3]+.8:
		# Fixer le cap avant les sorties. Le point de rappel est la projection
		# verticale de la porte tournée, pas celle de la coque sans rotation.
		VOL.face(v,bord(v),dt)
		for p in v.passengers:
			var local:Vector3=p.porte+Vector3.RIGHT*p.bord*.29
			if v==sortie:
				local.x+=p.bord*(.45+.28*floorf(p.ordre/4.))
				local.z+=((p.ordre%4)-1.5)*.49
			var point:Vector3=plan[1]+v.equipe123.coque.global_basis*local
			p.goal=Vector3(point.x,SOL.height_at(point.z),point.z)
	super.equipage(v,dt)
	# Le contrôleur d'origine traite déjà les tireurs du rappel.
	if v==sortie:
		for p in v.passengers:couvrir(p)

func courir(but:Vector3,dt:float,vitesse:float)->bool:
	if phase!=2:return super.courir(but,dt,vitesse)
	# Passer par l'ouverture orientée avant de rejoindre la place à bord.
	var n=sortie.equipe123.coque
	var cible:=but
	if not au_seuil:
		var sens:=1. if n.to_local(chef.position).x>=0. else -1.
		cible=n.to_global(Vector3(sens*2.2,0.,0.))
		cible.y=SOL.height_at(cible.z)+.012
	var d:Vector3=cible-chef.position
	chef.walking=true
	chef.running=true
	chef.rotation.y=atan2(d.x,d.z)
	chef.position=chef.position.move_toward(cible,dt*vitesse)
	if not au_seuil:
		au_seuil=chef.position.distance_to(cible)<.16
		return false
	return chef.position.distance_to(but)<.16
