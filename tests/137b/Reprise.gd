extends SceneTree
# Profil neuf. Vérifier la reprise hors ligne, sans publier de demande.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 35:await process_frame
	var s=e.s
	var a=s.a
	assert(a.cle_i=="" and e.autorise())
	s.set_process(false)
	var serie=preload("res://auto134/ProgrammeTermux.gd").new()
	var cle=Crypto.new().generate_random_bytes(16).hex_encode()
	a.cle_i=cle
	a.auto121i=true
	serie.ticket=Crypto.new().generate_random_bytes(16).hex_encode()
	serie.modele="Qwen 3B"
	serie.nom="Ahsoka"
	serie.recus=2
	serie.retenus=1
	e.suivant=4
	assert(serie.memoriser(a,e))
	var brut=FileAccess.get_file_as_string(e.FICHIER)
	assert(cle not in brut and "messages" not in brut)
	e.reprise_serie={}
	e.charger()
	assert(serie.verifier_reprise(a,e).id==serie.ticket)
	var copie=e.reprise_serie.duplicate()
	a.cle_i="autre association"
	assert(not serie.verifier_reprise(a,e))
	a.cle_i=cle
	a.auto121i=false
	assert(not serie.verifier_reprise(a,e))
	a.auto121i=true
	e.actif=false
	assert(not serie.verifier_reprise(a,e))
	e.actif=true
	for entree in [{"contenu":null},{"contenu":"{}"},{"contenu":copie.contenu+" ","sceau":copie.sceau}]:
		e.reprise_serie=entree
		assert(not serie.verifier_reprise(a,e))
	serie.reprendre(s,e)
	assert(not e.reprise_serie and not s.req and not s.serie.ticket)
	e.reprise_serie=copie
	e.suivant=0
	s.serie.reprendre(s,e)
	assert(s.serie.relecture and not s.serie.confirme and not s.serie.question)
	assert(s.serie.recus==2 and s.serie.retenus==1 and e.suivant==4)
	assert(s.serie.ticket==serie.ticket and s.serie.meme_lien(a))
	a.cle_i=""
	s.serie.cycle(s,e)
	e.charger()
	assert(not e.reprise_serie and not s.serie.ticket and not s.req)
	d.stop()
	print("REPRISE_SERIE_OK")
	quit()
