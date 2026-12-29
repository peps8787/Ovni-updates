extends SceneTree
# Témoin intérieur et poses construites sur une copie de test.
class Jeu extends Node3D:
	var guards=[]
	var manual
	var actions
	var pro_mode=false
	var walker=Node3D.new()
	func enemies_static():return false

class Actions extends RefCounted:
	signal pas_refuse121i(unite,objectif:Vector3,freins:int)
	var controlled
	var held
	var pull_target
	var age=0.
	var moving=true
	func update_lod(_g,_dt):pass

class Salle extends RefCounted:
	var game
	var units=[]
	var temple_v9=true
	var finished=false
	var frozen=false
	var visite92=false
	var beach=false
	var elapsed=0.
	var soutien188={"pilote":false}
	var ailes_combat
	var order=1
	var poste=true
	func dans_ailes():return false
	func called(_g):return true
	func order_goal(g,_p):return g.position if poste else Vector3(8,0,0)
	func blocked(_a,_b):return true

func _initialize():run.call_deferred()
func froid():return false

func mouvement(o,jeu,salle):
	salle.elapsed+=1./60.
	o.suivre(jeu,salle,1./60.,froid,false)

func silhouette(g,o,angle,flexion):
	var rotation=Basis(Vector3.RIGHT,angle)
	var bassin=Vector3(0,1.043,0)
	for k in o.CENTRES:
		var b=rotation
		if k in [3,5]:b=b*Basis(Vector3.RIGHT,flexion)
		g.parts[k].global_transform=Transform3D(b,bassin-b*bassin)

func lever(o,jeu,salle,g,cas:String):
	g.ragdoll={"following":false,"detached":{},"simple":false}
	silhouette(g,o,PI*.5,0.)
	for i in 12:mouvement(o,jeu,salle)
	if cas=="invisible":g.parts[1].hide()
	if cas=="LOD":g.visual_lod+=1
	if cas=="mort":g.health=0.
	if cas=="transport":g.ragdoll.following=true
	mouvement(o,jeu,salle)
	g.ragdoll=null
	for i in 37:
		var t:=float(i)/36.
		if cas=="perte" and i==15:o.suivre(jeu,salle,.6,froid,false)
		g.rising=1.-t
		silhouette(g,o,(1.-t)*PI*.5,.6*sin(PI*t) if cas=="articulé" else 0.)
		mouvement(o,jeu,salle)
	g.health=g.max_health
	g.parts[1].show()
	for i in 8:mouvement(o,jeu,salle)

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var o=d.atelier109.observation121i
	var jeu=Jeu.new()
	root.add_child(jeu)
	jeu.add_child(jeu.walker)
	jeu.actions=Actions.new()
	var salle=Salle.new()
	salle.game=jeu
	for prefixe in ["","origine119/"]:
		var g=load("res://"+prefixe+"play/HallGuard.gd").new()
		jeu.add_child(g)
		g.setup_hall(salle,Vector3.ZERO,true)
		g.delay=120.
		salle.units=[g]
		var nb=o.fiches.size()
		o.commencer("salle-"+str(nb),nb+1)
		salle.poste=true
		for i in 120:
			mouvement(o,jeu,salle)
			g.tick(1./60.)
		assert(o.fiches.size()==nb)
		salle.poste=false
		for i in 150:
			mouvement(o,jeu,salle)
			g.tick(1./60.)
		assert(o.fiches.size()==nb+1 and o.fiches.back().zone=="intérieur" and o.fiches.back().type=="blocage")
		assert(g.position==Vector3.ZERO and o.fiches.back().mesures==150)
		assert((o.fiches.back().indices.dont_detours>0)==(prefixe==""))
		assert(o.fiches.back().indices.refus_avec_decor==150)
		print("SALLE_OK ",prefixe," refus=",o.fiches.back().mesures)
		if prefixe=="":
			var mesures=o.compte.releves_mesures
			for cas in ["invisible","LOD","mort","transport","perte","articulé"]:
				lever(o,jeu,salle,g,cas)
				assert(o.fiches.size()==nb+1,cas)
			assert(o.compte.releves_mesures==mesures+1)
			lever(o,jeu,salle,g,"rigide")
			assert(o.fiches.size()==nb+2 and o.fiches.back().indices.rigide and not o.fiches.back().indices.brusque)
			print("POSES_OK ",o.compte.releves_mesures," évaluables, ",o.compte.incomplets," incomplets")
		var bassin=RigidBody3D.new()
		jeu.add_child(bassin)
		bassin.position=Vector3(0,g.reaction_ground(0.)+.3,0)
		g.ragdoll={"following":false,"detached":{},"simple":false,"bones":{12:bassin}}
		g.rest_time=1.5
		var avant=o.fiches.size()
		for i in 45:mouvement(o,jeu,salle)
		salle.frozen=true
		mouvement(o,jeu,salle)
		salle.frozen=false
		for i in 45:mouvement(o,jeu,salle)
		assert(o.fiches.size()==avant)
		for i in 60:mouvement(o,jeu,salle)
		assert(o.fiches.size()==avant+1 and o.fiches.back().type=="au sol")
		g.ragdoll=null
		bassin.free()
		print("SURVIVANT_OK ",prefixe)
		o.finir()
		salle.units=[]
		g.free()
	d.urgence()
	jeu.free()
	print("CAS_OK")
	quit()
