extends RefCounted

const F=preload("res://renfort123/Flotte.gd")
var coque:Node3D
var nombre:=0
var cote:=1.
var largeur:=1.52
var yaw_initial:=0.
var en_cours:=false
var au_sol:=[]
var pertes:=0
var depart:=-1.
var prochain:=0.
var attente:=-1.
var derniers:=0
var tirs:=0
var file188:=false

func preparer(v):
	coque=F.appareil(v.world,F.rotation(v.world))
	v.add_child(coque)
	en_cours=not v.friendly and not v.manifest.is_empty()
	if en_cours:
		# La liste de la mission reste la seule source d'effectif.
		nombre=mini(2,v.manifest.size()/2) if v.manifest.size()>1 else 0
		yaw_initial=v.rotation.y
		var vers:Vector3=v.world.walker.global_position-v.landing
		cote=1. if v.global_basis.x.dot(vers)>=0 else -1.
	if en_cours and v.world.manual and not v.world.has_meta("annonce123"):
		v.world.set_meta("annonce123",true)
		v.world.manual.say("123 • Équipage en approche • vise les tireurs aux portes")
	coque.position.y=-.45 if v.rappel else 2.15
	largeur=[1.49,1.66,1.55][coque.get_meta("modele123")]

func orienter(v):
	if not en_cours or v.elapsed>5.1:return
	var vers:Vector3=v.world.walker.global_position-v.landing
	if Vector2(vers.x,vers.z).length_squared()>1.:
		var but:=atan2(-vers.z*cote,vers.x*cote)
		v.rotation.y=lerp_angle(yaw_initial,but,smoothstep(2.4,5.,v.elapsed))

func embarquer(v,u,goal:Vector3):
	var garde:bool=v.deployed<nombre
	var rang:=0
	if not garde:
		var libres:=[0,1,2,3,4,5,6,7,8,9]
		for p in v.passengers:
			if p.rang>=0:libres.erase(p.rang)
		rang=libres.front() if not libres.is_empty() else (v.deployed-nombre)%10
	var bord:=cote if garde or rang%2==0 else -cote
	var z:float=([-.99,.62][v.deployed] if garde else -.22)
	var porte:=Vector3(bord*largeur,0.,z)
	var place:=porte
	place.x-=bord*.09
	if not garde:
		place.x=bord*(.35+.64*(rang%4/2))
		place.z=-.72+.79*floorf(rang/4.) if rang%4<2 else 1.26+.73*floorf(rang/4.)
	u.global_position=coque.to_global(place)
	u.rotation.y=v.rotation.y+bord*PI/2.
	u.set_meta("a_bord123",true)
	if depart<0.:depart=v.elapsed+(2.6 if file188 else 6.)
	v.passengers.append({"unit":u,"goal":goal,"rope":null,"poste":garde,"porte":porte,"rang":-1 if garde else rang,
		"sorti":false,"tir":v.elapsed+.3+v.deployed*.34,"bord":bord})
	v.next_drop=minf(v.next_drop,v.elapsed+(.19 if file188 else .23))

func autoriser(v,p)->bool:
	if not file188 or v.friendly or not v.world.manual or not v.world.manual.battle:return true
	var bataille=v.world.manual.battle
	if not admettre(v,bataille,p.goal):
		prochain=v.elapsed+.07
		return false
	p.goal=bataille.entry_point
	return true

func sortir(v,p):
	var seuil:Vector3=coque.to_global(p.porte+Vector3.RIGHT*p.bord*.29)
	p.sorti=true
	p.poste=false
	p.sortie=seuil
	if not v.rappel:return
	var haut:=seuil+Vector3.UP*2.15
	var axe:Vector3=haut-p.goal
	var ligne=v.piece(Vector3.ZERO,Vector3(.043,axe.length(),.043),Color("29282a"))
	ligne.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ligne.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,axe.normalized())),(haut+p.goal)*.5)
	p.rope=ligne

static func vivant(u)->bool:
	return is_instance_valid(u) and not u.is_queued_for_deletion() and u.health>0. and not u.escaped

static func liberer(u):
	if not is_instance_valid(u):return
	u.deploying=false
	if u.has_meta("a_bord123"):u.remove_meta("a_bord123")

func nettoyer(v):
	for i in range(v.passengers.size()-1,-1,-1):
		var p=v.passengers[i]
		if vivant(p.unit):continue
		liberer(p.unit)
		if is_instance_valid(p.rope):p.rope.queue_free()
		v.passengers.remove_at(i)
		if v.bonus:v.world.manual.battle.lost+=1

func suivre_pertes():
	for i in range(au_sol.size()-1,-1,-1):
		if not vivant(au_sol[i]):
			pertes+=1
			au_sol.remove_at(i)

func etape(v,dt:float):
	if not en_cours:return
	nettoyer(v)
	suivre_pertes()
	var ordinaire:=false
	for p in v.passengers:
		if not p.poste:ordinaire=true
	# Une perte accélère la relève. Même sans perte les deux derniers rejoignent le sol.
	if not ordinaire and (v.manifest.is_empty() or v.elapsed-v.last_drop>10.):
		if attente<0.:attente=v.elapsed+5.
	else:attente=-1.
	for p in v.passengers:
		var u=p.unit
		if p.poste:
			if v.elapsed>=prochain and (v.friendly or pertes>derniers or (attente>=0. and v.elapsed>=attente)):
				if not autoriser(v,p):continue
				derniers+=1
				sortir(v,p)
				prochain=v.elapsed+.74
			elif v.elapsed>=p.tir:
				p.tir=v.elapsed+1.48
				tirer(v,u)
		elif not p.sorti and v.elapsed>=prochain and (v.manifest.is_empty() or v.elapsed>=depart):
			if not autoriser(v,p):continue
			sortir(v,p)
			prochain=v.elapsed+.38
		if p.has("sortie"):
			u.global_position=u.global_position.move_toward(p.sortie,dt*4.)
			if u.global_position.distance_squared_to(p.sortie)<.0001:p.erase("sortie")

func tirer(v,u):
	var jeu=v.world
	if v.friendly or v.captured or v.is_queued_for_deletion() or jeu.enemies_static():return
	if not jeu.actions.moving or jeu.actions.spectator or (jeu.manual and (jeu.manual.finished or jeu.manual.frozen)):return
	if not u.deploying or u.allied or u.ragdoll or u.suspended or u.held_until>jeu.actions.age:return
	var cible:Vector3=jeu.camera.global_position-Vector3.UP*.38
	var origine:Vector3=u.centre()+Vector3.UP*.38
	var direction:=cible-origine
	if direction.length_squared()>55.*55. or direction.normalized().dot(v.global_basis.x*cote)<.18:return
	if jeu.get_node("Projection").blocked(origine,cible):return
	var n:int=jeu.actions.shots.size()
	jeu.actions.fire_training(u,cible,true)
	if jeu.actions.shots.size()>n:tirs+=1

func admettre(v,b,goal:Vector3)->bool:
	if b.admit("navette",goal):return true
	if not en_cours or v.world.actions.age<b.next_entry or v.elapsed-maxf(5.,v.last_drop)<1.2:return false
	for i in 8:
		var azimut:float=(i+v.deployed)*PI*.25
		var rayon:=4.4 if v.elapsed-v.last_drop<3. else 8.6
		if b.admit("navette",v.landing+Vector3(cos(azimut),0,sin(azimut))*rayon):return true
	return false

# Le tir sur un corps visible passe avant la sélection large de la coque.
static func viser(op,origine:Vector3,rayon:Vector3):
	var cible=null
	var distance:=80.
	for u in op.game.guards+op.units:
		if not is_instance_valid(u) or not u.has_meta("a_bord123") or not vivant(u) or u.allied:continue
		var point:Vector3=u.centre()
		var direction:=point-origine
		var d:=direction.dot(rayon)
		if d<=0. or d>=distance:continue
		var ecart:=direction-rayon*d
		var marge:=.42+(minf(.45,d*.013) if op.assist else 0.)
		if Vector2(ecart.x,ecart.z).length()>marge or absf(ecart.y)>.86 or op.blocked(origine,point):continue
		cible=u
		distance=d
	return cible
