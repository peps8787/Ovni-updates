extends SceneTree
# Profil temporaire vierge. Relancer avec le même profil et -- reprise.
func _initialize():run.call_deferred()

func pas(e):
	e.reserve=0.
	e._process(.05)
	e.panneau.actualiser()

func bloque(e,motif):
	var tour=e.tour
	e.prochain=0.
	pas(e)
	assert(motif in e.panneau.etat.text,e.etat)
	assert(e.tour==tour and not e.pret() and not e.code("Ahsoka"))
	print("ARRÊT ",e.etat)

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	var s=root.get_node("ExamenLibre127")
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.set_process(false)
	e.rng.seed=177
	for i in 35:await process_frame
	var version_banc=OS.get_environment("VERSION_BANC")
	assert(d.bouton114.get_parent().get_child(0).text=="CHRONOS   /   "+(version_banc if version_banc in ["138","139","140"] else "137b"))
	for service in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(root.get_node(service).controle().is_empty())
	var a=s.a
	var duo=a.duo117
	if "reprise" in OS.get_cmdline_user_args():
		assert(s.g.pause and e.programmes.has("Ahsoka") and e.corps.jours>0)
		e._process(.05)
		assert(e.autorise() and e.tour==1 and s.g.pause)
		d.stop()
		print("REPRISE_OK")
		quit()
		return
	assert(not s.g.pause and not e.programmes)
	s.vue.suspendre.pressed.emit()
	assert(s.g.pause and s.attente()=="Création en pause")
	d.ouvrir109()
	duo.ouvrir()
	duo.activer(false)
	e._process(.05)
	e.acces.pressed.emit()
	bloque(e,"Activer l’atelier")
	assert("Activer l’atelier" in e.panneau.texte.text and not e.programmes)
	duo.activer(true)
	var cartes=s.g.cartes.duplicate(true)
	for i in 4:
		e.prochain=0.
		pas(e)
		if e.programmes.size()==3:break
	assert(e.programmes.size()==3 and e.autorise() and e.pret())
	assert(e.panneau.pause.text=="Suspendre auto" and "Alina locale" in e.panneau.titre.text)
	assert("Essais locaux actifs" in e.etat and "Termux" in e.etat)
	assert(s.g.pause and not s.req and s.attente(true)!=s.attente())
	s.vue.actualiser_etat()
	assert(s.vue.etat.text=="Création en pause" and s.vue.suspendre.text=="Reprendre")
	assert(s.vue.lancer131.disabled)
	s.demander130()
	assert(not s.demande130 and not s.req)
	e.maintenant=7.
	for i in 12:pas(e)
	assert(e.corps.jours==1 and e.corps.carnet.size()==1)
	assert(s.g.pause and s.g.cartes==cartes)
	print("APPRENTISSAGE_OK ",e.panneau.titre.text," ",e.corps.statut)
	e.panneau.pause.pressed.emit()
	bloque(e,"Reprendre auto")
	assert(e.panneau.pause.text=="Reprendre auto")
	e.panneau.pause.pressed.emit()
	duo.veille(true)
	bloque(e,"compagnons en veille")
	duo.veille(false)
	duo.initialise=false
	bloque(e,"non initialisé")
	duo.initialise=true
	duo.carnet.bloque=true
	duo.carnet.message="Écriture impossible"
	bloque(e,"Écriture impossible")
	duo.carnet.bloque=false
	a.memoire.recuperation=true
	bloque(e,"récupération")
	a.memoire.recuperation=false
	a.memoire.bloque=true
	bloque(e,"Mémoire d’Alina bloquée")
	a.memoire.bloque=false
	s.suspendu=true
	bloque(e,"Application en veille")
	s.suspendu=false
	d.prive79=true
	bloque(e,"Salon privé")
	d.prive79=false
	e.verrou=true
	bloque(e,"Carnet des programmes illisible")
	e.verrou=false
	var sonde=a.thermique
	a.thermique=func():return 2
	var tour=e.tour
	pas(e)
	assert("thermique" in e.etat and not e.pret() and e.tour==tour)
	a.thermique=sonde
	pas(e)
	assert(e.tour>tour and s.g.pause and e.code("Ahsoka"))
	e.sauver()
	d.stop()
	e._process(.05)
	assert(not e.autorise() and "CHRONOS désactivé" in e.etat)
	print("PAUSE_OK")
	quit()
