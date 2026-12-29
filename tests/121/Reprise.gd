extends SceneTree

func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	var etape=OS.get_cmdline_user_args()[0]
	match etape:
		"on":
			if d.verrou:d.activer68(false)
			assert(not d.actif and d.verifier68())
			d.bascule()
			assert(d.ouvert60())
		"reprendre":
			assert(d.ouvert60() and d.verifier68() and d.atelier109.neurones120)
			d.urgence()
		"off":
			assert(not d.actif and not d.presence70())
	print("REPRISE_OK ",etape)
	quit()
