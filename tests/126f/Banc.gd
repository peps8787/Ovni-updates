extends SceneTree
const SOL=preload("res://physics/Relief.gd")
const FUITE=preload("res://percee126e/Percee.gd")
const BATAILLE=preload("res://origine119/ztt/Battle53.gd")
var game
var started:=0.
var age:=0.
var moving:=true
var spectator:=false
var command_ai=self
var tirs:=0
var shots=[]
func register_flank(_u,_p):pass
func spawn_bolt(_u,_p,_c,_a,_b,_d,_e,_f,_g):pass
func fire_training(_unit,_point,_bord):tirs+=1
func constrain(p:Vector3)->Vector3:
	p.y=SOL.height_at(p.z)+.012
	return p
func active(u):return u.health>0. and not u.deploying and not u.escaped

class Soldat extends Node3D:
	var index:int
	var rank=1
	var rising=0.
	var is_general=false
	var deserting=false
	var salvo=0
	var health=12.
	var allied=false
	var deploying=false
	var escaped=false
	var ragdoll=false
	var suspended=false
	var held_until=0.
	var walking=false
	var running=false
	var fire_at=0.
	var recoil=0.
	var proxy
	var home
	var is_rex=false
	var royal_guard=false
	func set_allied(b):allied=b
	var role
	func centre():return position+Vector3.UP

class ProjectionTest extends Node:
	func blocked(a,b):return get_parent().blocked(a,b)

class Terrain extends Node3D:
	var demo=true
	var challenge=true
	var mission=self
	var side=-1
	var idle=14.
	var io=self
	var obstrue=false
	var mur=false
	func alive():return false
	func announce(_msg):pass
	var walker=CharacterBody3D.new()
	var camera=Camera3D.new()
	var guards=[]
	var actions
	var pilot=preload("res://origine119/engine/PlayerV2.gd").new()
	var deck
	var beach=false
	var bis=false
	var rooms={"inside":false}
	var sprinting=false
	var flux
	var observer_altitude=3.
	const OBSERVER_MAX_ALTITUDE=16.
	var duo={"actif":false}
	var premiere123i=false
	var cabine123e=preload("res://jet126f/Jet.gd").new()
	var jet_on=false
	var player_height=0.

	var corps2284
	var pro_hp=100.
	var yaw=0.
	var soutien188={"pilote":false}
	var temple_v9=true
	var sorties=0
	var g2
	var g3
	func renforts_temple(x):return x
	func _enter_tree():
		child_entered_tree.connect(func(n):
			if n.is_in_group("rear_transports"):sorties+=1)
	var manual=self
	var game=self
	var pro_mode=false
	var battle_deployed=true
	var frozen=false
	var finished=false
	var won=false
	var fuite126
	var battle
	var original123i=true
	var chef
	var grip=[]
	var stage=7
	var objective=""
	var marker=Label3D.new()
	var waypoint
	var destination
	var gelee=false
	func _ready():
		pilot.cabine123e=cabine123e
		var projection=ProjectionTest.new()
		projection.name="Projection"
		add_child(projection)
		add_child(walker)
		add_child(camera)
		add_child(marker)
		walker.position=Vector3(0,-6,68)
		chef=spawn_unit(false,"G1",Vector3(1,-4,60))
		g2=spawn_unit(false,"G2",Vector3(0,-6,67))
		g2.rank=2
		g3=spawn_unit(false,"G3",Vector3(6,-2,53))
		g3.rank=3
		var c=CollisionShape3D.new()
		c.shape=CapsuleShape3D.new()
		c.shape.height=1.8
		c.shape.radius=.34
		c.position.y=.9
		walker.add_child(c)
		walker.collision_mask=5
		camera.make_current()
	func get_general(rang):return [chef,g2,g3][rang-1]
	func enemies_static():return gelee
	func say(texte):
		if "obstrué" in texte or "encombrée" in texte:print(texte)
	func blocked(a,_b):return mur or (obstrue and a.z<49.)
	func end(_b):finished=true
	func spawn_unit(_ami,role,p):
		var u=Soldat.new()
		u.index=guards.size()
		u.role=role
		guards.append(u)
		add_child(u)
		u.position=p
		return u
	func box(_parent,p,_size,_color):
		var n=MeshInstance3D.new()
		add_child(n)
		n.position=p
		return n

func _initialize():run.call_deferred()
func tick(dt):
	age+=dt
	game.battle.waves(dt)
	if game.fuite126:game.fuite126.avancer(dt)

	for v in get_nodes_in_group("rear_transports"):
		if not v.is_queued_for_deletion():v._physics_process(dt)
	for n in get_nodes_in_group("renfort123"):
		for node in n.get_children():
			if node is StaticBody3D:node.force_update_transform()

func lancer(seul=false):
	age=0.
	tirs=0
	game=Terrain.new()
	game.actions=self
	game.scene_file_path="res://fuite126/Extraction.tscn" if seul else "res://origine119/Test188.tscn"
	root.add_child(game)
	game.battle=BATAILLE.new()
	game.add_child(game.battle)
	game.battle.op=game
	game.battle.g=game
	game.set_meta("choix123",-1)
	if seul:
		game.fuite126=FUITE.new()
		game.fuite126.installer(game)
	else:
		game.walker.position=Vector3(0,-10.8,107)
		game.camera.position=game.walker.position+Vector3.UP*1.68
		game.transports188()
		game.transports188()
		assert(game.sorties==2)
	tick(.04)
	return game.fuite126 if seul else game.battle.percee126e

class Epaule extends Node3D:
	var game
	var vue=Camera3D.new()
	var externe=false
	func basculer(_os):
		externe=not externe
		if externe:vue.make_current()
		else:game.camera.make_current()

class Diagnostic extends Node:
	var corps70
	var actif=true
	func ouvert60():return actif
var diagnostic=Diagnostic.new()

class Compagne extends "res://ovni/Corps70.gd":
	var vie:=100.
	func avancer_pose(_dt,_l):alina.global_position=global_position

func alina():
	var a=Compagne.new()
	diagnostic.corps70=a
	a.alina=Node3D.new()
	game.add_child(a.alina)
	a.name="CorpsChronos70"
	a.jeu=game
	a.autonomie="Suivre"
	game.add_child(a)
	var c=CollisionShape3D.new()
	c.shape=CapsuleShape3D.new()
	c.shape.height=1.65
	c.shape.radius=.31
	c.position.y=.92
	a.add_child(c)
	a.collision_layer=0
	a.collision_mask=6
	return a

func pas(dt,m=Vector2.ZERO):
	tick(dt)
	game.camera.position=game.walker.position+Vector3.UP*1.68
	game.pilot.move(game,m,dt)
	var a=game.get_node_or_null("CorpsChronos70")
	if a and a.is_physics_processing():a._physics_process(dt)

func embarquer(n,z:float,dt:float,x:=0.):
	var w=game.walker
	var a=game.get_node_or_null("CorpsChronos70")
	var jet=game.cabine123e
	var h:=SOL.height_at(z)
	w.position=Vector3(x,h,z)
	if a:
		a.global_position=w.position+Vector3.RIGHT
		a.dernier_sol=h
	game.camera.position=w.position+Vector3.UP*1.68
	game.camera.look_at(n.global_position+Vector3.UP)
	game.player_height=0.
	game.jet_on=true
	jet.demander()
	var depart=n.global_position
	for i in ceili(10./dt):
		pas(dt)
		if jet.dedans or not jet.etape:break
	print("Jet ",n.name," depuis ",z," (",h,") vers ",depart," → ",w.position," étape ",jet.etape," t=",jet.duree)
	assert(jet.dedans and jet.nav==n and game.camera.current)
	assert(absf(n.to_local(w.position).y)<.005)
	assert(is_equal_approx(game.player_height,w.position.y-SOL.height_at(w.position.z)))
	var avant=jet.place
	for i in 8:pas(.03,Vector2(.3,0.))
	assert(jet.place.distance_to(avant)>.05)
	if a:
		for i in 60:
			if jet.passagere.phase==4:break
			pas(.03)
		print("Alina ",jet.passagere.phase," ",n.to_local(a.position))
		assert(jet.passagere.phase==4 and absf(n.to_local(a.position).y)<.005)
		assert(a.position.distance_to(w.position)>.5)
		assert(a.alina.global_position==a.global_position and a.autonomie=="Suivre")
		game.frozen=true
		var halte=a.position
		jet.accompagner(game,.1)
		assert(a.position==halte)
		game.frozen=false
	game.jet_on=true
	jet.demander()
	for i in 80:
		pas(.03)
		if not jet.dedans:break
	assert(not jet.dedans and jet.nav==null)
	game.jet_on=false
	if a:
		for i in 240:
			pas(.03)
			if not jet.compagne:break
		assert(not jet.compagne and is_equal_approx(a.position.y,a.sol(a.position)))

func run():
	diagnostic.name="DiagnosticTemple47"
	root.add_child(diagnostic)
	lancer()
	var flotte=get_nodes_in_group("renfort123")
	assert(flotte.size()==2)
	game.corps2284=Epaule.new()
	game.corps2284.game=game
	game.add_child(game.corps2284)
	game.corps2284.add_child(game.corps2284.vue)
	game.corps2284.basculer(false)
	embarquer(flotte[0],107.,.035)
	assert(game.corps2284.externe and game.corps2284.vue.current)
	game.corps2284.basculer(false)
	alina()
	embarquer(flotte[1],93.,.1)
	game.walker.position=Vector3(0.,-9.,75.)
	for i in 180:tick(.035)
	var f=game.battle.percee126e
	assert(f.monte)
	embarquer(f.appui.equipe123.coque,79.,.035)
	embarquer(f.sortie.equipe123.coque,66.,.065)
	for i in 480:
		tick(.05)
		if f.en_descente:break
	assert(f.en_descente)
	embarquer(f.sortie.equipe123.coque,50.,.05)
	assert(f.sortie.elapsed>5.2)
	game.free()
	f=lancer(true)
	for i in 180:tick(.035)
	assert(f.monte)
	alina()
	embarquer(f.appui.equipe123.coque,43.,.035)
	game.free()
	imprevus()
	print("VALIDÉ")
	quit()

func imprevus():
	lancer()
	var jet=game.cabine123e
	var w=game.walker
	var a=alina()
	var v=get_nodes_in_group("rear_transports")[0]
	var n=v.equipe123.coque
	for i in 180:tick(.05)
	v.capture()
	# Départ sous le ventre d’une navette déjà ralliée.
	embarquer(n,n.global_position.z+.05,.14,n.global_position.x)
	var renfort=launch_transport(Vector3(12.,0.,46.),["heavy","soldat"],false,1)
	embarquer(renfort.equipe123.coque,56.,.05)
	var ami=launch_transport(Vector3(7.,0.,44.),[],true,1,true)
	ami.set_meta("vol126",true)
	ami.position=Vector3(7.,9.,44.)
	embarquer(ami.get_child(0),47.,.035)
	# Ordre d’attente, STOP, corps saisi, duo et KO restent prioritaires.
	w.position=Vector3(0.,-.36,50.)
	a.position=w.position+Vector3.RIGHT
	var debut=a.position
	game.jet_on=true
	a.autonomie="Attendre"
	jet.accompagner(game,.1)
	a.autonomie="Suivre"
	diagnostic.actif=false
	jet.accompagner(game,.1)
	diagnostic.actif=true
	a.set_physics_process(false)
	jet.accompagner(game,.1)
	a.set_physics_process(true)
	game.duo.actif=true
	jet.accompagner(game,.1)
	game.duo.actif=false
	a.vie=0.
	jet.accompagner(game,.1)
	assert(a.position==debut and not jet.compagne)
	a.vie=100.
	# Le vol libre sans cible ne doit ni forcer l'embarquement ni perdre Alina.
	for transport in get_nodes_in_group("rear_transports"):transport.hide()
	game.camera.position=w.position+Vector3.UP*1.68
	game.camera.look_at(game.camera.position+Vector3.FORWARD)
	game.jet_on=true
	jet.demander()
	for i in 60:pas(.035)
	assert(not jet.etape and game.player_height>7. and absf(w.position.y-a.position.y)<.2)
	game.jet_on=false
	for i in 90:pas(.035)
	assert(not jet.compagne and game.player_height<.02)
	ami.show()
	# Annulation manuelle et disparition en approche.
	for essai in 2:
		game.jet_on=true
		game.camera.position=w.position+Vector3.UP*1.68
		game.camera.look_at(ami.get_child(0).global_position+Vector3.UP)
		jet.demander()
		pas(.035)
		assert(jet.nav==ami.get_child(0))
		if essai:ami.queue_free()
		else:game.jet_on=false
		pas(.035)
		assert(not jet.etape and not jet.nav and w.position.is_finite())
	game.free()
