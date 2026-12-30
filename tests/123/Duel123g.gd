extends SceneTree
class Garde extends Node3D:
	var health=12.
	var max_health=12.
	var allied=false
	var escaped=false
	var entree121l=true
	var impact121l=false
	var parade121l=false
	var repousse121l=Vector3.ZERO
	var proxy=null
	var pression121v=0.
	var riposte121v=0.
	func defense121v(_dt):pass
	func setup_hall(_op,p,_a):position=p
	func configure_role(_r):pass
	func centre():return position+Vector3.UP
class Jeu extends Node3D:
	var game=self
	var actions=self
	var moving=true
	var frozen=false
	var pro_hp=100.
	var walker=Node3D.new()
	var units=[]
	var guards=[]
	var rallied=[]
	var marker=Label3D.new()
	var objective=""
	func refresh_squad():pass
	func enemies_static():return false
	func blocked(_a,_b):return false
	func zone121k(_p):return true
	func spawn(p,_a,_i,_s):
		var u=Garde.new()
		add_child(u)
		u.position=p
		units.append(u)
		return u
func _initialize():run.call_deferred()
func run():
	var j=Jeu.new()
	root.add_child(j)
	j.add_child(j.marker)
	j.add_child(j.walker)
	j.walker.position=Vector3(0,0,47)
	var d=preload("res://origine119/play/Parvis123g.gd").new()
	j.add_child(d)
	d.decalage=Vector3(-30,-5.75,78)
	d.ouvrir(j,Garde.new(),.016)
	for i in 301:d.avancer(1./60.)
	assert(d.modele.os and d.garde121s.size()==4 and d.boss.health==650.)
	assert(absf(d.boss.position.x)<.01 and absf(d.boss.position.z-42.6)<1.)
	d.boss.health=0.
	d.boss.impact121l=true
	d.avancer(.016)
	assert(not d.vaincu())
	for u in d.garde121s:u.health=0.
	assert(d.vaincu())
	d.finir(true)
	print("OK PARVIS")
	quit()
