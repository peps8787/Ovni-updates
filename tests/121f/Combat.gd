extends SceneTree

func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	assert(d.verifier68())
	if d.actif!=(mode!="OFF"):d.bascule()
	set_meta("choix_dev",false)
	assert(change_scene_to_file("res://ui/MainMenu.tscn")==OK)
	for i in 6:await process_frame
	var bouton=current_scene.find_child("Campagne118" if mode=="OFF" else mode,true,false)
	assert(bouton)
	bouton.pressed.emit()
	for i in 16:await physics_frame
	var jeu=current_scene
	assert(jeu and jeu.manual and jeu.manual.temple_v9 and not jeu.manual.visite92)
	if mode in ["Campagne118","OFF"]:
		assert(get_meta("collecte118") and get_meta("ia_campagne120")==d.actif)
	if mode=="OFF":
		assert(not d.presence70())
		print("OBSERVATION_OK")
		quit()
		return
	assert(d.presence70())
	var c=d.corps70
	var n=d.atelier109.neurones120
	assert(n and c.neurones120==n)
	if not jeu.actions.moving:jeu.actions.tick(.016,jeu.walker.position,Vector3.FORWARD,4)
	assert(jeu.actions.moving)
	var frames:=105
	if OS.get_cmdline_user_args().size()>1:frames=maxi(105,int(OS.get_cmdline_user_args()[1]))
	for i in frames+75:
		await physics_frame
		if c.effectif108==5 and i>=frames:break
	print(mode," en jeu ",c.global_position," ",c.action," ",c.plan108," ",c.effectif108," ",n.bilan())
	assert(n.pilote.comptes.has("Action") and n.pilote.comptes.has("Déplacement"))
	assert(c.effectif108>0 and n.pilote.comptes.has("Formation"))
	var x=n.direct121e()
	assert(x.evaluations>0 and x.consultations>=x.changements)
	assert(x.apprentissages>0 and n.cerveau.W1!=n.Poids.DONNEES.W1)
	d.prochain121e=0
	d.rafraichir121e(jeu.manual)
	assert(d.direct121e and d.direct121e.visible)
	print("HUD ",d.direct121e.text)
	assert("appris" in d.direct121e.text)
	var label=d.direct121e
	var largeur=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
	assert(largeur<=label.size.x,str(largeur))
	var obs=c.observation109
	var identifiant=obs.journal_s.session
	var a=d.atelier109
	obs.sauvegarder_s()
	var rapport=a.donnees_tel()
	var export_tel=JSON.parse_string(rapport)
	var preuve=export_tel.cerveau121c.direct121e
	var branch=export_tel.cerveau121c.innovation121f
	print("CREATION ",branch.comparaisons," ",branch.resultats_observes," ",branch.propositions.size())
	assert(branch.consultatif and branch.propositions.size()<=6)
	assert(preuve.poids_debut!=preuve.poids_actuels and preuve.derniers_apprentissages.size()>0)
	assert(preuve.comparaisons>0 and preuve.influences<=preuve.comparaisons)
	print("PREUVE ",preuve.evaluations," ",preuve.consultations," ",preuve.comparaisons," ",preuve.influences," ",preuve.apprentissages," ",preuve.derniers_apprentissages.back())
	var interrompue=export_tel.incidents.interruptions.filter(func(r):return r.session==identifiant)
	assert(interrompue.size()==1)
	assert(interrompue[0].bilan.partiel and interrompue[0].releve121e.direct121e.evaluations==x.evaluations)
	if mode=="Campagne118":
		d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		d._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		assert(paused and d.ouvert60() and d.pause_combat121e)
		d._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		assert(not paused and d.corps70==c and d.ouvert60())
		for i in 20:await physics_frame
		assert(obs.journal_s.session==identifiant and n.direct121e().evaluations>x.evaluations)
		d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		d.urgence()
		d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		assert(not d.ouvert60() and not paused)
		print("REPRISE_FOCUS_STOP_OK")
	if mode=="Test188":
		for i in 77:obs.noter("attaque" if i%2 else "trajet",c)
		var total=obs.journal_s.rang
		jeu.manual.finished=true
		c.conclure107()
		assert(obs.clos and a.memoire.d.nombre==1,a.memoire.alerte)
		var fini=JSON.parse_string(a.donnees_tel())
		assert(fini.incidents.interruptions.is_empty())
		assert(fini.incidents.retrouves==total and fini.incidents.manquants==0)
		assert(fini.incidents.combats[0].releve121e.direct121e.evaluations==x.evaluations)
		print("INCIDENTS_OK ",total)
		# Sur ce profil jetable, simuler un lot illisible sans toucher au dernier lot.
		var fichier=obs.journal_s.DOSSIER+identifiant+".lots"
		var contenu=FileAccess.get_file_as_string(fichier)
		var lignes=contenu.split("\n",false)
		assert(lignes.size()>=2)
		# Le premier lot peut être une sauvegarde intermédiaire sans incident.
		var ligne=0
		while ligne<lignes.size()-1 and obs.journal_s.ouvrir_ligne(lignes[ligne]).faits.is_empty():
			ligne+=1
		assert(ligne<lignes.size()-1)
		var nb=obs.journal_s.ouvrir_ligne(lignes[ligne]).faits.size()
		assert(nb>0)
		lignes[ligne]="lot tronqué"
		var flux=FileAccess.open(fichier,FileAccess.WRITE)
		flux.store_string("\n".join(lignes))
		flux.close()
		var recup=JSON.parse_string(a.donnees_tel()).incidents
		flux=FileAccess.open(fichier,FileAccess.WRITE)
		flux.store_string(contenu)
		flux.close()
		assert(recup.retrouves==total and recup.manquants==0)
		assert(recup.combats[0].faits.filter(func(e):return e.get("index_seul",false)).size()==nb)
		print("INDEX_OK ",nb)
	d.urgence()
	assert(not d.direct121e.visible)
	var lu=load("res://ovni/NeuronesAlina.gd").new()
	assert(lu.observations>=x.apprentissages and lu.consultations>=x.consultations)
	print("DIRECT_OK ",mode)
	quit()
