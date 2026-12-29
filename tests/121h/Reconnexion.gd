extends SceneTree
# Profil isolé, modèle de test et vrai relais local. Ne pas utiliser sur le téléphone.
func _initialize():go.call_deferred()

func attendre(a):
	for i in 200:
		if not a.association_i:return
		await create_timer(.05).timeout
	assert(false,"contrôle non terminé")

func combat(a):
	var f={"type":"defense","ms":10,"zone":"Temple","action":"assaut","pv":90,"energie":30,"amis":1,"ennemis":2,"groupe":1,"details":{}}
	var b={"victoire":false,"pv":0,"minimum":0,"pertes":1,"choix":1,"ms":100,"faits":[f],"compte":{"defense":1},"erreurs":{"defense":f},"fps":60,"mesures":1,"phys_us":1,"mio":1,"max_groupe":1}
	assert(a.memoire.ajouter(b))
	assert(a.memoire.d.journal.is_empty())
	a.chercher_c(1)
	assert(a.demande_c and a.ticket_disque_i().has("id"))
	await create_timer(.22).timeout
	a.annuler_c(true)
	assert(not a.demande_c and not a.ticket_disque_i().is_empty())

func go():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var a=d.atelier109
	var duo=a.duo117
	d.ouvrir109()
	for i in 3:await process_frame
	a.afficher(16)
	var code=OS.get_environment("ALINA_TEST")
	assert(a.code_valide_i(code))
	if mode in ["ancien","complet"]:
		duo.activer(false)
		a.saisie_i.text=code
		a.associer_i()
		await attendre(a)
		assert(a.cle_i==code and not duo.carnet.etat.libre)
		if a.has_method("lien121i"):
			assert(d.profil70==1 and a.termux121h and not a.parcours.actif)
		else:
			assert(d.profil70==0 and not a.termux121h)
		await combat(a)
		var attente=a.ticket_disque_i().id
		if mode=="ancien":
			# La 121g décalait la série de 30 min après un refus du relais.
			duo.activer(true)
			duo.carnet.etat.serie=2
			duo.carnet.etat.prochain=int(Time.get_unix_time_from_system())+1800
			assert(duo.carnet.sauver())
		var b2={"pieces":{},"fiches":[],"actives":[-1,-1,-1],"journal":[],"file":[[0,-1],[1,-1]],"auto":false}
		assert(a.B2J121H.sauver(a.memoire,b2))
		a.afficher(16)
		a.tester121g(true)
		await attendre(a)
		print("RELAIS ",mode," ",a.etat_relais121g)
		assert(d.pret71 and d.manuel75 and d.profil70==1 and d.chat75==null and not d.termux79)
		assert(a.termux121h and duo.carnet.etat.libre and duo.direct121h==(mode=="ancien"))
		assert(a.ticket_i.get("id")==attente or a.ticket_disque_i().is_empty())
		for i in 280:
			if is_instance_valid(a.vue_s) and a.vue_s.donnees.file.is_empty() and duo.carnet.etat.versions.size()==3 and not duo.requete and duo.carnet.etat.ticket=="":break
			await create_timer(.1).timeout
		print("TICKET ",a.statut," journal ",a.memoire.d.journal.size()," COMPAGNONS ",duo.carnet.etat.versions.size()," ",duo.statut)
		assert(a.ticket_disque_i().is_empty() and a.memoire.d.journal.size()==1)
		assert(a.memoire.d.journal[0].statut=="brouillon")
		assert(is_instance_valid(a.vue_s))
		print("B2 ",a.vue_s.etat.text)
		assert(a.vue_s.donnees.auto and a.vue_s.donnees.fiches.size()==2 and a.vue_s.donnees.file.is_empty())
		assert(duo.carnet.etat.versions.size()==3)
		a.afficher(16)
		a.saisie_i.text="0".repeat(12)
		a.tester121g(true)
		await attendre(a)
		assert("403" in a.statut and a.cle_i==code and a.lire_i(a.CLE_I,12)==code)
		if a.has_method("lien121i"):
			assert(a.rappel121i.is_stopped())
			a.tester121g(false)
			await attendre(a)
			assert(a.termux121h)
		a.fermer()
		d.ouvrir69()
		assert(d.profil70==1 and not d.chat75)
		d.parler69("Peux-tu expliquer la gravité sur la Lune en une phrase ?")
		for i in 60:
			if not d.demande70:break
			await create_timer(.1).timeout
		print("DIALOGUE ",d.messages69.back().left(54))
		assert("gravité de test" in d.messages69.back())
		d.changer70(2)
		d.parler69("Écris une fonction GDScript nommée triple qui multiplie un entier par trois")
		for i in 120:
			if not d.demande70:break
			await create_timer(.1).timeout
		print("CODE ",d.messages69.back().left(74))
		assert("triple" in d.messages69.back() and not d.demande70)
		d.fermer69(false)
		d.atelier77(false)
		var studio=d.studio77
		assert(studio.online.button_pressed)
		studio.submit("palais bleu")
		for i in 60:
			if studio.jobs.size() and studio.jobs.back().step>0:break
			await create_timer(.1).timeout
		assert("Termux" in studio.jobs.back().note and studio.jobs.back().direct)
		print("STUDIO ",studio.jobs.back().note)
		studio.pause_queue()
		studio.close()
		duo.activer(false)
	elif mode=="reprise":
		await attendre(a)
		assert(a.cle_i==code and a.termux121h and d.pret71 and not duo.carnet.etat.libre)
		assert(a.memoire.d.journal.size()==1 and duo.carnet.etat.versions.size()==3)
		a.desactiver_i()
		assert(a.cle_i=="" and not a.termux121h and not FileAccess.file_exists(a.PREF121H))
	elif mode=="desactive":
		assert(a.cle_i=="" and not a.association_i and not a.termux121h and not duo.carnet.etat.libre)
	else:
		duo.activer(false)
		if mode=="chaud":a.thermique=func():return 2
		if mode=="sans":d.choix71=true
		a.saisie_i.text=code
		a.tester121g(true)
		if mode=="stop":
			d.urgence()
			await create_timer(.3).timeout
			assert(not d.ouvert60() and not FileAccess.file_exists("user://alina-termux121h.txt"))
			print("TEST_OK stop")
			quit()
			return
		await attendre(a)
		print("CONTRÔLE ",mode," ",a.statut)
		assert(not a.termux121h and not duo.carnet.etat.libre and not is_instance_valid(a.vue_s))
		if mode=="sans":assert("Sans modèle" in a.statut)
		if mode=="chaud":assert("refroidissement" in a.statut)
		if mode=="faux":assert(a.cle_i=="" and "non vérifiée" in a.statut)
		if mode=="eteint":assert("18771 inaccessible" in a.statut)
		if mode=="modele":assert("18770 indisponible" in a.statut and a.cle_i==code)
		if mode=="charge":assert("chargement" in a.statut)
	d.urgence()
	for i in 6:await process_frame
	print("TEST_OK ",mode)
	quit()
