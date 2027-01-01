extends SceneTree
# Profil temporaire vierge. Le relais est simulé, aucun appel réseau.
const P=preload("res://auto134/Programme.gd")
const BLOCAGE={"si":"blocage","portee":8,"faire":"inverser"}
const SECOURS={"si":"renfort","portee":6,"faire":"secourir"}

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.set_process(false)
	e.rng.seed=177
	for i in 35:await process_frame
	var version_banc=OS.get_environment("VERSION_BANC")
	assert(d.bouton114.get_parent().get_child(0).text=="CHRONOS   /   "+(version_banc if version_banc in ["138","139","140"] else "137b"))
	assert(e.programmes.is_empty() and not e.verrou)
	d.ouvrir109()
	d.atelier109.duo117.ouvrir()
	e._process(.05)
	e.acces.pressed.emit()
	var panneau=e.panneau
	# Carnet sans tactiques, comme dans la 136c.
	var ancien=preload("res://auto134/Ecole.gd").new()
	ancien.charger()
	assert(not ancien.verrou and ancien.programmes.size()==3)
	for nom in P.NOMS:
		assert(not ancien.programmes[nom].code.has("tactiques"))
		assert(ancien.resultats[nom]==e.resultats[nom])
	ancien.free()
	for i in 6:
		var demande=e.demande()
		assert(JSON.parse_string(demande.messages[1].content).compagnon134==e.MISSION136[i])
		assert(demande.response_format.schema.properties.tactiques.maxItems==3)
	for nom in P.NOMS:
		var base=e.programmes[nom].code.duplicate(true)
		var proposition=base.duplicate()
		for invalide in [null,42,{},[{}],[BLOCAGE,BLOCAGE],[SECOURS,BLOCAGE,SECOURS,BLOCAGE],
				[{"si":"blocage","portee":8,"faire":"executer"}],
				[{"si":"reprise","portee":2.5,"faire":"reculer"}],
				[{"si":"reprise","portee":1,"faire":"secourir"}],
				[{"si":"renfort","portee":6,"faire":"secourir","extra":"autre"}]]:
			proposition.tactiques=invalide
			e.reponse(nom,JSON.stringify(proposition))
			assert(e.programmes[nom].version==1 and not P.valide(proposition))
		proposition.tactiques=[BLOCAGE]
		var note=e.resultats[nom].points
		e.reponse(nom,JSON.stringify(proposition))
		assert(e.programmes[nom].version==2 and e.programmes[nom].origine=="Qwen",e.faits.back())
		assert("blocage à 8 m" in e.faits.back() and e.resultats[nom].points==note)
		e.reponse(nom,JSON.stringify(base))
		assert("régression" in e.faits.back() and e.programmes[nom].version==2)
		# Laisser l'atelier composer par lui-même les autres consignes.
		for i in 20:
			var avant=e.resultats[nom]
			e.chercher(nom)
			assert(e.resultats[nom].points>=avant.points and not P.perte(avant.situations,e.resultats[nom].situations))
			if e.resultats[nom].situations.size()==6:break
		assert(e.resultats[nom].situations.size()==6,nom)
		var code=e.code(nom)
		var aide="couvrir" if nom=="Ahsoka" else "soigner"
		assert(P.agir(code,nom,100,10.,1.,true,8,.5)=="suivre")
		assert(P.agir(code,nom,30,1.,4.,false,0,.4)==aide)
		assert(P.agir(code,nom,100,1.,4.,true,4,0.)=="flanc")
		assert(P.agir(code,nom,100,1.,4.,true,6,0.)=="inverser")
		assert(P.agir(code,nom,100,1.,1.,false,0,.5,true)==("frapper" if nom=="Ahsoka" else "tirer"))
		assert(P.agir(code,nom,100,1.,1.,false,0,.5)==("inverser" if nom=="Ahsoka" else "reculer"))
		panneau.boutons[nom].pressed.emit()
		assert("Décisions simulées • 6/6" in panneau.texte.text)
		assert(panneau.etudes[1].visible and panneau.etudes[0].visible==(nom=="Ahsoka"))
		panneau.etudes[1].pressed.emit()
		assert(nom in panneau.titre.text and "changer de flanc" in panneau.texte.text)
		print(nom," • ",e.resultats[nom].points," • ",code.tactiques)
	# Le renfort doit également fonctionner avec un programme orienté vers la cible.
	var soutien=e.code("212").duplicate(true)
	soutien.soin=50
	soutien.tactiques=[SECOURS]
	assert(P.agir(soutien,"212",60,3.,6.,false,0,0.)=="soigner")
	assert(P.agir(soutien,"212",60,1.,6.,false,0,0.)=="soigner")
	assert(P.agir(soutien,"212",60,3.,6.,true,0,0.)=="flanc")
	e.sauver()
	var copie=preload("res://auto134/Ecole.gd").new()
	copie.charger()
	assert(not copie.verrou and copie.resultats==e.resultats)
	for nom in P.NOMS:
		assert(copie.programmes[nom].code==e.programmes[nom].code)
		assert(copie.programmes[nom].version==e.programmes[nom].version)
		e.reponse(nom,JSON.stringify(e.programmes[nom].code))
		assert("identique" in e.faits.back())
	copie.free()
	var avant=e.programmes.duplicate(true)
	panneau.pause.pressed.emit()
	for nom in P.NOMS:
		assert(not e.code(nom))
		e.reponse(nom,JSON.stringify(avant[nom].code))
	assert(e.programmes==avant)
	panneau.pause.pressed.emit()
	d.stop()
	assert(not e.autorise())
	print("INVENTIONS_OK")
	quit()
