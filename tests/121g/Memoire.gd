extends SceneTree
func _initialize():go.call_deferred()
func go():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var a=d.atelier109
	d.ouvrir109()
	for i in 4:await process_frame
	var m=a.memoire
	var n=a.neurones120
	print("Mémoire ", m.alerte, " ",m.d.nombre," ",m.d.journal.size())
	assert(not m.bloque)
	if "init" in OS.get_cmdline_user_args():
		assert(d.lire84().is_empty())
		for i in a.CAT.COURS.size():
			assert(not "non enregistrée" in a.CAT.reviser(m))
		assert(m.d.lecons.size()==a.CAT.COURS.size())
		var avant=m.d.lecons.duplicate(true)
		m.bloque=true
		assert("non enregistrée" in a.CAT.reviser(m) and avant==m.d.lecons)
		m.bloque=false
		for i in 3:
			d.memoriser85("func portee%d():\n\treturn %d"%[i,i],"Déplacement des soldats","GDScript")
			assert(d.statut69.text.begins_with("Appris sur"),d.statut69.text)
		n.apprendre({"zone":"parvis","amis":20,"ennemis":7},"garde",false)
		n.lecon_rex121("cover",[],true)
		assert(n.sauver())
		var b=n.innovation
		b.commencer(22)
		n.pilote.percevoir(n,{"zone":"hall","pv":78,"energie":30,"groupe":3,"ennemis":4,"amis":3},3.,false,0.)
		b.proposer("hall","trajet","direct",["direct","deborder"],n.pilote,true,false)
		assert(b.idees.size()==1)
		a.afficher(21)
		a.avis121f(22,b.idees[0].id,true)
		assert(b.idees[0].avis=="retenue",a.statut)
		assert(a.liste.get_child(0).text.begins_with("Leçon"),a.liste.get_child(0).text)
		a.liste.get_child(0).pressed.emit()
		await process_frame
		var l=a.get_node("Lecon119")
		for i in 3:
			l.regler(i)
			for k in 45:
				l.robe._process(.05)
				l._process(.05)
		assert(l.sauvegarde121g.contains(" • enregistré"),l.sauvegarde121g)
		l.queue_free()
		await process_frame
		a.afficher(0)
		a.sauver121g()
		assert(a.statut.begins_with("Journal et réseau enregistrés."),a.statut)
	a.consulter121g()
	print("BILAN ",a.texte.text.left(380))
	assert(m.d.lecons.size()==a.CAT.COURS.size())
	assert(a.texte.text.contains("Impératrice") and a.texte.text.contains("Innovation retenue"))
	assert(d.lire84().size()==3 and n.observations==1 and n.cerveau.rex_progres==1)
	if "profil" in OS.get_cmdline_user_args():
		assert(m.d.nombre==20 and m.d.journal.size()==8 and m.d.reactions.size()==30)
		assert(a.texte.text.contains("4 acceptées et 4 brouillons"))
	d.urgence()
	print("MEMOIRE_OK")
	quit()
