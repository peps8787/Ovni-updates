extends SceneTree
# Toujours utiliser une copie du laboratoire et un HOME jetable.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	var d=root.get_node("DiagnosticTemple47")
	var g=root.get_node("SecoursAtelier109k")
	d.panneau.show()
	g.actualiser()
	if mode=="ok":
		assert(d.integre() and not g.bouton.visible)
		if d.verrou:
			if d.raison!=d.OFF:
				assert(g.info.text.contains("conforme"))
				d.retablir68.pressed.emit()
			else:d.securite.pressed.emit()
		assert(d.verifier68() and not d.actif)
		d.commande62.pressed.emit()
		assert(d.ouvert60() and is_instance_valid(d.atelier109))
		var a=d.atelier109
		a.ouvrir()
		var base=a.memoire.d
		var ancien=base.combats
		base.combats=[{"id":7,"victoire":false,"erreurs":{"defense":{}}},{"id":8,"victoire":true,"erreurs":{}}]
		a.afficher(15)
		var choix=a.fiche_code.get_child(0)
		assert(choix is OptionButton and choix.item_count==2)
		choix.item_selected.emit(1)
		assert(a.actions.get_child(0).text=="Analyser le combat 7" and a.contexte_combat(7).combats.back().id==7)
		base.combats=ancien
		d.urgence()
		print("GUARDIAN_CHRONOS_SELECTION_OK")
	elif mode=="actif":
		if d.verrou:d.activer68(d.raison!=d.OFF)
		d.bascule()
		assert(d.ouvert60())
		var f=FileAccess.open(g.REP+g.NOM,FileAccess.READ_WRITE)
		f.seek_end()
		f.store_string("\n# test\n")
		f.close()
		g.actualiser()
		assert(not g.bouton.visible and g.info.text.contains("STOP") and not g.copier())
		d.urgence()
		print("STOP_OK")
	else:
		assert(not d.integre() and not d.actif)
		d.activer68(d.raison!=d.OFF)
		assert(d.verrou and not d.actif)
		g.actualiser()
		var cible=g.REP+g.NOM
		var avant=g.empreinte(cible)
		if mode=="refus":
			assert(not g.bouton.visible and not g.copier() and g.empreinte(cible)==avant)
			print("REFUS_OK ",g.info.text)
		elif mode=="change":
			assert(g.bouton.visible)
			var f=FileAccess.open(cible,FileAccess.WRITE)
			f.store_string("# modification après ouverture\n")
			f.close()
			var modifie=g.empreinte(cible)
			g.bouton.pressed.emit()
			assert(not g.termine and g.empreinte(cible)==modifie and modifie!=avant)
			print("CHANGEMENT_OK")
		else:
			assert(g.bouton.is_visible_in_tree() and g.attendu.version==mode)
			var attendu=g.attendu.apres
			var cle=g.empreinte(d.KEY)
			var verrou=g.empreinte(d.LOCK)
			g.bouton.pressed.emit()
			assert(g.termine and not g.bouton.visible and g.empreinte(cible)==attendu)
			assert(d.integre() and d.verrou and not d.actif and not g.copier())
			assert(g.empreinte(d.KEY)==cle and g.empreinte(d.LOCK)==verrou)
			if avant!="":
				var sauve=false
				for nom in DirAccess.get_directories_at(g.MODULES):
					if nom.begins_with("secours109k-") and g.empreinte(g.MODULES+nom+"/"+g.NOM+".bak")==avant:sauve=true
				assert(sauve)
			print("RESTAURATION_OK ",mode)
	await process_frame
	quit()
