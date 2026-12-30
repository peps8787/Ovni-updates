extends "res://renfort123/Equipage.gd"
const PONT=preload("res://embarquement123i/Pont.gd")
const APPROCHE:=8.5
const ATTENTE:=10.
var origine_vol:Vector3
var horizon:Vector3
var cap:=0.

func preparer(v):
	super.preparer(v)
	PONT.monter(coque)
	if v.rappel and not v.world.battle_deployed and v.flank_side!=0:
		v.position=v.landing+Vector3(v.flank_side*10.,13.,-9.)
	origine_vol=v.position
	horizon=v.landing+Vector3.UP*(6.5 if v.rappel else .55)
	var vers:Vector3=v.world.walker.global_position-v.landing
	cap=atan2(-vers.z*cote,vers.x*cote)
	v.rotation.y=cap
	# Le manifeste est consommé une seule fois. Un passager est le véritable acteur du jeu.
	var effectif:int=v.manifest.size()
	for i in effectif:
		var ordre:String=v.manifest.pop_front()
		var tenue:String=["212","501","Blanc","Blanc","212","501","Blanc","501"][i%8]
		var role:=ordre.get_slice("@",0)
		if ordre.contains("@") and ordre.get_slice("@",1) not in ["Blanc","212","501"]:tenue=ordre.get_slice("@",1)
		var ecart:=Vector3((i%4-1.5)*2.12,0.,(floorf(i/4.)-1.5)*2.1)
		var but:Vector3=v.world.actions.command_ai.constrain(v.landing+ecart)
		var u=v.world.spawn_unit(false,role+"@"+tenue,but)
		u.deploying=true
		embarquer(v,u,but)
		var p:Dictionary=v.passengers.back()
		# Deux allées libres, l'une entre les deux portes, l'autre dans l'axe du vaisseau.
		var ligne:=i%4
		var colonne:=floori(i/4.)
		var x:float=[1.43,.68,-.68,-1.43][colonne%4]
		var z:float=[-.54,.54,-1.095,1.095][ligne]
		if coque.get_meta("modele123")==2 and z>0.:
			if z>.95:x*=.77
			z-=.045
		p.place123i=Vector3(x*cote,0.,z)
		p.bord=signf(x)*cote
		p.porte=Vector3(p.bord*PONT.BORD,0.,-.35 if i%2==0 else .35)
		u.set_meta("cabine123i",true)
		u.set_meta("uniforme123i",tenue)
		u.global_position=coque.to_global(p.place123i)
		u.rotation.y=cap+p.bord*PI*.5
		p.tir=APPROCHE+.4+i*.44
		v.deployed+=1
	depart=APPROCHE+ATTENTE
	prochain=depart
	v.last_drop=APPROCHE

func vol(v,dt:float):
	if v.world.manual and (v.world.manual.finished or v.world.manual.frozen):return
	v.elapsed+=dt
	if v.elapsed<=APPROCHE or v.elapsed-dt<=APPROCHE:
		var k:=smoothstep(0.,APPROCHE,v.elapsed)
		v.position=origine_vol.lerp(horizon,k)
	var jet=v.world.pilot.cabine123e
	if jet.nav==coque and jet.dedans:jet.suivre(v.world)
	v.continue_deployment(dt)

func nettoyer(v):
	for p in v.passengers:
		var u=p.unit
		if is_instance_valid(u) and not vivant(u) and u.has_meta("cabine123i"):u.remove_meta("cabine123i")
	super.nettoyer(v)

func etape(v,dt:float):
	nettoyer(v)
	for p in v.passengers.duplicate():
		var u=p.unit
		if u.ragdoll or u.suspended or u.allied and not v.friendly:
			# Un soldat saisi, converti ou projeté appartient désormais au combat normal.
			if is_instance_valid(p.rope):p.rope.queue_free()
			liberer(u)
			if u.has_meta("cabine123i"):u.remove_meta("cabine123i")
			v.passengers.erase(p)
			if v.bonus:v.world.manual.battle.landed+=1
			continue
		if not p.sorti:
			u.global_position=coque.to_global(p.place123i)
	if v.elapsed<APPROCHE:return
	super.etape(v,dt)
	for p in v.passengers:
		if p.sorti and p.unit.has_meta("cabine123i"):p.unit.remove_meta("cabine123i")
