extends SceneTree
# Combat contrôlé avec les mêmes scripts, le modèle et les deux vraies lames.
const Libre=preload("res://auto134/PartitionLibre.gd")
class Chef extends "../137b/Combat.gd".Chef:
	var action="assaut"
	var proche121
	var ami=false
	func hostile(u):return is_instance_valid(u) and (u==menace or u==proche121)
	func en_travers(_p,_debut,_fin):return ami

class Jeu extends "../137b/Combat.gd".Arene:
	var obo=self
	var rendus=0
	var etincelles=0
	func spark(_p):etincelles+=1
	func release_object(nom,n):
		assert(nom=="tir")
		rendus+=1
		n.queue_free()

func _initialize():run.call_deferred()

func courbes():
	for s in ["0008","80731","14683","018","71234","003330","808080"]:
		for i in s.length():
			assert(is_equal_approx(Libre.valeur(s,float(i)/(s.length()-1),true),float(s[i])))
		for i in s.length()-1:
			var a=int(s[i])
			var b=int(s[i+1])
			for j in 121:
				var y=Libre.valeur(s,(i+j/120.)/(s.length()-1),true)
				assert(y>=mini(a,b)-.00001 and y<=maxi(a,b)+.00001)
	var avant=Libre.valeur("048",.499,true)
	var apres=Libre.valeur("048",.501,true)
	assert(avant<3.995 and apres>4.005)
	print("PISTES_OK • positions, tenues, continuité et extrema respectés")

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	courbes()
	var dir=get_script().resource_path.get_base_dir()
	var Combat=load(dir.path_join("../137b/Combat.gd").simplify_path())
	var R=load(dir.path_join("../138/Libre.gd").simplify_path())
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	for i in 35:await process_frame
	assert(not e.gestes)
	var liaison=R.ATTAQUE.merged({"orientation":"00","saut":2,"brasG":"4862","brasD":"223"},true)
	assert(e.proposition("Ahsoka",JSON.stringify(R.ANCIEN),true))
	assert(e.proposition("Ahsoka",JSON.stringify(R.ATTAQUE),true,"Qwen 3B"))
	assert(e.proposition("Ahsoka",JSON.stringify(liaison),true,"Qwen 3B"))
	assert(e.gestes[1].contact and not e.gestes[2].contact)
	var jeu=Jeu.new()
	var c=Chef.new()
	root.add_child(jeu)
	jeu.add_child(c)
	c.jeu=jeu
	c.set_physics_process(true)
	c.menace=Combat.Cible.new()
	jeu.add_child(c.menace)
	c.menace.position=Vector3(0,0,6.)
	d.corps70=c
	var srv=e.get_parent().get_child(3)
	srv._physics_process(.016)
	var a=srv.alliee
	assert(a.programme and a.liaison.id==3)
	a.position=Vector3(0,0,1.3)
	a.rotation.y=0.
	a.aspect.temps=1.
	a.decision=0.
	for i in 24:
		a.jouer(c,.01)
		assert(a.geste<0. and a.liaison and a.impacts==0)
	assert(a.marche and a.aspect.engagement>.9)
	print("APPROCHE_OK • geste de liaison, aucun dégât en course")
	a.position=Vector3(0,0,1.3)
	a.rotation.y=0.
	a.decision=0.
	var tir=Node3D.new()
	jeu.add_child(tir)
	var droite="droite" in OS.get_cmdline_user_args()
	var rayon={"node":tir,"source":c.menace,"direction":Vector3.FORWARD,"left":8.,"returned":false}
	jeu.actions.shots.append(rayon)
	# Aucun crédit de parade pour un tir déjà renvoyé ou derrière un mur.
	tir.position=a.aspect.segment(1)[0]
	rayon.returned=true
	a.defendre(c)
	assert(not a.blocages and jeu.actions.shots.size()==1)
	rayon.returned=false
	jeu.mur=true
	a.defendre(c)
	assert(not a.blocages and jeu.actions.shots.size()==1)
	jeu.mur=false
	tir.position=Vector3(-.06 if droite else .06,1.14,8.)
	for i in 20:
		a.jouer(c,.01)
		if a.blocages>0:break
		assert(a.couvre and a.levee>0.)
		tir.position.z-=.38
		rayon.left-=.38
	assert(a.blocages==1 and jeu.rendus==1 and jeu.etincelles==1 and not jeu.actions.shots)
	assert(a.main_parade==int(droite))
	var pointe=a.aspect.segment(a.main_parade)[1]
	for i in 14:a.jouer(c,.01)
	assert(a.aspect.segment(a.main_parade)[1].distance_to(pointe)>.16)
	print("PARADE_OK • tir vers Alina, contact du côté ", "droit" if droite else "gauche", " et réaction du poignet")
	var distant=c.menace
	c.proche121=Combat.Cible.new()
	jeu.add_child(c.proche121)
	c.proche121.position=Vector3(0,0,2.4)
	a.attente_couverture=0.
	a.position=Vector3(0,0,1.3)
	a.decision=0.
	a.cadence=0.
	a.jouer(c,.01)
	assert(a.cible==c.proche121 and c.menace==distant and a.couvre)
	assert(not a.liaison and a.geste_appris.id==2 and a.geste>=0.)
	var dep=a.aspect.segment(0)[1]
	var mouvement=0.
	var ruban=false
	for i in 260:
		a.jouer(c,.01)
		mouvement+=dep.distance_to(a.aspect.segment(0)[1])
		if a.aspect.surface_duel and a.aspect.surface_duel.get_surface_count()==1:ruban=true
		dep=a.aspect.segment(0)[1]
		if a.impacts:break
	assert(a.impacts==1 and a.choc>0. and c.proche121.health==386. and distant.health==400.)
	assert(mouvement>.8 and ruban)
	for i in 200:
		a.jouer(c,.01)
		if a.geste_appris.get("id")==1:break
	assert(a.geste_appris.id==1 and e.gestes[1].impacts==1 and not e.gestes[2].impacts)
	print("GARDE_OK • cible proche couverte sans changer la cible d’Alina, enchaînement libre puis ancien")
	c.ami=true
	for i in 90:a.jouer(c,.01)
	assert(a.impacts==1)
	jeu.mur=true
	a.jouer(c,.01)
	assert(a.geste<0. and not a.liaison and a.aspect.traines.is_empty())
	jeu.mur=false
	c.ami=false
	c.proche121=null
	distant.position=Vector3(0,0,-1.)
	a.rotation.y=0.
	a.decision=0.
	a.jouer(c,.01)
	assert(absf(a.rotation.y)<=.101 and a.geste<0.)
	var t=a.aspect.temps
	jeu.frozen=true
	srv._physics_process(.02)
	assert(a.aspect.temps==t)
	c.pacifique=true
	srv._physics_process(.02)
	assert(not srv.alliee)
	print("SECURITE_OK • allié, mur, demi-tour borné, pause, mode pacifique")
	d.corps70=null
	jeu.queue_free()
	d.stop()
	quit()
