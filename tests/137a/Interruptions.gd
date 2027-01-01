extends SceneTree
# Tests sans serveur. Simule la réponse ou l'interruption d'un seul échange.
func _initialize():run.call_deferred()

func repondre(s,phase,resultat,http,contenu):
	var r=HTTPRequest.new()
	s.add_child(r)
	s.req=r
	s.requete_ecole=true
	s.association=s.a.cle_i
	s.reponse(resultat,http,[],contenu.to_utf8_buffer(),r,phase)
	assert(not s.req and not s.requete_ecole and s.association=="")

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
	assert(a.cle_i=="" and e.pret())
	s.pause()
	s.repos130h=0
	a.cle_i="profil isolé"
	a.auto121i=true
	var rappel=a.rappel121i
	for attente in [2,4,8,16,30,30,30]:
		a.termux121h=true
		repondre(s,0,HTTPRequest.RESULT_CONNECTION_ERROR,0,"")
		assert(not a.termux121h and rappel.time_left==attente)
		assert("18771" in e.etat_qwen() and "coupée" in e.etat_qwen())
		assert(a.rappel121i==rappel)
	a.termux121h=true
	repondre(s,1,OK,503,"{}")
	assert(not a.termux121h and "18770" in e.etat_qwen() and "503" in e.etat_qwen())
	assert(not rappel.is_stopped())
	a.termux121h=true
	repondre(s,3,HTTPRequest.RESULT_CANT_CONNECT,0,"")
	assert(not a.termux121h and "profil 18770" in e.etat_qwen() and not rappel.is_stopped())
	a.termux121h=true
	repondre(s,2,HTTPRequest.RESULT_TIMEOUT,0,"")
	assert(not a.termux121h and "programme 18770" in e.etat_qwen() and not rappel.is_stopped())
	a.termux121h=true
	repondre(s,0,OK,200,'{"etat":"pret"}')
	assert(not a.termux121h and rappel.is_stopped() and "non vérifiée" in a.etat_lien121i)
	a.termux121h=true
	repondre(s,0,OK,403,"")
	assert(not a.termux121h and rappel.is_stopped() and "403" in a.etat_lien121i)
	a.incident_relais137a(HTTPRequest.RESULT_TIMEOUT,0,true)
	assert("délai" in a.etat_lien121i and not rappel.is_stopped())
	a.sommeil121i(true)
	assert(rappel.is_stopped() and a.fond121i)
	a.sommeil121i(false)
	a.local121i()
	await process_frame
	assert(not a.auto121i and not a.association_i and rappel.is_stopped())
	a.incident_relais137a(HTTPRequest.RESULT_TIMEOUT,0,true)
	assert(rappel.is_stopped())
	a.auto121i=true
	a.incident_relais137a(HTTPRequest.RESULT_TIMEOUT,0,true)
	assert(not rappel.is_stopped())
	d.stop()
	assert(not d.actif and (not is_instance_valid(rappel) or rappel.is_stopped()))
	print("INTERRUPTIONS_OK")
	quit()
