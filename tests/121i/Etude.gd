extends SceneTree
# Profil jetable du banc uniquement. Deux processus pour le contrôle de rétention.
func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	d.ouvrir109()
	var a=d.atelier109
	assert(a and not a.parcours.actif)
	var p=a.parcours
	var k="b2"
	var note="func essai(): assert(false)"
	var fiches=[{"mission":0,"mesure":{"reussi":false,"trajet":0,"tirs":0}}]
	if "init" in OS.get_cmdline_user_args():
		a.afficher(24)
		assert(not p.ordre())
		p.robot(fiches)
		p.robot(fiches)
		assert(p.ordre()==[k] and p.profil.questions[k].exemples.size()==1)
		assert(p.modifier(k,"différée"))
		a.changer121i(k,true)
		var champ
		for c in a.fiche_code.get_children():
			if c is TextEdit:champ=c
		assert(champ)
		champ.text="password test"
		a.actions.get_child(0).emit_signal("pressed")
		assert(p.profil.questions[k].etat=="différée")
		champ.text=note
		a.fiche_code.get_child(-1).select(2)
		a.actions.get_child(0).emit_signal("pressed")
		assert(p.profil.questions[k].regle==2 and not p.profil.questions[k].essais)
		assert(p.tester(k,0) and not p.tester(k,0))
		assert(p.profil.questions[k].suivante==2)
		assert(p.modifier(k,"enseignée",note,2,3))
		assert(p.tester(k,0) and p.tester(k,1) and not p.tester(k,2))
		assert(p.profil.questions[k].essais.back().apres.bons==5)
		assert(not note in a.donnees_tel())
		a.inclure121i=true
		assert(note in a.donnees_tel())
		a.inclure121i=false
		p.difficultes({"id":4,"ms":50000,"compte":{"trajet":2,"tir_bloque":4}})
		for i in 2:
			p.commencer("S"+str(i),i+1)
			p.finir(null,{"victoire":i==1,"ms":60000,"pv":70,"fps":15,"pertes":1,"phys_us":8500,"compte":{}})
			a.afficher(23)
		assert("écart" in a.texte.text)
	else:
		assert(p.chargees.get("Q-b2")==2 and p.profil.questions[k].texte==note)
		a.changer121i(k)
		assert(p.tester(k,2) and not p.tester(k,2))
		assert(p.profil.questions[k].essais.back().apres.bons==6)
		fiches.append(fiches.front())
		p.robot(fiches)
		p.robot(fiches)
		assert(p.profil.questions[k].retrouvees==1)
		assert(p.modifier(k,"enseignée","A",0,0) and p.tester(k,0))
		assert("régression" in p.profil.questions[k].essais.back().verdict)
		assert(p.modifier(k,"enseignée","A bis",1,0) and p.tester(k,0))
		assert(p.profil.questions[k].essais.back().verdict=="stable")
		assert(p.modifier(k,"retirée"))
		for i in 2:assert(not p.lire(p.DISQUE+str(i)+".json").questions[k].has("texte"))
		a.afficher(23)
		assert("combat 2" in a.texte.text)
		a.agir("export")
		var local=JSON.parse_string(FileAccess.get_file_as_string(a.memoire.EXPORT)).cerveau121c
		var tel=JSON.parse_string(a.donnees_tel()).cerveau121c
		for nom in ["lecons121i","consequences121i","reflexion121i"]:
			assert(JSON.stringify(local[nom])==JSON.stringify(tel[nom]))
		assert(not note in JSON.stringify(local))
	d.urgence()
	print("ETUDE_OK")
	quit()
