extends SceneTree
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	for i in 20:await process_frame
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	var s=root.get_node("ExamenLibre127")
	print("AUTO ",e.etat," ",e.programmes.keys()," ",s.a.hors_combat.call()," ",e.autorise())
	assert(e.programmes.size()==3 and e.autorise())
	for i in 3:
		var charge=e.demande()
		var nom=JSON.parse_string(charge.messages[1].content).compagnon134
		var requete=HTTPRequest.new()
		root.add_child(requete)
		var err=requete.request("http://127.0.0.1:18770/v1/chat/completions",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(charge))
		assert(err==OK)
		var r=await requete.request_completed
		var txt=r[3].get_string_from_utf8()
		print("RETOUR ",r[1]," ",txt.left(700))
		assert(r[1]==200)
		var data=JSON.parse_string(txt)
		var brut=data.choices[0].message.content
		e.reponse(nom,brut)
		print("RÉSULTAT ",nom," ",e.faits.back())
		requete.queue_free()
	print("QWEN_OK")
	quit()
