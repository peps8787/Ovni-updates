extends SceneTree
# Scène de la 119 sans passer par le menu. Même configuration que Pont.gd.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	for k in ["temple_v9","test53","ztt","zpt4bis"]:set_meta(k,true)
	for k in ["visite92","dev5","global52","collecte118"]:set_meta(k,false)
	set_meta("operation","ztt")
	assert(change_scene_to_file("res://origine119/Test188.tscn")==OK)
	for i in 20:await physics_frame
	var jeu=current_scene
	assert(d.presence70() and jeu.guards.size()>0)
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	var a=d.atelier109
	var o=a.get("observation121i")
	for i in 180:await physics_frame
	assert(d.presence70() and a.neurones120.direct121e().evaluations>0)
	print("TEST188 ",jeu.guards.size()," soldats, ",jeu.manual.units.size()," en intérieur, ",a.neurones120.direct121e().evaluations," évaluations")
	if "121i" in OS.get_cmdline_user_args():
		assert(o and o.actif_en_jeu and o.source.get_ref()==jeu.actions and o.compte.echantillons>0)
		var session=o.session
		assert(session==d.corps70.observation109.journal_s.session)
		assert(o.scene=="Test188.tscn")
		var n=o.compte.echantillons
		paused=true
		for i in 5:await process_frame
		assert(not o.actif_en_jeu and n==o.compte.echantillons)
		paused=false
		for i in 15:await physics_frame
		assert(o.actif_en_jeu and n<o.compte.echantillons and session==o.session)
		print("OBSERVATION188 ",o.compte," fiches=",o.fiches.size())
		var suivis=a.parcours.profil.episodes.filter(func(e):return e.apprentissage)
		assert(not suivis.is_empty() and suivis.size()<=a.neurones120.direct121e().apprentissages)
		for e in suivis:
			assert(e.poids_avant!=e.poids_apres and e.avant.risques.has(e.action) and e.apres.risques.has(e.action))
		print("PARCOURS ",a.parcours.profil.episodes.size()," choix, ",a.parcours.profil.episodes.filter(func(e):return e.apprentissage).size()," suivis, ",a.neurones120.direct121e())
		var donnees=JSON.parse_string(a.donnees_tel())
		assert(donnees.cerveau121c.observation121i.compte.echantillons==o.compte.echantillons)
		# Deux conséquences dans la même image sur la copie jetable.
		# Vérifier le point de mesure sans compter ces cas dans les chiffres ci-dessus.
		var cerveau=a.neurones120
		cerveau.vider()
		var lot=[]
		for i in 2:
			var exemple=suivis.front().duplicate(true)
			exemple.id="test"+str(i)
			exemple.apprentissage=false
			exemple.resultat="inconnu"
			lot.append(exemple)
			a.parcours.liens.append(exemple)
			cerveau.programmer(exemple.s,exemple.action,i==1)
		assert(cerveau.en_attente.size()==2)
		cerveau.vider()
		assert(lot[0].apprentissage and lot[1].apprentissage)
		assert(lot[0].poids_apres==lot[1].poids_avant and lot[1].poids_apres==cerveau.empreinte121e())
		print("FILE_DIFFEREE_OK")
		jeu.manual.finished=true
		d.corps70.conclure107()
		assert(o.session=="" and not o.actif_en_jeu and o.generation>0)
		assert(a.memoire.d.nombre==1 and o.alerte=="")
	d.urgence()
	print("TEST188_OK")
	quit()
