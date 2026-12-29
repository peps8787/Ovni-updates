extends SceneTree
# Uniquement dans une copie jetable avec un relais de test isolé.
func _initialize():go.call_deferred()
func attendre(a):
	for i in 100:
		if not a.association_i:return
		await create_timer(.065).timeout
	assert(false,"pas de réponse")
func go():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var a=d.atelier109
	d.ouvrir109()
	for i in 3:await process_frame
	a.afficher(16)
	var duo=a.duo117
	var precedent=a.cle_i
	var mode=OS.get_cmdline_user_args()[0]
	if mode=="ok":
		a.saisie_i.text="123456789012"
		a.tester121g(true)
		await attendre(a)
		print("Association ",a.statut)
		assert(a.cle_i!="" and duo.carnet.etat.libre and not duo.ancien_relais)
		for i in 180:
			if duo.carnet.etat.versions.size()==3 and duo.carnet.etat.ticket=="":break
			await create_timer(.1).timeout
		print("Compagnons ",duo.statut," ",duo.carnet.etat.versions.size())
		assert(duo.carnet.etat.versions.size()==3)
		duo.activer(false)
		a.saisie_i.text="123456789013"
		a.associer_i()
		await attendre(a)
		assert("403" in a.statut and a.cle_i=="123456789012" and a.lire_i(a.CLE_I,12)==a.cle_i)
		a.tester121g(false)
		await attendre(a)
		assert("vérifié" in a.statut)
		a.ouvrir_t()
		var b=a.vue_s
		for i in 70:
			if b.donnees.file.is_empty():break
			await create_timer(.1).timeout
		print("B2 ", b.etat.text, " ",b.donnees.fiches.size())
		assert(b.donnees.file.is_empty() and b.donnees.fiches.size()==2)
		a.afficher(16)
		a.tester121g(false)
		d.urgence()
		await process_frame
		assert(not d.ouvert60())
	elif mode=="reprise":
		assert(a.cle_i=="123456789012" and duo.carnet.etat.versions.size()==3)
		a.tester121g(false)
		await attendre(a)
		assert("vérifié" in a.statut)
		a.ouvrir_t()
		assert(a.vue_s.donnees.fiches.size()==2)
		a.afficher(16)
		a.desactiver_i()
		assert(a.cle_i.is_empty() and not FileAccess.file_exists(a.CLE_I))
	else:
		a.saisie_i.text="123456789012"
		a.tester121g(true)
		await attendre(a)
		print("Diagnostic ",a.statut)
		assert(not duo.carnet.etat.libre)
		if mode=="ancien":assert(duo.ancien_relais and "Ancien relais" in a.statut)
		if mode=="invalide":assert(a.cle_i==precedent and "non vérifiée" in a.statut)
		if mode=="eteint":assert(a.cle_i==precedent and "18771 inaccessible" in a.statut)
	print("RELAIS_OK ",mode)
	quit()
