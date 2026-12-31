extends SceneTree
# Modèle réel sur loopback, hors téléphone. Pas de réponses préécrites.
func _initialize():run.call_deferred()
func run():
	await process_frame
	await process_frame
	var g=root.get_node("ExamenLibre127").g
	if OS.has_environment("PACK_QWEN"):
		g.bib.commencer("OVNI","jeu")
		while g.bib.depot:g.bib.avancer(g)
		g.court=true
		print("PACK ",g.bib.fiches.size())
	var http=HTTPRequest.new()
	root.add_child(http)
	http.timeout=300
	for i in int(OS.get_environment("ESSAIS_QWEN") if OS.has_environment("ESSAIS_QWEN") else "1"):
		var q=g.demande({"combats":[],"lecons":[]})
		var start=Time.get_ticks_msec()
		assert(http.request("http://127.0.0.1:18770/v1/chat/completions",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(q))==OK)
		var r=await http.request_completed
		if r[1]!=200:
			printerr("Réponse HTTP ",r[1])
			quit(1)
			return
		var raw=JSON.parse_string(r[3].get_string_from_utf8()).choices[0].message.content
		print("QWEN ",i+1," • ",Time.get_ticks_msec()-start," ms • ",raw)
		assert(g.recevoir(raw,int(Time.get_unix_time_from_system()),{"linux":true}))
		print("BILAN ",g.refus if g.refus else "Réflexion seule" if g.reflexion else g.active.nom+" v"+str(g.active.version))
	print("MODELE_OK • transport terminé, vérifier le bilan de chaque réponse")
	quit()
