extends SceneTree
# Appuyer les vérifications sur les acteurs et le décor de test historiques.
const Libre=preload("res://auto134/PartitionLibre.gd")
const Banc=preload("res://auto134/BancLibre.gd")
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var dir=get_script().resource_path.get_base_dir()
	var Combat=load(dir.path_join("../137b/Combat.gd").simplify_path())
	var ancien=load(dir.path_join("../138/Libre.gd").simplify_path()).ATTAQUE
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	for i in 35:await process_frame
	assert(e.autorise() and e.programmes.size()==3 and not e.gestes)
	for invalide in [0,-5,INF,NAN,true,null,"9",[],{}]:
		assert(not Libre.lire(ancien.merged({"duree":invalide})))
	var naturel=ancien.merged({"orientation":"080808","rythme":"188888"},true)
	var duree=Libre.horloge(naturel).duree
	assert(duree>3.9 and Banc.tester(e,naturel).motif=="")
	assert(is_equal_approx(Libre.horloge(naturel.merged({"duree":.1})).duree,duree))
	var tres_long=ancien.merged({"duree":1234567.89})
	assert(is_equal_approx(Libre.horloge(tres_long).duree,1234567.89))
	assert(Banc.tester(e,tres_long).contact)
	print("DUREE_OK • %.2f s sans durée imposée, vitesse sûre et essai de 1234567.89 s accepté"%duree)
	var attaque=ancien.merged({"duree":8.5,"idee":"Essai long"})
	var repos=ancien.merged({"orientation":"00","saut":2,"brasG":"4862","brasD":"223","duree":12.75,"idee":"Repos long"},true)
	assert(e.proposition("Ahsoka",JSON.stringify(attaque),true,"GPT-OSS 120B"),e.retour)
	assert(e.gestes.back().contact)
	assert(not e.proposition("Ahsoka",JSON.stringify(ancien),true,"Qwen 3B") and "variante" in e.retour)
	assert(e.proposition("Ahsoka",JSON.stringify(repos),true,"Qwen 32B"),e.retour)
	assert(not e.gestes.back().contact)
	var gestes=e.gestes.duplicate(true)
	e.sauver()
	e.gestes.clear()
	e.charger()
	assert(not e.verrou and e.gestes==gestes and e.gestes.back().poses.duree==12.75)
	assert("Durée choisie par Alina" in e.Geste.source(e.gestes.back()))
	var jeu=Combat.Arene.new()
	var c=Combat.Chef.new()
	root.add_child(jeu)
	jeu.add_child(c)
	c.jeu=jeu
	c.set_physics_process(true)
	d.corps70=c
	var service=e.get_parent().get_child(3)
	service._physics_process(.016)
	var a=service.alliee
	assert(is_instance_valid(a) and a.programme)
	a.aspect.temps=1.
	a.decision=50.
	a.direction=Vector3.ZERO
	a.position=Vector3(a.ecart*a.aspect.moteur.trajet.formation,0,a.aspect.moteur.trajet.retrait)
	for i in 1274:a.jouer(c,.01)
	assert(a.repos and a.repos.id==2 and a.repos.departs==1 and a.temps_repos>12.7)
	for i in 2:a.jouer(c,.01)
	assert(not a.repos and a.impacts==0)
	print("REPOS_OK • durée 12,75 s, lecture unique et fin après sauvegarde")
	c.menace=Combat.Cible.new()
	jeu.add_child(c.menace)
	a.cible=c.menace
	a.position=Vector3.ZERO
	a.rotation.y=0.
	a.consigne="frapper"
	a.cadence=0.
	c.menace.position=Vector3(0,0,1.10)
	var moment=-1.
	for i in 849:
		a.jouer(c,.01)
		assert(a.geste>=0. and a.geste_appris.id==1)
		if a.impacts and moment<0.:moment=(i+1)*.01
	assert(moment>3.9 and a.impacts==1 and e.gestes[0].impacts==1 and c.menace.health==386.)
	for i in 3:a.jouer(c,.01)
	assert(a.geste<0. and e.gestes[0].departs==1)
	print("ATTAQUE_OK • durée 8,5 s, un impact à %.2f s, fin et aucun redémarrage anticipé"%moment)
	a.cadence=0.
	a.jouer(c,.01)
	assert(a.cadence>8.)
	c.menace=null
	a.jouer(c,.01)
	assert(a.geste<0. and not a.horloge and a.cadence<=.08)
	print("INTERRUPTION_OK • cible perdue, délai résiduel supprimé")
	d.corps70=null
	jeu.queue_free()
	d.stop()
	quit()
