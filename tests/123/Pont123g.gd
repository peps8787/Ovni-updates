extends SceneTree
class Jeu extends Node3D:
	var walker=CharacterBody3D.new()
	var camera=Camera3D.new()
	var jet_on=true
	var pro_mode=false
	var pro_hp=100.
	var manual=self
	var finished=false
	var player_height=0.
	var lift=0.
	var yaw=0.
	const OBSERVER_MAX_ALTITUDE=18.
	func blocked(_a,_b):return false
	func ground_at(_g,_p,_h):return 0.
	func say(s):print(s)
class Vol extends Node3D:
	var manifest=["soldat"]
	var passengers=[]
	var landing=Vector3.ZERO
	var world
	var elapsed=6.
func _initialize():run.call_deferred()
func run():
	for id in [1,2]:
		var g=Jeu.new()
		root.add_child(g)
		g.add_child(g.walker)
		g.walker.add_child(g.camera)
		g.camera.position.y=1.6
		g.camera.make_current()
		var v=Vol.new()
		v.world=g
		g.add_child(v)
		v.position.y=6.05
		var n=preload("res://renfort123/Flotte.gd").appareil(g,id,false)
		v.add_child(n)
		assert(n.get_child_count()==6)
		for point in [Vector3(-19,0,6),Vector3(10,0,0),Vector3.ZERO]:
			var jet=preload("res://renfort123/Jet123e.gd").new()
			g.walker.position=point
			g.camera.look_at(n.global_position,Vector3.FORWARD if point==Vector3.ZERO else Vector3.UP)
			g.jet_on=true
			for i in 200:
				assert(jet.avancer(g,g,Vector2.ZERO,1./60.))
				if jet.dedans:break
			assert(jet.dedans and absf(g.walker.position.y-6.05)<.01)
			g.jet_on=point==Vector3.ZERO
			for i in 110:
				jet.avancer(g,g,Vector2(-jet.cote,0),1./60.)
				if not jet.dedans:break
			assert(not jet.dedans and absf(n.to_local(g.walker.position).x)>1.88)
		g.free()
	print("OK B+C")
	quit()
