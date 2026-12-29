extends SceneTree

func _initialize():run.call_deferred()

func run():
	await process_frame
	var menu=root.get_node("DiagnosticTemple47")
	menu.panneau.show()
	var args:=OS.get_cmdline_user_args()
	var nom:=args[0]
	var version:=args[1] if args.size()>1 else "121"
	var secours=root.get_node("SecoursAlina109")
	if nom=="Recherche109c.gd":secours=root.get_node("SecoursRecherche109g")
	if nom=="Atelier109.gd":secours=root.get_node("SecoursAtelier109k")
	secours.actualiser()
	var plan=secours.controle()
	assert(plan.get("version")==version and plan.has("avant") and not menu.actif,str(plan))
	if nom in ["Recherche109c.gd","Atelier109.gd"]:assert(secours.copier())
	else:assert(secours.copier(plan))
	assert(FileAccess.get_sha256("res://ovni/"+nom)==plan.apres)
	print("SECOURS_OK ",nom)
	quit()
