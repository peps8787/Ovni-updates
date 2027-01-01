extends SceneTree
# Test facultatif avec le serveur du projet déjà lancé sur le port local 18770.
# Le serveur ne reçoit que des compteurs de test. Utiliser un profil vierge.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 35:await process_frame
	assert(e.autorise() and e.programmes.size()==3)
	e.set_process(false)
	e.suivant=1
	e.rng.seed=177
	var charge=e.demande()
	var ctx=JSON.parse_string(charge.messages[1].content)
	assert(ctx.creation137 and ctx.compagnon134=="Ahsoka")
	var http=HTTPRequest.new()
	root.add_child(http)
	http.timeout=150.
	var url="http://127.0.0.1:18770/v1/chat/completions"
	assert(http.request(url,["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(charge))==OK)
	var reponse=await http.request_completed
	http.queue_free()
	if reponse[1]!=200:
		print("QWEN_HTTP ",reponse[1])
		quit(1)
		return
	var choix=JSON.parse_string(reponse[3].get_string_from_utf8()).choices[0]
	if choix.finish_reason=="stop":e.reponse(ctx.compagnon134,choix.message.content,ctx.creation137)
	if not e.corps.proposition:
		print("QWEN_REFUS ",choix.finish_reason)
		quit(1)
		return
	var moteur=e.corps.moteur
	e.corps.avancer(e,"2027-01-01T10:00")
	var test=e.corps.essais.front()
	assert(test.programme.libre.origine=="Qwen" and e.corps.moteur==moteur)
	print("QWEN_ESSAI_OK ",test.touches,"/6 • admissible ",test.ok," • ",test.programme.libre.pistes.frappe.poses.size()," poses")
	e.corps.interrompre()
	d.stop()
	quit()
