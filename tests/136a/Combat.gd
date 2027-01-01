extends SceneTree
# Profil temporaire. Scènes et service réels, horloge et FPS injectés.
class Mesure extends "res://auto134/EssaisCombat.gd":
	var cadence=15
	func pas(e,_fps):
		return super.pas(e,cadence)

func pas(e,t,fps,dt=.05):
	e.terrain.cadence=fps
	e.reserve=0.
	e.maintenant=t-dt
	e._process(dt)

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	for i in 30:await process_frame
	assert(e.programmes.size()==3)
	set_meta("choix_dev",false)
	change_scene_to_file("res://ui/MainMenu.tscn")
	for i in 6:await process_frame
	current_scene.find_child(mode,true,false).pressed.emit()
	for i in 18:await physics_frame
	var j=current_scene
	var c=d.corps70
	assert(c and c.jeu==j)
	if not j.actions.moving:j.actions.tick(.016,j.walker.position,Vector3.FORWARD,4)
	c.demander("Libre")
	for i in 10:await physics_frame
	var a=j.get_node("Ahsoka")
	assert(e.en_combat() and a.programme and not e.s.a.hors_combat.call())
	var labo=e.s.a
	var sonde=labo.thermique
	var autres=[e.programmes.B2.duplicate(true),e.programmes["212"].duplicate(true)]
	var disque=FileAccess.get_sha256(e.FICHIER)
	var tour=e.tour
	var jours=e.corps.jours
	var t=Mesure.new()
	e.terrain=t
	var v=e.programmes.Ahsoka
	v.code.vitesse=4
	v.code.distance=15
	e.resultats.Ahsoka=e.P.tester(v.code,"Ahsoka")
	assert(e.resultats.Ahsoka.ok)
	pas(e,10.,15)
	pas(e,12.,15)
	assert(not t.candidat)
	pas(e,13.,15)
	assert(t.candidat and t.tests==0 and t.prochain==43.)
	a.geste=.45
	pas(e,13.3,15)
	assert(t.tests==0 and t.candidat)
	a.geste=-1.
	pas(e,14.,15)
	assert(t.tests==1 and t.retenus==1 and e.programmes.Ahsoka.code.vitesse==5)
	e.get_parent().get_child(3)._physics_process(1./60.)
	assert(a.programme==e.programmes.Ahsoka.code)
	pas(e,42.9,15)
	assert(not t.candidat)
	pas(e,43.,9)
	pas(e,44.,15)
	assert(not t.candidat and t.tests==1)
	pas(e,46.,30,.15)
	assert(not t.candidat and t.fluide>=48.)
	labo.thermique=func():return 2
	pas(e,49.,30)
	assert(not t.candidat and "thermique" in e.etat)
	labo.thermique=sonde
	# Deux départs lointains ratés et une touche proche. Pas d'impact simulé en jeu.
	var cible=Node3D.new()
	j.add_child(cible)
	a.cible=cible
	# Une interruption avant la fin de la fenêtre n'est pas un raté.
	a.geste=.05
	t.observer(a)
	a.geste=-1.
	t.observer(a)
	assert(t.frappes.is_empty())
	for d0 in [1.46,1.47]:
		cible.global_position=a.global_position+Vector3.RIGHT*d0
		a.geste=.05
		a.touche=false
		t.observer(a)
		a.geste=.71
		t.observer(a)
	assert(t.frappes.size()==2 and not t.departage(14))
	cible.global_position=a.global_position+Vector3.RIGHT*1.3
	a.geste=.05
	t.observer(a)
	a.touche=true
	a.impacts+=1
	a.geste=.38
	t.observer(a)
	a.geste=-1.
	t.observer(a)
	assert(t.frappes.size()==3 and not t.departage(12))
	cible.queue_free()
	assert(t.departage(14))
	a.geste=-1.
	pas(e,55.,30)
	assert(t.candidat.distance==14 and t.prochain==70.)
	pas(e,55.3,30)
	assert(t.tests==2 and t.retenus==2 and e.programmes.Ahsoka.code.distance==14)
	assert(e.tour==tour and e.corps.jours==jours and not e.corps.banc and not e.pret())
	assert(autres==[e.programmes.B2,e.programmes["212"]])
	assert(FileAccess.get_sha256(e.FICHIER)==disque and e.pending)
	pas(e,70.,30)
	assert(t.candidat)
	e.actif=false
	pas(e,71.,30)
	assert(not t.candidat and t.tests==2)
	e.actif=true
	e.sauver()
	var copie=load("res://auto134/Ecole.gd").new()
	copie.charger()
	assert(not copie.verrou and copie.programmes.Ahsoka.code.distance==14)
	copie.free()
	d.stop()
	assert(not e.autorise())
	print("COMBAT_136A_OK ",mode)
	quit()
