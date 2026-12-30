extends Node3D
const Corps=preload("res://play/Corps121L.gd")
const SOL:=5.75
const ENTREE:=5.
var op
var jeu
var boss
var modele=Corps.new()
var son:=AudioStreamPlayer.new()
var podium:=Node3D.new()
var cercle:=MeshInstance3D.new()
var t:=0.
var temps:=0.
var repos:=.28
var preparation:=0.
var suite:=0.
var force:=true
var dernier_geste_force:=false
var axe:=Vector3.BACK
var fini:=false
var pilote
var observateur
var temoins:Array
var ecoute:=0.
var ancien_pv:=0.
var min_pv:=0.
var actif:=false

func alina():
	var c=jeu.get_node_or_null("CorpsChronos70")
	if not is_instance_valid(c) or not c.has_method("intercepter107") or c.rendu or c.suspendue:return null
	return c

func ouvrir(operation,adversaire,dt:float):
	op=operation
	jeu=op.game
	boss=adversaire
	boss.name="Anakin"
	jeu.add_child(boss)
	boss.setup_hall(op,Vector3(30,SOL,-42.6),false)
	op.units.append(boss)
	boss.max_health=650.
	boss.health=boss.max_health
	add_child(modele)
	if modele.anakin():
		for v in boss.find_children("*","VisualInstance3D",true,false):v.layers=0
	else:
		push_warning("121L • modèle indisponible, cible physique conservée")
	escorte()
	decors()
	add_child(son)
	var musique:=AudioStreamWAV.new()
	musique.format=AudioStreamWAV.FORMAT_16_BITS
	musique.mix_rate=24000
	musique.data=FileAccess.get_file_as_bytes("res://play/Echo121L.dat")
	son.stream=musique
	son.volume_db=-3.
	position=boss.position
	modele.animer(0.,0.,0.,0.,0.,0.)
	op.objective="Temple • Anakin"
	avancer(dt)

func escorte():
	# Même passage que le joueur. Pas de nouvelle recrue, ni de résurrection.
	var c=alina()
	if c and c.vie>0. and not op.zone121k(c.global_position):
		c.global_position=Vector3(28,SOL,-24)
		c.dernier_sol=SOL
		c.velocity=Vector3.ZERO
	# Sur certaines entrées rapides la relève de Rex est encore sur le parvis.
	var presents:=false
	for u in op.units:
		if is_instance_valid(u) and u.get("is_rex")==true:presents=true
	if not presents:
		for precedent in jeu.guards:
			if not op.available(precedent) or not precedent.is_rex:continue
			var chef=op.spawn(Vector3(32,SOL,-24),true)
			chef.is_rex=true
			chef.health=precedent.health
			chef.max_health=precedent.max_health
			chef.role=precedent.role
			chef.set_allied(true)
			if precedent in op.followers:op.followers[op.followers.find(precedent)]=chef
			precedent.escaped=true
			precedent.hide()
			if is_instance_valid(precedent.proxy):precedent.proxy.collision_layer=0
			break
	var i:=0
	var liste:Array=op.units.duplicate()
	liste.sort_custom(func(a,b):return is_instance_valid(a) and a.get("is_rex")==true and is_instance_valid(b) and b.get("is_rex")!=true)
	for u in liste:
		if not is_instance_valid(u) or not u.allied or u.health<=0. or u.escaped or u.get("ragdoll") or u.get("suspended"):continue
		if op.zone121k(u.position) or not u.has_method("setup_hall"):continue
		u.position=Vector3(25.+2.*float(i%6),SOL,-25.5-1.6*floori(i/6.))
		i+=1
		if i>=12:break
	op.refresh_squad()

func decors():
	add_child(podium)
	podium.top_level=true
	podium.position=Vector3(30,SOL,-42.6)
	var dalle:=StandardMaterial3D.new()
	dalle.albedo_color=Color("213042")
	dalle.metallic=.6
	var ormat:=StandardMaterial3D.new()
	ormat.albedo_color=Color("e1ac68")
	ormat.emission_enabled=true
	ormat.emission=Color("a86820")
	for i in 12:
		var h:=.145*mini(i+1,12-i)
		for j in 2:
			var m:=MeshInstance3D.new()
			var boite:=BoxMesh.new()
			boite.size=Vector3(4.2,h,.61) if j==0 else Vector3(4.23,.025,.038)
			m.mesh=boite
			m.material_override=dalle if j==0 else ormat
			podium.add_child(m)
			m.position=Vector3(0,h*.5 if j==0 else h,.6*i+(.3 if j else 0.))
	for k in [-1,1]:
		var colonne=Corps.neon(podium,.045,3.8,Color("79dcff"),1.9)
		colonne.position.x=2.24*k
		colonne.position.z=3.
	var anneau:=TorusMesh.new()
	anneau.inner_radius=.98
	anneau.outer_radius=1.
	cercle.mesh=anneau
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("73daff")
	cercle.material_override=mat
	add_child(cercle)
	cercle.position.y=.045
	cercle.hide()

func cibles()->Array:
	var liste:=[]
	if jeu.pro_hp>0. and op.zone121k(jeu.walker.position):liste.append(jeu.walker)
	var c=alina()
	if c and c.vie>0. and op.zone121k(c.global_position):liste.append(c)
	for u in op.units+jeu.guards:
		if not is_instance_valid(u) or not u.allied or u.health<=0. or u.escaped or u.get("ragdoll") or u.get("suspended"):continue
		if op.zone121k(u.global_position):liste.append(u)
	return liste

func ecouter():
	var c=alina()
	if not c or c.vie<=0. or not c.neurones120 or c.neurones120.lecture_seule:return
	if not son.playing or AudioServer.is_bus_mute(0) or AudioServer.get_bus_volume_db(0)<=-70.:return
	observateur=c
	pilote=c.neurones120.pilote
	pilote.entendre121l(son.stream)
	ancien_pv=jeu.pro_hp
	min_pv=ancien_pv
	for u in cibles():
		if u==jeu.walker or u.global_position.distance_to(c.global_position)>22.:continue
		var pv:float=u.vie if u==c else u.health
		temoins.append([weakref(u),pv,pv,false])
	actif=true

func observer(dt:float,clore:=false):
	if not actif:return
	if not is_instance_valid(observateur) or observateur!=alina() or not observateur.neurones120 or observateur.neurones120.pilote!=pilote:
		pilote.oublier_signal121l()
		actif=false
		return
	ecoute+=dt
	min_pv=minf(min_pv,jeu.pro_hp)
	var pertes:=maxf(0.,ancien_pv-min_pv)/100.
	var morts:=int(min_pv<=0.)
	var projections:=0
	for a in temoins:
		var u=a[0].get_ref()
		if is_instance_valid(u):
			if u==observateur:a[2]=minf(a[2],u.vie)
			elif u.global_position.distance_to(observateur.global_position)<22.:
				a[2]=minf(a[2],u.health)
				if u.get("ragdoll") and u.health>0.:a[3]=true
		pertes+=maxf(0.,a[1]-a[2])/maxf(1.,a[1])
		if a[2]<=0.:morts+=1
		if a[3]:projections+=1
	if ecoute>=20. or observateur.vie<=0. or clore:
		pilote.associer121l(pertes,projections,morts,ecoute)
		actif=false

func vaincu()->bool:
	return is_instance_valid(boss) and boss.impact121l and boss.health<=0.

func finir(succes:bool):
	if fini:return
	fini=true
	observer(0.,true)
	son.stop()
	cercle.hide()
	if succes:
		modele.hide()
		boss.hide()
		if is_instance_valid(boss.proxy):boss.proxy.collision_layer=0

func _exit_tree():
	if actif and pilote:pilote.oublier_signal121l()

func _process(_dt):
	# Le jeu ne rappelle pas toujours mission_step pendant la pause manuelle.
	if not fini and is_instance_valid(op) and is_instance_valid(jeu):
		son.stream_paused=op.frozen or not jeu.actions.moving or jeu.enemies_static()

func avancer(dt:float):
	if fini or not is_instance_valid(boss):return
	var pause:bool=op.frozen or not jeu.actions.moving or jeu.enemies_static()
	son.stream_paused=pause
	if pause:
		if jeu.enemies_static():op.objective="Duel • désactive Statique"
		return
	if vaincu():return
	if t==0. and dt>0.:
		son.play()
		ecouter()
	var depart:Vector3=boss.position
	t+=dt
	if t<ENTREE:
		var d:=clampf((t-.3)/4.7,0.,1.)*7.2
		boss.position=Vector3(30,SOL+.145*clampf(minf(d/.6+.5,11.5-d/.6),0.,6.),-42.6+d)
		podium.position.y=SOL-smoothstep(4.7,5.,t)
		op.objective="Anakin • entrée dans le Temple"
	else:
		if boss.entree121l:
			boss.entree121l=false
			podium.hide()
			boss.position.y=SOL
		combattre(dt)
	position=boss.position
	rotation.y=atan2(axe.x,axe.z)
	boss.rotation.y=rotation.y
	var ds:=depart.distance_to(position)
	var geste:=sin(PI*suite/.42) if suite>0. else 0.
	var coupe:float= -sin(PI*.5*(1.-preparation/.52)) if preparation>0. else 1.15*geste
	var leve:bool=dernier_geste_force if suite>0. else force
	modele.animer(t,ds,clampf(ds/maxf(.001,dt*2.),0.,1.),0. if leve else coupe,geste if leve else 0.,float(boss.parade121l))
	op.marker.position=boss.position+Vector3.UP*2.52
	op.marker.text="ANAKIN  •  %d PV"%ceili(boss.health)
	observer(dt)

func combattre(dt:float):
	temps+=dt
	suite=maxf(0.,suite-dt)
	repos=maxf(0.,repos-dt)
	var liste:=cibles()
	var cible
	var distance:=INF
	for u in liste:
		var d:float=boss.position.distance_to(u.global_position)
		if d<distance and not op.blocked(boss.centre(),u.global_position+Vector3.UP*1.1):
			cible=u
			distance=d
	if preparation>0.:
		preparation=maxf(0.,preparation-dt)
		if force:cercle.scale=Vector3.ONE*maxf(.1,7.*(1.-preparation/.94))
		if preparation<=0.:
			dernier_geste_force=force
			frapper(liste)
			cercle.hide()
			suite=.42
			repos=1.35 if force else .95
			force=not force
	elif cible and suite<=0.:
		var dir:Vector3=(cible.global_position-boss.position).slide(Vector3.UP)
		if dir.length()>.02:axe=dir.normalized()
		if repos<=0. and distance<=(6.6 if force else 2.45):
			preparation=.94 if force else .52
			cercle.visible=force
		elif distance>1.5 and dir.length()>1.28:
			boss.position+=axe*minf(dir.length()-1.28,dt*(5.6 if boss.health<260. else 4.))
	boss.position+=boss.repousse121l*dt
	boss.repousse121l=boss.repousse121l.move_toward(Vector3.ZERO,dt*10.)
	boss.position=boss.position.clamp(Vector3(16.6,SOL,-43.4),Vector3(43.4,SOL,-21.6))
	boss.parade121l=preparation<=0. and suite<=0. and fmod(temps,3.1)<1.32
	var etat:="Projection !" if force else "Frappe !"
	if preparation<=0.:etat="Parade" if boss.parade121l else "En garde"
	if not op.zone121k(jeu.walker.position):etat="Rejoins le hangar"
	op.objective="Anakin • %d PV • %s"%[ceili(boss.health),etat]

func frapper(liste:Array):
	for u in liste:
		var v:Vector3=u.global_position-boss.position
		if v.length()>(7. if force else 2.85):continue
		if not force and axe.dot(v.normalized())<.2:continue
		if op.blocked(boss.centre(),u.global_position+Vector3.UP*1.05):continue
		if u==jeu.walker:
			var garde:bool=op.defending and not op.gun
			jeu.pro_damage((15. if force else 34.)*(.25 if garde else 1.))
		elif u==alina():
			u.intercepter107(boss,boss.centre(),u.global_position+Vector3.UP*1.05,4. if force else 7.,true)
		else:
			u.take_damage(10. if force else 38.,boss.index,"Projection" if force else "Sabre")
			if force and u.health>0. and u.has_method("launch"):
				u.launch(v.normalized()*5.+Vector3.UP*3.4,Vector3(2.,1.,.4),boss.index,"Projection")
