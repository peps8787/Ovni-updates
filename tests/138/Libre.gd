extends SceneTree
# Données de test uniquement. Le paquet distribué ne contient aucune de ces pistes.
const Libre=preload("res://auto134/PartitionLibre.gd")
const Banc=preload("res://auto134/BancLibre.gd")
const Corps=preload("res://ahsoka133/Corps.gd")
const Moteur=preload("res://ahsoka135/ProgrammeCorps.gd")
const ATTAQUE={"saut":0,"rythme":"7555","orientation":"22224","buste":"664","tete":"424",
	"genouG":"2444","genouD":"534","pas":"364","brasG":"5744","hautG":"624",
	"coudeG":"645","lameG":"644","brasD":"1344","hautD":"264","coudeD":"744","lameD":"324"}
const ANCIEN={"contact":{"arc_d":0,"arc_g":1,"bras_d":-1,"bras_g":2,"genoux":1,"pivot":0},"elan":{"arc_d":1,"arc_g":0,"bras_d":-1,"bras_g":1,"genoux":1,"pivot":0},"retour":{"arc_d":0,"arc_g":1,"bras_d":-2,"bras_g":2,"genoux":1,"pivot":0}}

func _initialize():run.call_deferred()

func marqueurs(b):
	var points=b.segment(0)+b.segment(1)
	for k in ["DEF-shin.L","DEF-foot.R","DEF-spine.006","DEF-hand.R","DEF-forearm.L"]:
		points.append(b.rig.global_transform*b.rig.get_bone_global_pose(b.idx[k]).origin)
	return points

func independance(e):
	var b=Corps.new()
	root.add_child(b)
	assert(b.monter())
	var h=Libre.horloge(ATTAQUE)
	var etat={"main":0,"hauteur":-.6,"geste":.58,"poses":ATTAQUE,"code":{"elan":10,"coupe":11}}
	b.moteur=Moteur.new().ecrire(12)
	b.animer(.1,false,etat)
	var points=marqueurs(b)
	var p=Libre.instant(h,.58)
	assert(p.y==1.)
	assert(is_equal_approx(b.get_child(0).rotation.y,(Libre.valeur(ATTAQUE.orientation,p.x)-4.)*PI*.25))
	b.moteur=Moteur.new().ecrire(789)
	etat.merge({"main":1,"hauteur":.6,"code":{"elan":225,"coupe":90},"cible":true,"vitesse":4.},true)
	b.animer(.45,true,etat)
	var autre=marqueurs(b)
	for i in points.size():assert(points[i].distance_to(autre[i])<.0001)
	etat.poses=ATTAQUE.duplicate()
	etat.poses.brasG="00"
	b.animer(.01,true,etat)
	assert(b.segment(0)[1].distance_to(points[1])>.35)
	assert(b.segment(1)[1].distance_to(points[3])<.0001)
	etat.poses=ATTAQUE.duplicate()
	var y=b.position.y
	etat.poses.saut=3
	b.animer(.01,true,etat)
	assert(b.position.y>y+.3)
	b.animer(.01,false,{})
	assert(is_zero_approx(b.get_child(0).rotation.y))
	assert(Libre.horloge(ATTAQUE).duree!=Libre.horloge(ATTAQUE.merged({"rythme":"88888"},true)).duree)
	b.free()
	assert(e.gestes.size()==0)
	print("INDEPENDANCE_OK • deux moteurs, deux mains, hauteurs et codes opposés • neuf points identiques")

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
	assert(e.autorise() and e.programmes.size()==3 and not e.gestes)
	independance(e)
	for mauvais in [null,{},[],ANCIEN,42]:
		assert(not e.proposition("Ahsoka",JSON.stringify(mauvais),true,"Qwen 3B"))
	for entree in [{"saut":-1},{"saut":2.5},{"saut":true},{"hautG":"22\n"},{"pas":44},{"pas":"nine"},{"rythme":"10"},{"tete":"1"},{"tete":"1234567"},{"lameD":"99"},{"script":"exec"}]:
		assert(not Libre.lire(ATTAQUE.merged(entree,true)))
	var fixe=ATTAQUE.duplicate()
	for k in Libre.PISTES:fixe[k]="44"
	assert(Banc.tester(e,fixe).motif)
	assert(not e.proposition("Ahsoka",JSON.stringify(ATTAQUE),true,"Qwen 1,5B"))
	assert(e.proposition("Ahsoka",JSON.stringify(ANCIEN),true,"Qwen 1,5B"))
	assert(e.proposition("Ahsoka",JSON.stringify(ATTAQUE),true,"Qwen 3B"),e.retour)
	assert(not e.proposition("Ahsoka",JSON.stringify(ATTAQUE.merged({"rythme":"88"},true)),true,"Qwen 3B"))
	var g=e.gestes.back()
	assert(g.contact)
	var repos=ATTAQUE.merged({"orientation":"00","saut":2,"brasG":"4862","brasD":"223"},true)
	assert(e.proposition("Ahsoka",JSON.stringify(repos),true,"Qwen 3B"),e.retour)
	assert(not e.gestes.back().contact)
	var demande=Libre.demande(e.gestes,e.retour)
	assert(demande.messages.size()==1 and JSON.stringify(demande).length()<8000)
	assert("4862" not in demande.messages[0].content and "contact" not in demande.response_format.schema.properties)
	assert(not e.charger_gestes([{"id":1.,"departs":0.,"impacts":0.,"modele":"Qwen 3B","poses":repos,"contact":"non"}]))
	var liste=e.gestes.duplicate(true)
	e.sauver()
	e.gestes.clear()
	e.charger()
	assert(not e.verrou and e.gestes==liste)
	assert("variante" in e.Geste.source(e.gestes[0]) and "création libre" in e.Geste.source(e.gestes.back()))
	print("CARNET_OK • ancien et nouveau format • doublon, entrée hors limites et pose fixe rejetés")
	# Réutiliser le décor contrôlé de la 137b, sans modifier la logique de l'alliée.
	var Combat=load(get_script().resource_path.get_base_dir().path_join("../137b/Combat.gd").simplify_path())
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
	a.decision=10.
	a.direction=Vector3.ZERO
	a.position=Vector3(a.ecart*a.aspect.moteur.trajet.formation,0,a.aspect.moteur.trajet.retrait)
	a.jouer(c,.01)
	assert(a.repos and a.repos.id==3 and a.repos.departs==1)
	assert(a.impacts==0)
	c.menace=Combat.Cible.new()
	jeu.add_child(c.menace)
	a.cible=c.menace
	a.position=Vector3.ZERO
	a.rotation.y=0.
	a.consigne="frapper"
	a.decision=10.
	a.cadence=0.
	c.menace.position=Vector3(0,0,1.10)
	var moment=-1.
	for i in floori(Libre.horloge(ATTAQUE).duree*100.):
		a.jouer(c,.01)
		assert(not a.repos and a.geste_appris.id==2)
		if a.impacts and moment<0.:moment=a.geste
	assert(moment>.68,"contact attendu après l'ancienne fenêtre, valeur %.3f"%moment)
	assert(a.impacts==1 and e.gestes[1].impacts==1 and c.menace.health==386.)
	jeu.mur=true
	a.cadence=0.
	for i in 146:a.jouer(c,.01)
	assert(c.menace.health==386. and e.gestes[1].departs==1)
	print("CONTACT_OK • phase %.3f • un impact • mur respecté • geste de repos interrompu"%moment)
	e.basculer()
	assert(not e.debut_geste() and not e.debut_geste(true))
	d.corps70=null
	jeu.queue_free()
	d.stop()
	print("LIBRE_OK")
	quit()
