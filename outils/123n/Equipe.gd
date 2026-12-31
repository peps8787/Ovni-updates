extends RefCounted
# Commandement transitoire, limité à la rencontre. Aucun remplacement des morts.
const MARQUE := &"equipe123n"
var postes := {}
var temps := 0.
var rappel := 0.
var cadence := 0.
var corps
var depart := false

func actif(u)->bool:
	return is_instance_valid(u) and u.is_inside_tree() and u.health>0. and not u.escaped and not u.get("deploying") and not u.get("deserting") and not u.get("suspended") and not u.get("ragdoll") and not u.get("corpse") and not u.has_meta("fuite93")

func place(d,i:int)->Vector3:
	# Deux couloirs de tir autour du joueur. Conserver un axe de passage.
	var signe:float=1. if i%2 else -1.
	var rang:=floori(i/14.)
	var aile:=1.7+float(floori(i/2.)%7)*1.45
	if d.decalage!=Vector3.ZERO:
		return Vector3(signe*aile,0.,39.2+fmod(rang*1.35,8.5))
	return Vector3(30.+signe*aile,5.75,-23.-fmod(rang*1.45,16.))

func rassembler(d):
	var groupe:Array=d.op.units+d.jeu.guards
	for u in groupe:
		if not is_instance_valid(u) or u==d.boss or postes.has(u) or u in d.op.rallied:continue
		if not u.has_method("story_survival") or not actif(u):continue
		if not u.allied:continue
		if u.get("title")=="IO" or not u.has_method("aim_at"):continue
		if u.story_survival() or u.rising>0. or u.has_meta("cabine123i"):continue
		if not u.is_visible_in_tree():continue
		var i:=postes.size()
		var rex:bool=u.get("is_rex")==true
		var poste:=place(d,i)
		postes[u]={"place":poste,"tir":temps+(.3 if rex else .55+float(i%15)*.096),"rang":i}
		u.set_meta(MARQUE,true)
		if not d.op.zone121k(u.position) and u.allied:
			u.position=poste
			u.walking=false

func viser(d,u,cible)->bool:
	return is_instance_valid(cible) and cible.health>0. and not cible.allied and not cible.escaped and not cible.get("suspended") and not cible.get("ragdoll") and not d.op.blocked(u.centre(),cible.centre())

func soldat(d,u,p:Dictionary,dt:float,ennemis:Array):
	if not actif(u) or u.rising>0. or u.story_survival():return
	if u.get("stagger")!=null and u.stagger>0.:
		u.stagger=maxf(0.,u.stagger-dt)
		return
	if u.held_until>d.jeu.actions.age:return
	var rex:bool=u.is_rex
	var cible=null
	var premier:int=0 if rex or p.rang%3==0 else posmod(int(p.rang),ennemis.size())
	var tire:bool=temps>=p.tir
	if tire:
		p.tir=temps+.26
		for i in ennemis.size():
			var autre=ennemis[(premier+i)%ennemis.size()]
			if viser(d,u,autre):
				cible=autre
				break
	var objectif=ennemis[premier] if not cible else cible
	var axe:Vector3=(objectif.position-u.position).slide(Vector3.UP)
	var but:Vector3=p.place
	if axe.length()>16. or (tire and not cible):
		but=objectif.position+(p.place-objectif.position).limit_length(6.)
	var pas:Vector3=(but-u.position).slide(Vector3.UP).limit_length(dt*(5.8 if rex else 4.))
	u.walking=false
	if pas.length_squared()>.0001 and d.op.zone121k(u.position+pas) and not d.op.blocked(u.centre(),u.centre()+pas):
		u.position+=pas
		u.walking=true
	u.rotation.y=atan2(axe.x,axe.z)
	if not cible or (cible==d.boss and d.boss.entree121l):return
	var origine:Vector3=u.centre()
	var point:Vector3=cible.centre()
	u.aim_at(point)
	if rex and u.has_method("pistolets121r"):
		origine=u.pistolets121r().tirer(point)
		if d.op.blocked(u.centre(),origine) or d.op.blocked(origine,point):return
	p.tir=temps+(.78 if rex else 1.65+float(int(p.rang)%7)*.105)
	u.recoil=1.
	d.jeu.actions.fired_count+=1
	var touche:=randf() < (.84 if rex else .50)
	d.op.trace(origine,point if touche else point+Vector3.RIGHT*1.45,Color("53dfff"))
	if touche:cible.take_damage(7. if rex else 5.,u.index,"Tir")

func soutenir(d,ennemis:Array):
	var c=d.alina()
	if not c or not c.permis() or d.jeu.duo.actif or not c.is_physics_processing() or d.boss.entree121l:return
	var cible=null
	for u in ennemis:
		if c.hostile(u):
			cible=u
			break
	if not cible:return
	if not depart or corps!=c or not d.op.zone121k(c.global_position):
		corps=c
		depart=true
		if not d.op.zone121k(c.global_position):
			c.global_position=Vector3(-1.,0.,40.) if d.decalage!=Vector3.ZERO else Vector3(29.,5.75,-25.)
			c.dernier_sol=c.global_position.y
			c.velocity=Vector3.ZERO
	var v:Vector3=(cible.global_position-c.global_position).slide(Vector3.UP)
	c.menace=cible
	c.action="assaut"
	c.intention="Couvrir le groupe"
	c.objectif=cible.global_position
	c.yeux=false
	c.cap=atan2(v.x,v.z)
	c.offensive121=true
	c.zone_tir=v.length()>2. or c.preference=="Pistolet"
	# Son moteur conserve son énergie, sa cadence et les vérifications de tir.
	var avancer:bool=v.length()>8. or not c.degage(cible) or (not c.zone_tir and v.length()>1.5)
	c.direction=v.normalized() if avancer else Vector3.ZERO
	if not avancer:c.velocity=Vector3.ZERO

func avancer(d,dt:float):
	if d.op.get("tribune123") and d.op.tribune123.actif:return
	temps+=dt
	if temps>=rappel:
		rappel=temps+.45
		rassembler(d)
	var ennemis:Array=[]
	if d.boss.health>0.:ennemis.append(d.boss)
	for u in d.hostiles121s():
		if u.allied:continue
		# Une projection peut envoyer une escorte hors du terrain du duel.
		if actif(u) and u.rising<=0. and not d.op.zone121k(u.position):
			var numero:int=d.garde121s.find(u)
			u.position=Vector3(-6.+4.*numero,0.,44.) if d.decalage!=Vector3.ZERO else Vector3(24.+4.*numero,5.75,-36.)
		ennemis.append(u)
	if ennemis.is_empty():return
	soutenir(d,ennemis)
	cadence+=dt
	if cadence<.08:return
	var pas:=minf(cadence,.2)
	cadence=0.
	for u in postes:
		if is_instance_valid(u) and u.allied:soldat(d,u,postes[u],pas,ennemis)
	# Le jeu ne fait normalement réfléchir les gardes du hall qu'après la porte.
	if d.op.get("parvis123g")==d and not d.op.entered and d.jeu.walker.position.z>=33.:
		for u in d.hostiles121s():
			if actif(u) and not u.allied:u.tick(pas)

func finir():
	for u in postes:
		if is_instance_valid(u) and u.has_meta(MARQUE):u.remove_meta(MARQUE)
	postes.clear()
	if is_instance_valid(corps) and not corps.rendu and corps.vie>0. and corps.intention=="Couvrir le groupe":
		corps.decision=0.
		corps.direction=Vector3.ZERO
		corps.menace=null
		corps.action="halte"
	corps=null
