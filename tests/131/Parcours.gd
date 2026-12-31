extends SceneTree
# État initial identique pour les deux passes. Toutes les mesures sont locales au test.
const R=preload("res://atelier131/Reactions.gd")
class Corps extends "res://ovni/Autonomie107.gd":
	func sol(_p:Vector3)->float:return 0.
	func _exit_tree():pass
	func _physics_process(_dt:float):pass
class Monde extends RefCounted:
	var flux
	var mur
	var ferme=false
	func blocked(a,b):
		return ferme or (mur!=null and mur.intersects_segment(a,b)!=null)

func _initialize():run.call_deferred()
func rejouer(c,u,r,op,x,obstacle,actif):
	op.ferme=obstacle<0
	op.mur=AABB(Vector3(-obstacle,0,-1.55),Vector3(2*obstacle,2,.4)) if obstacle>0 else null
	c.classe_r[0]={"murs":0,"replis":0,"ordres":0}
	c.eleves_r[0]=u.get_instance_id()
	c.origines_r[0]=u.position
	c.cibles108.fill(Vector3.INF)
	c.obstacles_r[0]=0
	c.delai_postes121e[0]=0.
	c.instant_r[0]=-1.
	c.derniers_r[0]=Vector3.INF
	c.observation109.temps=0.
	var cible=Vector3(x,0,-3.)
	for pas in 3:
		c.observation109.temps+=.5
		c.cibles108[0]=c.placer_r(0,cible,Vector3.FORWARD)
		if actif:
			var change=r.poste(c,0,u)
			assert(not change or pas==2)
	var but=c.cibles108[0]
	if not but.is_finite():return false
	assert(not op.blocked(c.position+Vector3.UP,but+Vector3.UP))
	return not op.blocked(u.position+Vector3.UP,but+Vector3.UP)

func run():
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux"):
		quit(2)
		return
	var c=Corps.new()
	root.add_child(c)
	var op=Monde.new()
	c.jeu={"manual":op}
	c.interieur108=true
	var u=Node3D.new()
	root.add_child(u)
	u.position=Vector3(-.6,0,0)
	var r=R.new()
	var tot=0
	var avant=0
	var apres=0
	for largeur in [0.,.25,.65,1.3,3.,-1.]:
		for x in [-2.,-1.,0.,1.,2.]:
			var a=rejouer(c,u,r,op,x,largeur,false)
			var b=rejouer(c,u,r,op,x,largeur,true)
			assert(not a or b)
			if largeur<0:assert(not b)
			avant+=int(a)
			apres+=int(b)
			tot+=1
	print("POSTES ",tot," avant ",avant," après ",apres," ",r.resultats)
	assert(apres>avant)
	# Même paroi, même action, aucune sortie essayée avant le troisième refus.
	op.ferme=false
	c.latere=Vector3.RIGHT
	c.direction=Vector3.ZERO
	for i in 3:
		c.choix+=1
		c.paroi_r={"n":i+1,"choix":c.choix,"action":c.action,"normale":Vector3.BACK}
		assert(r.degager(c)==(i==2))
	var direction=c.direction
	assert(not direction.is_zero_approx())
	c.observation109.temps+=.4
	r.mesurer(c)
	c.direction=Vector3.ZERO
	c.choix+=1
	c.paroi_r={"n":3,"choix":c.choix,"action":c.action,"normale":Vector3.BACK}
	assert(r.degager(c) and direction!=c.direction)
	c.position+=c.direction*.4
	c.observation109.temps+=.4
	r.mesurer(c)
	assert(r.resultats.sorties==1)
	print("PARCOURS_OK • nouvelle direction après immobilité ",r.archives)
	r.free()
	c.lame.arm.free()
	c.lame.flash.free()
	c.lame.rod.free()
	c.lame.free()
	c.pistolet.free()
	c.free()
	u.free()
	quit()
