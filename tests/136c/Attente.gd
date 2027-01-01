extends SceneTree
# Profil temporaire, sans connexion. Les objets HTTP sont locaux et ne sont jamais envoyés.
func _initialize():run.call_deferred()

func verifier(e,texte):
	var s=e.s
	var bandeau=e.etat_qwen()
	assert(s.occupe() and texte in bandeau,str(bandeau))
	assert(not "modèle occupé" in bandeau.to_lower())
	assert(not "identifiant_prive" in bandeau)
	assert(e.autorise() and e.code("Ahsoka") and s.g.pause)
	print("ATTENTE ",bandeau)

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
	var s=e.s
	var a=s.a
	assert(a.cle_i=="" and not s.g.pause)
	s.pause()
	a.cle_i="identifiant_prive"
	a.auto121i=true
	a.termux121h=true
	s.repos130h=0
	var r=HTTPRequest.new()
	root.add_child(r)
	assert(not s.occupe() and "disponible" in e.etat_qwen())
	a.actif=true
	verifier(e,"entraînement")
	a.actif=false
	a.demande_c=r
	verifier(e,"analyse directe")
	a.ticket_i={"id":"identifiant_prive"}
	verifier(e,"analyse de combat par le relais")
	a.demande_c=null
	verifier(e,"ticket d’analyse")
	a.ticket_i={}
	a.association_i=r
	verifier(e,"Association")
	a.association_i=null
	a.requete121i=r
	verifier(e,"avis tactique")
	a.requete121i=null
	d.charge75=true
	verifier(e,"chargement du modèle")
	d.charge75=false
	d.demande70=r
	verifier(e,"dialogue CHRONOS")
	d.requete_code70=true
	verifier(e,"demande de code")
	d.requete_code70=false
	d.demande70=null
	d.amorce72=r
	verifier(e,"préparation du dialogue")
	d.amorce72=null
	var duo=a.duo117
	duo.requete=r
	for action in ["creer117","lire","direct"]:
		duo.derniere_action=action
		verifier(e,"compagnons")
	duo.requete=null
	duo.carnet.etat.ticket="identifiant_prive"
	verifier(e,"série des compagnons")
	s.cycle()
	assert(not s.req and "série des compagnons" in s.etat)
	e.demande()
	verifier(e,"30 s au plus tôt")
	duo.carnet.etat.ticket=""
	assert(not s.occupe() and "30 s au plus tôt" in e.etat_qwen())
	e.maintenant+=31.
	assert("disponible" in e.etat_qwen())
	s.req=r
	s.requete_ecole=true
	s.association=a.cle_i
	s.reponse(OK,200,[],'{"status":"loading"}'.to_utf8_buffer(),r,1)
	assert("chargement en cours" in e.etat_qwen() and "reprise dans" in e.etat_qwen())
	print("DÉLAI ",e.etat_qwen())
	s.prochain=0
	a.cle_i=""
	a.auto121i=false
	a.termux121h=false
	assert("non associé" in e.etat_qwen() and s.g.pause)
	d.stop()
	print("ATTENTE_OK")
	quit()
