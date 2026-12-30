extends RefCounted
# Combats embarqués des cartes qui gèrent leurs propres soldats via Operation.units.
const E=preload("res://renfort123/Equipage.gd")
const F=preload("res://renfort123/Flotte.gd")
var coque:Node3D
var places:=[]
var sol:=[]
var attente:=0.
var releves:=0
var tirs:=0
var horloge:=0.
var suivant:=0.

func creer(carte,position:Vector3,angle:float):
	coque=F.appareil(carte.game,1)
	carte.add_child(coque)
	coque.position=position
	coque.rotation.y=angle
	return coque

func ajouter(u):
	var libres:=[0,1,2,3,4,5,6,7,8,9,10,11]
	for p in places:libres.erase(p.numero)
	if libres.is_empty():return
	var n:int=libres.front()
	var pos:=Vector3(1.58,0,-1. if n==0 else .7)
	if n>=2:pos=Vector3(.92-.7*((n-2)%4),0,-.6+.95*floorf((n-2)/4.))
	places.append({"unit":u,"numero":n,"poste":n<2,"goal":u.global_position,
		"sorti":false,"tir":horloge+.46+n*.33,"sortie":coque.to_global(Vector3(2.,0,-.19))})
	u.deploying=true
	u.set_meta("a_bord123",true)
	u.global_position=coque.to_global(pos)
	u.rotation.y=coque.rotation.y+PI/2.
	attente=horloge+6.5

func feu(op,p):
	var u=p.unit
	if u.allied or u.suspended or ("ragdoll" in u and u.ragdoll):return
	var a:Vector3=u.centre()+Vector3.UP*.28
	var but:Vector3=op.game.camera.global_position-Vector3.UP*.38
	var dir:=but-a
	if dir.length_squared()>55.*55. or dir.normalized().dot(coque.global_basis.x.normalized())<.12 or op.blocked(a,but):return
	u.rotation.y=atan2(dir.x,dir.z)
	if u.has_method("aim_at"):
		u.aim_at(but)
		u.recoil=1.
	tirs+=1
	var touche:=randf()<.4
	op.game.actions.fired_count+=1
	op.game.actions.fx.play_fx("salve",-21.,115)
	op.trace(a,but if touche else but+Vector3.RIGHT*1.55,Color("ff5322"))
	if touche:op.incoming(u)

func avancer(op,dt:float):
	if op.finished or op.frozen or op.game.enemies_static() or not op.game.actions.moving:return
	horloge+=dt
	for i in range(sol.size()-1,-1,-1):
		if not E.vivant(sol[i]):
			sol.remove_at(i)
			releves=mini(2,releves+1)
	for p in places.duplicate():
		var u=p.unit
		if not E.vivant(u):
			E.liberer(u)
			places.erase(p)
			continue
		if not p.sorti:
			if p.poste and horloge>=p.tir:
				p.tir=horloge+1.6
				feu(op,p)
			if horloge<suivant or (p.poste and releves==0 and horloge<attente):continue
			if p.poste:releves=maxi(0,releves-1)
			p.sorti=true
			suivant=horloge+.39
		var but:Vector3=p.get("sortie",p.goal)
		u.global_position=u.global_position.move_toward(but,dt*5.2)
		if u.global_position.distance_squared_to(but)>.001:continue
		if p.has("sortie"):
			p.erase("sortie")
			continue
		E.liberer(u)
		sol.append(u)
		places.erase(p)
