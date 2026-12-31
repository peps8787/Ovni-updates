extends SceneTree
# Dossier fourni uniquement par le banc de conversion hors jeu.
func _initialize():run.call_deferred()
func run():
	await process_frame
	await process_frame
	var g=root.get_node("ExamenLibre127").g
	var b=g.bib
	for n in ["fbx","blend","exemple.scn","modele.res"]:
		b.commencer(OS.get_cmdline_user_args()[0].path_join(n+".glb"),"fichier","Conversions")
		assert(b.depot)
		while b.depot:b.avancer(g)
		var ref=b.fiches.values().back()
		assert(ref.type=="modèle" and ref.triangles>=12,ref.detail)
		print(n," → GLB • ",ref.triangles," triangles")
	print("CONVERSION_OK")
	quit()
