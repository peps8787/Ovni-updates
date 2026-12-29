extends SceneTree
func _initialize():run.call_deferred()

func run():
	await process_frame
	var args:=OS.get_cmdline_user_args()
	var version:="121g"
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre() and d.get_script().source_code.contains('CHRONOS   /   '+version+'"'))
	var secours=root.get_node("SecoursAtelier109k")
	var recherches=root.get_node("SecoursRecherche109g")
	var controle=root.get_node("SecoursAlina109")
	d.panneau.show()
	secours.actualiser()
	assert(secours.confirme(secours.VERSIONS[0]))
	assert(recherches.confirme(recherches.VERSIONS[0]))
	assert(not secours.bouton.visible and not recherches.bouton.visible)
	assert(not controle.controle().has("nom"))
	assert(not d.actif)
	if d.verrou:d.activer68(d.raison!=d.OFF)
	assert(d.verifier68())
	if not d.actif:d.bascule()
	assert(d.ouvert60() and is_instance_valid(d.atelier109))
	assert(not d.atelier109.IA.lignes().is_empty())
	for cle in d.atelier109.REV.PISTES:
		var revision=d.atelier109.REV.modele(cle)
		assert(not revision.is_empty() and d.atelier109.REV.compiler([revision.id])!=null)
	d.ouvrir114()
	assert(d.poste114.visible and d.poste114.tank.disabled and not paused)
	d.urgence()
	assert(not d.poste114.visible and not d.ouvert60())
	print("RELANCE_",version,"_OK")
	quit()
