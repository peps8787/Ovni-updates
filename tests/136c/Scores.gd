extends SceneTree
# Profil temporaire vierge. Vérifie le maximum du banc tactique et les libellés.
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
	e.rng.seed=177
	e.set_process(false)
	for i in 35:await process_frame
	var s=root.get_node("ExamenLibre127")
	assert(not s.g.pause and not e.programmes)
	s.pause()
	d.ouvrir109()
	s.a.duo117.ouvrir()
	e._process(.05)
	e.acces.pressed.emit()
	var panneau=e.panneau
	var nom="Ahsoka"
	var base=e.programmes[nom].code.duplicate()
	var maxi_points=-INF
	# À pleine vie, sur les trois lignes droites, seules la vitesse et la
	# distance de déclenchement du sabre changent le nombre de pas du test.
	for vitesse in e.P.DOMAINE.vitesse:
		for distance in e.P.DOMAINE.distance:
			var variante=base.duplicate()
			variante.vitesse=vitesse
			variante.distance=distance
			var bilan=e.P.tester(variante,nom)
			if bilan.ok:maxi_points=maxf(maxi_points,bilan.points)
	assert(is_equal_approx(maxi_points,panneau.MAX_APPROCHES_AHSOKA))
	assert(e.resultats[nom].points==maxi_points)
	assert("premier programme" in e.faits[0])
	var autre=base.duplicate()
	autre.main="droite" if base.main!="droite" else "gauche"
	assert(not e.evaluer(nom,autre,"Alina locale"))
	assert("égalité 112.62 / 112.62 pts • v1 conservée" in e.faits.back())
	print(e.faits.back())
	assert(e.evaluer(nom,autre,"Qwen"))
	assert("112.62 → 112.62 pts • égalité" in e.faits.back())
	print(e.faits.back())
	assert(not e.evaluer(nom,base,"École • déplacement"))
	assert("v2 conservée" in e.faits.back())
	panneau.journal(true)
	assert("plafond du test d’approche" in panneau.titre.text)
	assert("v2" in panneau.titre.text and "112.62" in panneau.titre.text)
	assert("v2 conservée" in panneau.texte.text)
	print(panneau.titre.text)
	var lent=base.duplicate()
	lent.vitesse=4
	assert(not e.evaluer(nom,lent,"Qwen"))
	assert("contre 112.62 pts" in e.faits.back())
	assert(e.programmes[nom].version==2 and s.g.pause)
	panneau.choisir("B2")
	assert("plafond" not in panneau.titre.text)
	d.stop()
	print("SCORES_OK")
	quit()
