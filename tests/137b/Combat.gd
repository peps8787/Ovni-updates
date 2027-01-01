extends SceneTree
# Arène contrôlée. Les scripts du personnage et de son squelette sont ceux du jeu.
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
	func slice_target(cible,_lame,_direction,points,_nom,_id):cible.health-=points
	func ground_at(_jeu,_position,_hauteur):return 0.
	func blocked(_debut,_fin):return mur

class Cible extends Node3D:
	var health=400.
	func centre():return global_position+Vector3.UP

class Chef extends Node3D:
	var neurones120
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
	# Séquence issue du banc Qwen, jamais installée dans le jeu par défaut.
	var poses={"contact":{"arc_d":0,"arc_g":1,"bras_d":-1,"bras_g":2,"genoux":1,"pivot":0},"elan":{"arc_d":1,"arc_g":0,"bras_d":-1,"bras_g":1,"genoux":1,"pivot":0},"retour":{"arc_d":0,"arc_g":1,"bras_d":-2,"bras_g":2,"genoux":1,"pivot":0}}
	var avant=e.programmes.Ahsoka.duplicate(true)
	for mauvais in [null,{},[],{"elan":"exec"},42]:
		assert(not e.proposition("Ahsoka",JSON.stringify(mauvais),true))
	var faux=poses.duplicate(true)
	faux.elan.pivot=2.5
	assert(not e.proposition("Ahsoka",JSON.stringify(faux),true))
	faux.elan.pivot=3
	assert(not e.proposition("Ahsoka",JSON.stringify(faux),true))
	assert(avant==e.programmes.Ahsoka and not e.gestes)
	assert(e.proposition("Ahsoka",JSON.stringify(poses),true),e.retour)
	assert(not e.proposition("Ahsoka",JSON.stringify(poses),true))
	assert(e.gestes.size()==1 and e.programmes.Ahsoka.code==avant.code)
	var g=e.gestes[0]
	var jeu=Arene.new()
	var c=Chef.new()
	root.add_child(jeu)
	jeu.add_child(c)
	c.jeu=jeu
	c.set_physics_process(true)
	c.menace=Cible.new()
	jeu.add_child(c.menace)
	c.menace.position=Vector3(0,0,5.)
	d.corps70=c
	assert(e.en_combat())
	var service=e.get_parent().get_child(3)
	service._physics_process(.016)
	var a=service.alliee
	assert(is_instance_valid(a) and a.programme==e.code("Ahsoka"))
	a.position=Vector3.ZERO
	c.menace.position=Vector3(0,0,1.08)
	a.cible=c.menace
	a.geste=-1.
	a.cadence=0.
	a.decision=0.
	a.aspect.temps=1.
	a.aspect.garde=1.
	# La méthode du Temple choisit le geste, place les lames puis teste le contact.
	var ecart=0.
	for i in 36:
		a.jouer(c,.01)
		assert(a.geste_appris==g)
		if a.geste>.2 and a.geste<.3:
			var pointe=a.aspect.segment(1-a.main)[1]
			a.aspect.animer(0.,false,{"cible":true,"geste":a.geste,"main":a.main,"code":a.programme})
			ecart=maxf(ecart,pointe.distance_to(a.aspect.segment(1-a.main)[1]))
	assert(g.departs==1 and ecart>.16)
	assert(a.impacts==1 and g.impacts==1 and c.menace.health==386.)
	print("Geste exécuté • écart de pointe %.2f m • un impact sur cible de test"%ecart)
	e.sauver()
	e.gestes.clear()
	e.charger()
	assert(e.gestes[0]==g)
	e.basculer()
	assert(not e.debut_geste() and not e.code("Ahsoka"))
	d.corps70=null
	jeu.queue_free()
	d.stop()
	print("COMBAT_GESTES_OK")
	quit()
