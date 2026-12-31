extends SceneTree
# Brancher le contrôleur sur les deux véritables scripts de partenaires,
# avec une scène réduite à des positions, sans rendu ni journal du joueur.
const Acteur=preload("res://ovni/Partenaire117.gd")
const Liaison=preload("res://atelier131/Compagnons.gd")
class Corps extends Node3D:
	var menace
	var suspendue=false
	var rendu=false
	var vie=75
	func permis():return true
	func hostile(_n):return true
	func plat(v):return Vector3(v.x,0,v.z)
class Duo extends Node:
	var initialise=true
	var carnet={"bloque":false,"etat":{"libre":true}}
	var en_veille=false
	var acteurs=[]
	var reculs=[false,false]
class Service extends Node:
	var s
	var suspendu=false
	var corps70
	var diag
	var a
	var g={"pause":false,"studio131":{"actif":true,"temple":{}}}
	func autorise():return true
	func verifier68():return true
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux"):
		quit(2)
		return
	var s=Service.new()
	root.add_child(s)
	s.s=s
	s.diag=s
	var c=Corps.new()
	s.add_child(c)
	s.corps70=c
	c.menace=Node3D.new()
	c.add_child(c.menace)
	c.menace.position=Vector3(0,0,-3)
	var duo=Duo.new()
	s.add_child(duo)
	s.a={"duo117":duo}
	for i in 2:
		var n=Acteur.new()
		s.add_child(n)
		n.add_child(n.aspect)
		n.position=Vector3(i*2-1,0,0)
		n.plan={"regles":{"toujours":{"faire":"observer"}},"gestes":{}}
		duo.acteurs.append(n)
	s.g.studio131.temple={"B2":{"nom":"A","regles":["pv 40 < 2"],"sinon":1},"212":{"nom":"B","regles":["distance 2 > 5"],"sinon":0}}
	var liaison=Liaison.new()
	s.add_child(liaison)
	liaison.set_physics_process(false)
	for i in 3:
		if i==1:
			c.vie=25
			c.menace.position=Vector3(0,0,-1)
		if i==2:s.g.pause=true
		liaison._physics_process(.3)
		var ordres=[]
		for j in 2:
			duo.acteurs[j].penser(c,duo.acteurs[1-j])
			ordres.append(duo.acteurs[j].ordre)
		print("DUO ",ordres)
		assert(ordres==[["approcher","suivre"],["reculer","attendre"],["observer","observer"]][i])
	s.free()
	print("DUO_OK")
	quit()
