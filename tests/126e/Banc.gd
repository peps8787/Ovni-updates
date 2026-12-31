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
var waves:=0
var next_wave:=0.
var assaults:={}
var escorts:={}
var stair_posts:={}
var flank_posts:={}
var target_cache:={}
var conversion_grace_until:=0.
func put(_u,_p):pass
func can_order(_g,_age):return true
func transport_leader(_age):return game.chef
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
	var walker=Node3D.new()
	var camera=Camera3D.new()
	var guards=[]
	var actions
	var pilot={"cabine123e":preload("res://embarquement123i/Jet.gd").new()}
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
		var projection=ProjectionTest.new()
		projection.name="Projection"
		add_child(projection)
		add_child(walker)
		add_child(camera)
		add_child(marker)
		walker.position=Vector3(0,-6,68)
		chef=spawn_unit(false,"G1",Vector3(1,-4,60))
	func get_general(_rang):return chef
	func enemies_static():return gelee
	func say(_texte):pass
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

func tester(seul:bool,cas:String,dt:float):
	age=0.
	tirs=0
	waves=0
	next_wave=0.
	game=Terrain.new()
	game.actions=self
	game.scene_file_path="res://fuite126/Extraction.tscn" if seul else "res://origine119/Test188.tscn"
	root.add_child(game)
	game.battle=BATAILLE.new()
	game.add_child(game.battle)
	game.battle.op=game
	game.battle.g=game
	game.obstrue=cas=="pertes"
	if seul:
		game.fuite126=FUITE.new()
		game.fuite126.installer(game)
	else:
		game.walker.position.z=95.
		tick(dt)
		assert(game.battle.charge==0)
		game.walker.position.z=79.
	tick(dt)
	var f=game.fuite126 if seul else game.battle.percee126e
	assert(f and game.battle.charge==1)
	var avant=f.t
	game.frozen=true
	tick(2.)
	game.frozen=false
	game.gelee=true
	tick(2.)
	game.gelee=false
	assert(f.t==avant)
	var autour:={}
	var embarques:=0
	var controle=false
	var perte=false
	for i in ceili(65./dt):
		tick(dt)
		if f.resultat!="":break
		if game.battle.charge<45:assert(not f.monte)
		if f.monte and not f.en_descente:
			if not controle:
				controle=true
				var groupe=game.guards.filter(func(u):return u.has_meta("barrage126e"))
				var postes={}
				for u in groupe:
					if game.obstrue:assert(u.position.z>=49.)
					postes[u.get_meta("poste126")]=true
				assert(postes.size()==45)
				if not seul:assert(request_g2_wave(40.,age,game.walker.position)=="")
				var formation=preload("res://origine119/characters/Formation188.gd").new()
				formation.distribute(self,groupe,[],Vector3(0,0,66),age)
				assert(formation.player_slots.size()==3)
				game.mur=true
				formation.distribute(self,groupe,[],Vector3(0,0,66),age)
				assert(formation.player_slots.is_empty())
				game.mur=false
			assert(game.guards.filter(func(u):return u.has_meta("barrage126e")).size()==45)
			assert(f.appui.equipe123.coque.get_meta("modele123")!=f.sortie.equipe123.coque.get_meta("modele123"))
			assert(f.appui.equipe123.coque.get_child(0) is MeshInstance3D)
			assert(f.appui.position.distance_to(f.sortie.position)>30.)
			var vec=f.appui.position-f.centre
			autour[Vector2(signf(vec.x),signf(vec.z))]=true
			if cas=="interception":game.grip=[game.chef]
			if cas=="detour":f.sortie.friendly=true
		if cas=="pertes" and f.phase==2 and not perte:
			perte=true
			f.escorte[0].unit.health=0.
		if f.phase==3:
			embarques=f.escorte.filter(func(p):return p.etape==2).size()
			if cas=="bord":
				game.pilot.cabine123e.nav=f.sortie.equipe123.coque
				game.pilot.cabine123e.dedans=true
		if f.phase==4:
			for p in f.escorte:
				assert(p.unit.position.distance_to(f.sortie.equipe123.coque.to_global(p.place))<.01)
	print(cas," autonome=",seul," vague=",game.battle.charge," tirs=",tirs," posés=",f.poses," escorte=",embarques," ",f.resultat)
	assert(game.battle.charge==45 and f.resultat!="")
	assert(game.finished==seul)
	if not seul:assert(game.stage==7)
	if cas in ["fuite","pertes"]:
		assert(f.poses==12 and f.rappels==2 and f.resultat=="G1 s’est échappé")
		assert(embarques==(2 if perte else 3) and game.chef.escaped and tirs>0 and not game.won)
		assert(f.escorte.all(func(p):return p.unit.escaped))
		for x in [-1,1]:
			for z in [-1,1]:assert(autour.has(Vector2(x,z)))
	else:
		assert(f.resultat in ["G1 capturé","Extraction empêchée","Interception à bord"])
		if seul:assert(game.won)
	for i in 12:tick(dt)
	assert(game.battle.charge==45)
	if not seul:
		assert(not request_g2_wave(45.,age,game.walker.position).is_empty())
		assert(get_nodes_in_group("rear_transports").back().landing.z<game.walker.position.z)
	game.free()

func run():
	tester(true,"fuite",1./60.)
	tester(false,"fuite",1./24.)
	tester(true,"interception",.04)
	tester(false,"detour",.04)
	tester(true,"bord",.04)
	tester(false,"pertes",.05)
	game=Terrain.new()
	game.actions=self
	root.add_child(game)
	game.original123i=false
	game.battle=BATAILLE.new()
	game.add_child(game.battle)
	game.battle.op=game
	game.battle.g=game
	age=10.
	for i in 110:tick(.04)
	assert(not game.battle.percee126e and game.battle.charge>0)
	game.free()
	print("VALIDÉ")
	quit()
