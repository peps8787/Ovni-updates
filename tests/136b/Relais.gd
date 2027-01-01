extends SceneTree
# Aucun réseau. On remplace seulement le transport et on injecte la réponse du modèle.
class Relais extends "res://examen127/Examen.gd":
	var phase_test=-1
	func lancer(phase):
		phase_test=phase
		req=HTTPRequest.new()
		add_child(req)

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
	e.rng.seed=177
	for i in 35:await process_frame
	var s=Relais.new()
	root.add_child(s)
	s.set_process(false)
	s.diag=d
	s.a=d.atelier109
	s.g=e.s.g
	s.vue=e.s.vue
	s.repos130h=0
	assert(s.a.cle_i=="" and not s.g.pause and e.pret())
	s.pause()
	var avant=s.g.cartes.duplicate(true)
	assert(s.g.pause and s.attente()=="Création en pause")
	s.cycle()
	assert(not s.req)
	s.a.cle_i="profil temporaire"
	s.a.auto121i=true
	s.a.termux121h=true
	assert(s.attente(true)=="")
	s.cycle()
	assert(s.requete_ecole and s.phase_test==0 and s.req)
	var r=s.req
	s.pause()
	s.pause()
	s.cycle()
	assert(s.g.pause and r==s.req and s.etat_cartes()=="Création en pause")
	var charge=e.demande()
	s.contexte=JSON.parse_string(charge.messages[1].content)
	assert(s.contexte.compagnon134=="Ahsoka")
	var proposition=e.programmes.Ahsoka.code.duplicate()
	proposition.main="droite" if proposition.main!="droite" else "gauche"
	var reponse={"choices":[{"finish_reason":"stop","message":{"content":JSON.stringify(proposition)}}]}
	s.reponse(OK,200,[],JSON.stringify(reponse).to_utf8_buffer(),r,2)
	assert(e.programmes.Ahsoka.origine=="Qwen" and s.contexte.is_empty())
	assert(s.g.pause and s.g.cartes==avant and not s.req and not s.requete_ecole)
	print("RÉPONSE ",e.faits.back())
	s.prochain=0
	e.prochaine_idee=0.
	s.cycle()
	assert(s.req)
	s.a.auto121i=false
	s.cycle()
	assert(not s.req and not s.requete_ecole)
	s.a.cle_i=""
	s.a.termux121h=false
	s.queue_free()
	d.stop()
	print("RELAIS_OK")
	quit()
