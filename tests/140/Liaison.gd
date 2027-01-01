extends SceneTree
# Profil vide et code éphémère produits par liaison.py. Aucune saisie du joueur.
func _initialize():
	run.call_deferred()
	create_timer(660.).timeout.connect(func():quit(2))

func run():
	if OS.get_environment("TEST_DUO")!="1" or not FileAccess.file_exists(OS.get_environment("CLE_BANC")):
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
	var s=e.s
	var a=s.a
	var relance=OS.get_environment("RELANCE_BANC")
	if relance=="retour":
		assert(s.g.pause and s.serie.ticket and s.serie.relecture and s.serie.recus in [1,2])
		assert(e.suivant==1 and e.gestes.size()==s.serie.retenus and s.serie.nom=="Ahsoka")
		print("REPRISE_OK • ",s.serie.recus," déjà examinée(s)")
	else:
		assert(a.cle_i=="" and not s.g.pause and e.pret())
		s.pause()
	var avant=s.g.cartes.duplicate(true)
	var cle=FileAccess.get_file_as_string(OS.get_environment("CLE_BANC"))
	assert(a.code_valide_i(cle))
	# Reproduire le plafond de la v6 locale, y compris les six décisions.
	var code=e.code("Ahsoka").duplicate(true)
	code.merge({"vitesse":5,"distance":15,"soin":70,"rappel":8,"priorite":"couverture","approche":"directe"},true)
	code.tactiques=[{"si":"reprise","portee":2,"faire":"inverser"},{"si":"blocage","portee":8,"faire":"inverser"},{"si":"renfort","portee":2,"faire":"secourir"}]
	if relance!="retour":
		e.programmes.Ahsoka={"code":code,"version":6,"origine":"Invention locale"}
		e.resultats.Ahsoka=e.P.tester(code,"Ahsoka")
		e.sauver()
		assert(a.memoire.ecrire(a.CLE_I,cle))
		a.cle_i=cle
		a.configurer121h()
	else:
		assert(a.cle_i==cle and a.auto121i)
	assert(is_equal_approx(e.resultats.Ahsoka.points,112.62) and e.resultats.Ahsoka.situations.size()==6)
	var attendu="Qwen 3B" if OS.get_environment("TAILLE_BANC")=="3b" else "Qwen 1,5B"
	var fin=Time.get_ticks_msec()+655000
	var dernier=""
	var reprise=relance!=""
	while Time.get_ticks_msec()<fin:
		await process_frame
		if not is_instance_valid(s.a):continue
		if dernier!=e.etat_qwen():
			dernier=e.etat_qwen()
			print("ÉCOLE ",Time.get_ticks_msec()," ms • ",dernier)
		if relance=="couper" and s.serie.ticket and s.serie.recus in [1,2]:
			assert(not e.pending and e.reprise_serie and s.serie.modele==attendu)
			var signaler=FileAccess.open(OS.get_environment("BALISE_BANC"),FileAccess.WRITE)
			signaler.store_string("prêt")
			signaler.close()
			return
		if not reprise and s.serie.confirme and s.serie.ticket:
			assert(s.serie.nom=="Ahsoka" and s.serie.recus==0)
			assert(s.serie.modele==attendu)
			if OS.get_environment("STOP_BANC")=="1" or OS.get_environment("SUSPENDRE_BANC")=="1":
				var stop=OS.get_environment("STOP_BANC")=="1"
				if stop:d.urgence()
				else:e.basculer()
				await create_timer(.65).timeout
				assert(d.actif!=stop and not s.serie.ticket and not e.gestes and not s.req)
				assert(not JSON.parse_string(FileAccess.get_file_as_string(e.FICHIER)).serie)
				print("STOP_OK" if stop else "SUSPENDRE_OK")
				print("LIAISON_OK")
				quit()
				return
			var ticket=s.serie.ticket
			d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			d._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			s._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			assert(not d.actif)
			await create_timer(2.5).timeout
			assert(s.serie.ticket==ticket and e.programmes.Ahsoka.version==6)
			d._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
			s._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			reprise=true
			print("RETOUR • même série en attente")
		if e.suivant>0 and s.serie.ticket=="":break
	print("FIN ",s.etat)
	for fait in e.faits:
		if "Qwen" in fait or "Termux" in fait:print(fait)
	assert(reprise and s.a.termux121h and s.a.cle_i==cle and s.g.pause and s.g.cartes==avant and d.verifier68())
	assert(e.suivant==1 and s.serie.recus==3 and s.etat=="Essai des compagnons terminé")
	assert(not e.reprise_serie and s.serie.retenus==e.gestes.size())
	var attendu140=["Qwen 32B","Qwen 3B • quota atteint • reprise à 00 h 00 UTC","Qwen 3B • quota atteint • reprise à 00 h 00 UTC"]
	assert(e.bilan140==attendu140)
	if not e.gestes:
		print("Aucun geste accepté dans cette série")
		quit(1)
		return
	var v=e.programmes.Ahsoka.duplicate(true)
	assert(v.version>6 and v.origine==e.gestes.back().modele+" • geste %d"%e.gestes.size() and e.gestes.size()>0 and v.code==code)
	assert(e.resultats.Ahsoka.situations.size()==6 and e.resultats.Ahsoka.points>=112.62)
	var gestes=e.gestes.duplicate(true)
	e.gestes.clear()
	e.programmes.clear()
	e.bilan140=[]
	e.charger()
	assert(e.bilan140==attendu140)
	assert(not e.verrou and e.programmes.Ahsoka.version==v.version and e.programmes.Ahsoka.origine==v.origine and e.code("Ahsoka")==v.code)
	assert(e.gestes==gestes and e.gestes.front().modele=="Qwen 32B" and not e.reprise_serie)
	print("PROGRAMME RECHARGÉ v",v.version," • gestes ",e.gestes.size())
	for g in e.gestes:print(e.Geste.source(g))
	d.ouvrir109()
	s.a.duo117.ouvrir()
	e.menu()
	e.ouvrir()
	var p=e.panneau
	p.bouton_gestes.pressed.emit()
	assert(p.page=="Gestes" and "flexion" in p.texte.text)
	p._process(.30)
	assert("Qwen" in p.mesure.text and "Geste " in p.texte.text)
	if FileAccess.file_exists("res://auto134/PartitionLibre.gd"):
		for g in e.gestes:assert(g.poses.has("rythme")==(attendu=="Qwen 3B"))
		assert(("création libre" in p.mesure.text)==(attendu=="Qwen 3B"))
	assert(p.outils_gestes.get_child(4).text=="Copier 32B")
	assert("quota atteint" in p.texte.text and "00 h 00 UTC" in p.texte.text)
	print("APERÇU ",p.mesure.text)
	d.stop()
	print("LIAISON_OK")
	quit()
