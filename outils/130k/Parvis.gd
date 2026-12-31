extends RefCounted

# Un seul calendrier par mission. Les passagers restent les acteurs du terrain.
const APPAREIL=preload("res://origine119/characters/RearGunship.gd")
const VOL=preload("res://marches126g/Vol.gd")
var temps:=0.
var vols:=0
var prochaine:=0.
var actifs:=[]
var terminee:=false

func lancer(op,sens:int):
	var jeu=op.game
	var zone:Vector3=jeu.actions.command_ai.constrain(Vector3(sens*8.,0.,66. if sens<0 else 73.))
	var groupe:=[]
	for i in 12:groupe.append("commando" if i%3==0 else "heavy" if i==1 else "soldat")
	var v=APPAREIL.new()
	v.equipe123=VOL.new()
	v.add_to_group("rear_transports")
	v.add_to_group("flank_transports")
	jeu.add_child(v)
	v.setup(jeu,zone,groupe,true,sens)
	# Le vol utilise le pont, les tirs aux portes, les cordes et les pertes du jeu.
	v.equipe123.depart=9.5
	v.equipe123.prochain=9.5
	v.elapsed=4.
	v.position=v.equipe123.origine_vol.lerp(v.equipe123.horizon,smoothstep(0.,8.5,v.elapsed))
	v.bonus=true
	op.battle.cargo+=v.passengers.size()
	for i in v.passengers.size():
		var u=v.passengers[i].unit
		u.set_meta("assaut130k",Vector3(sens*(2.+2.25*(i%4)),0.,41.+floorf(i/4.)*2.35))
	vols+=1
	op.say("Renforts par les marches • navette %d/2 • vise les tireurs"%vols)

func menace(op,u)->bool:
	return is_instance_valid(u) and not u.is_queued_for_deletion() and u.health>0. and not u.escaped and (not u.allied or u in op.rallied) and not u.get("deserting") and not u.has_meta("fuite93")

func avancer(op,dt:float):
	if terminee or op.frozen or op.finished or not op.battle or op.game.enemies_static() or not op.game.actions.moving:return
	if op.get("tribune123") and op.tribune123.actif:return
	temps+=dt
	if vols==0 or (vols==1 and temps>=6.):lancer(op,-1 if vols==0 else 1)
	if temps<prochaine:return
	prochaine=temps+.3
	actualiser(op)

func actualiser(op):
	actifs.clear()
	for u in op.game.guards:
		if not menace(op,u):continue
		if u.has_meta("assaut130k") or u.get("deploying") or (u.position.z<=79.5 and not u.story_survival()):
			actifs.append(u)

func pret(op)->bool:
	if not op.battle or (op.get("tribune123") and op.tribune123.actif):return true
	if terminee:return true
	if vols<2:return false
	if op.original123i:
		var b=op.battle
		if b.flotte126h.resultat=="" or b.charge<b.flotte126h.EFFECTIF or b.flank<26:return false
	actualiser(op)
	return actifs.is_empty()

func attendre(op)->bool:
	if pret(op):
		terminee=true
		return false
	var cible:=Vector3(0,0,47)
	var proche:=INF
	for u in actifs:
		if not menace(op,u):continue
		var distance:float=u.position.distance_squared_to(op.game.walker.position)
		if distance<proche:
			proche=distance
			cible=u.position
	op.destination=cible
	op.waypoint=cible
	op.objective="Tiens le parvis • navettes %d/2 • ennemis restants %d"%[vols,actifs.size()]
	if op.original123i and op.battle.flotte126h.resultat=="":op.objective+=" • extraction de G1"
	op.marker.position=cible+Vector3.UP*2.3
	op.marker.text="RENFORTS • %d m"%ceili(cible.distance_to(op.game.walker.position))
	op.marker.show()
	return true

func retraite(op):
	# Les troupes isolées dans la vallée décrochent à la reddition du Temple.
	# Ni dégâts ni éliminations créditées. Les unités du combat restent obligatoires.
	for u in op.game.guards+op.units:
		if not is_instance_valid(u) or u.health<=0. or u.allied or u.escaped:continue
		if u.get("deserting") or u.has_meta("fuite93") or (u in op.game.guards and (u.position.z>79.5 or u.story_survival())):
			u.escaped=true
			u.hide()
			if is_instance_valid(u.get("proxy")):u.proxy.collision_layer=0
