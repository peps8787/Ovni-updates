extends SceneTree
const N=preload("res://ovni/NeuronesAlina.gd")
const Pilote=preload("res://tactique132/Pilote.gd")
class Corps extends "res://ovni/Autonomie107.gd":
	func permis()->bool:return true
	func _physics_process(_dt:float):pass
	func _exit_tree():pass
class Service extends Node:
	var suspendu=false
	var g={"pause":false,"studio131":{"tactique":true}}
	var diag={}
	func autorise():return true
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("BANC_132")!="1" or not OS.has_feature("linux") or FileAccess.file_exists(N.SAUVEGARDE):
		quit(2)
		return
	var c=Corps.new()
	root.add_child(c)
	c.jeu={"manual":{"frozen":false},"duo":{"actif":false}}
	var s=Service.new()
	root.add_child(s)
	s.diag.corps70=c
	var n=N.new()
	n.commencer121e(1)
	Pilote.new().installer(n,s)
	c.neurones120=n
	c.menace=Node3D.new()
	root.add_child(c.menace)
	c.menace.position=Vector3(0,0,5)
	c.vie=100
	c.energie=100
	c.savoir.zone="parvis"
	var premier=""
	for i in 4:
		c.action=c.choisir120({"assaut":9,"garde":0},Vector2i(12,2))
		if i==0:premier=c.action
		print("CHOIX ",i," ",c.action," ",n.pilote.reglage)
		c.mesurer121(c.menace.position,1.)
		if i==0:
			c.impact120(c.vie)
			assert(n.pilote.echecs_directs==0)
		if c.action!=premier:
			c.issue120(false)
			break
		c.impact120(c.vie+1.)
	n.vider()
	print("RESULTATS ",n.pilote.echecs_directs," ",n.pilote.succes_directs)
	assert(n.pilote.echecs_directs>=1 and n.pilote.succes_directs==1)
	assert(n.sauver())
	var relu=N.new()
	Pilote.new().installer(relu,s)
	print("COMPARAISON ",relu.pilote.reglage," ", n.pilote.reglage, " ", relu.lecture_seule)
	assert(relu.pilote.reglage.size()>0)
	for k in n.pilote.reglage:assert(is_equal_approx(relu.pilote.reglage[k][0],n.pilote.reglage[k][0]) and relu.pilote.reglage[k][1]==n.pilote.reglage[k][1])
	print("REPRISE_OK ",relu.pilote.reglage)
	c.menace.free()
	c.lame.arm.free()
	c.lame.flash.free()
	c.lame.rod.free()
	c.lame.free()
	c.pistolet.free()
	c.free()
	s.free()
	quit()
