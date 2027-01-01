extends SceneTree
# Arène contrôlée. Les acteurs, l'interpréteur et la liaison sont ceux du jeu.
class Arene extends Node3D:
	var manual=self
	var walker=self
	var pilot=self
	var duo={"actif":false}
	var actions={"moving":true,"shots":[]}
	var temple_v9=true
	var finished=false
	var frozen=false
	var visite92=false
	var mur=false
	func ground_at(_jeu,_position,_hauteur):return 0.
	func blocked(_debut,_fin):return mur

class Cible extends Node3D:
	func centre():return global_position+Vector3.UP

class Chef extends Node3D:
	var rendu=false
	var suspendue=false
	var conclu=false
	var pacifique=false
	var epuisee=false
	var vie=100.
	var autonomie="Libre"
	var jeu
	var cap=0.
	var menace
	var appui
	func permis():return not pacifique
	func autorise(_p):return true
	func hostile(u):return u==menace and is_instance_valid(u)
	func en_travers(_p,_debut,_fin):return false
	func plat(v):return Vector3(v.x,0,v.z)

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	for i in 35:await process_frame
	assert(e.autorise() and e.programmes.size()==3)
	# Rotation locale seule, sans demande au modèle.
	for i in 120:
		var nom=e.eleve136(i)
		if e.resultats[nom].situations.size()<6:e.chercher(nom)
	for nom in e.P.NOMS:
		assert(e.resultats[nom].situations.size()==6,nom)
		assert(e.code(nom).has("tactiques"))
		print("LOCAL ",nom," ",e.programmes[nom].version," ",e.code(nom).tactiques)
	var jeu=Arene.new()
	var c=Chef.new()
	root.add_child(jeu)
	jeu.add_child(c)
	c.jeu=jeu
	c.set_physics_process(true)
	c.menace=Cible.new()
	jeu.add_child(c.menace)
	c.menace.position=Vector3(0,0,1.3)
	d.corps70=c
	assert(e.en_combat())
	var service=e.get_parent().get_child(3)
	service._physics_process(.016)
	var a=service.alliee
	assert(is_instance_valid(a) and a.programme==e.code("Ahsoka"))
	a.position=Vector3(.9,0,0)
	a.cadence=.45
	a.geste=-1.
	a.penser(c,null)
	assert(a.consigne=="inverser")
	a.geste=.45
	a.penser(c,null)
	assert(a.consigne!="inverser")
	a.geste=-1.
	a.cadence=0.
	a.repetitions=4
	a.penser(c,null)
	var direction=a.direction
	assert(a.consigne=="flanc")
	a.repetitions=7
	a.penser(c,null)
	assert(a.consigne=="inverser" and a.direction.dot(direction)<0.)
	var duo=e.s.a.duo117
	for i in 2:
		var n=preload("res://ovni/Partenaire117.gd").new()
		jeu.add_child(n)
		n.add_child(n.aspect)
		n.plan={"regles":{},"gestes":{}}
		n.position=Vector3(-1. if i==0 else 1.,0,0)
		n.cadence=.5
		duo.acteurs[i]=n
	e._physics_process(.25)
	for n in duo.acteurs:
		n.penser(c,null)
		assert(n.ordre=="reculer" and n.direction.dot(n.position-c.menace.position)>0.)
		n.repetitions=7
	e._physics_process(.25)
	for i in 2:
		var n=duo.acteurs[i]
		n.penser(c,null)
		var nom=e.P.NOMS[i+1]
		assert(n.ordre==("flancD" if e.code(nom).flanc=="gauche" else "flancG"))
		n.repetitions=0
		assert(n.tirs==0)
	# Un mur interdit le soin et le tir. Un seul partenaire soigne à la reprise.
	c.vie=60.
	jeu.mur=true
	e._physics_process(.25)
	assert(c.vie==60.)
	jeu.mur=false
	e._physics_process(.25)
	assert(c.vie>=67. and c.vie<=74.)
	e.basculer()
	assert(not e.en_combat() and not e.code("Ahsoka"))
	e.get_parent().get_child(1).restaurer()
	for n in duo.acteurs:assert(n.plan.regles.is_empty())
	duo.acteurs=[null,null]
	d.corps70=null
	jeu.queue_free()
	d.stop()
	print("CONSIGNES_OK")
	quit()
