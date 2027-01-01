extends SceneTree
func _initialize():run.call_deferred()
func run():
	var e=load("res://auto134/Ecole.gd").new()
	root.add_child(e)
	e.set_process(false)
	e.set_physics_process(false)
	e.s={"diag":self}
	for i in 12:
		var q=e.demande()
		var cible=JSON.parse_string(q.messages[1].content).compagnon134
		assert(cible==["Ahsoka","Ahsoka","B2","Ahsoka","Ahsoka","212"][i%6])
		assert(e.prochaine_idee==30.)
	e.rng.seed=177
	for n in e.P.NOMS:e.chercher(n)
	for jour in 5:
		var date="2027-01-01T10:0"+str(jour)
		for i in 15:
			e.corps.avancer(e,date)
			if e.corps.essais:
				var item=e.corps.essais[-1]
				print(item.touches," ",item.points," ",item.ok)
			await process_frame
		print(e.corps.statut," ",e.corps.carnet[0])
		assert(e.corps.jours==jour+1)
		var nouveau=load("res://ahsoka135/EcoleCorps.gd").new()
		nouveau.charger()
		assert(nouveau.moteur.source()==e.corps.moteur.source() and nouveau.dernier==date)
	print("JOURS_OK")
	quit()
func verifier68():return true
