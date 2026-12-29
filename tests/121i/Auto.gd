extends "res://Reconnexion.gd"
# Relais de production, clé éphémère. Le profil de test commence sans préférence 121h.
func connecter(d):
	d.bascule()
	var labo=d.atelier109
	for i in 200:
		await create_timer(.05).timeout
		if not labo.association_i and labo.rappel121i.is_stopped():break
	return labo

func go():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var a=d.atelier109
	assert(a.cle_i=="" and not a.auto121i and not a.association_i)
	a.duo117.activer(false)
	var code=OS.get_environment("ALINA_TEST")
	assert(a.code_valide_i(code))
	assert(a.memoire.ecrire(a.CLE_I,code))
	assert(not FileAccess.file_exists(a.PREF121H))
	d.stop()
	await process_frame
	if mode in ["annulation","guardian"]:
		d.bascule()
		a=d.atelier109
		for i in 80:
			if not a.rappel121i.is_stopped():break
			await create_timer(.05).timeout
		assert(a.essais121i==1 and not a.termux121h)
		if mode=="guardian":d.bloquer(d.OFF)
		else:d.urgence()
		await create_timer(2.4).timeout
		assert(not d.actif and not is_instance_valid(d.atelier109))
	else:
		a=await connecter(d)
		assert(not a.association_i and a.cle_i==code)
		assert(not a.parcours.actif and not a.duo117.carnet.etat.libre and not is_instance_valid(a.vue_s))
		assert(not code in a.donnees_tel() and not code in a.etat_relais121g)
		if mode=="refus":
			assert("403" in a.statut and a.essais121i==0 and not a.termux121h)
			assert(a.rappel121i.is_stopped() and a.duo117.attendre121h)
		else:
			assert(a.termux121h and d.pret71 and d.profil70==1 and not d.termux79,a.statut)
			assert("connecté" in d.acces109.text and a.source121i==mode)
			if mode=="121g":
				# Aucun clic sur le relais avant cette analyse.
				d.ouvrir109()
				await combat(a)
				a.reprendre_i(true)
				for i in 200:
					if a.memoire.d.journal:break
					await create_timer(.05).timeout
				assert(a.memoire.d.journal.size()==1 and a.memoire.d.journal[0].statut=="brouillon")
				assert(a.ticket_disque_i().is_empty())
			else:
				d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				d._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
				assert(not d.actif)
				d._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
				d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
				await process_frame
				a=d.atelier109
				await attendre(a)
				assert(a.termux121h and not a.parcours.actif)
				d.ouvrir109()
				a.afficher(16)
				a.bascule_lien121i()
				d.stop()
				a=await connecter(d)
				assert(not a.termux121h and not a.auto121i and a.cle_i==code)
				d.ouvrir109()
				a.afficher(16)
				a.bascule_lien121i()
				await process_frame
				await attendre(a)
				assert(a.termux121h)
				d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				d.urgence()
				d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
				assert(not d.actif and not d.atelier109)
		d.urgence()
	for i in 5:await process_frame
	print("TEST_OK ",mode)
	quit()
