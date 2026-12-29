extends SceneTree
# Copie jetable uniquement.
func _initialize():go.call_deferred()
func ecrire(p,b):
	var f=FileAccess.open(p,FileAccess.WRITE)
	f.store_buffer(b)
	f.close()
func go():
	if not "--copie-jetable" in OS.get_cmdline_user_args():quit(2);return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	var s=root.get_node("SecoursAlina109")
	var p="res://ovni/Experience121c.gd"
	var j="res://.temple_modules/121d-pilote-7d0271d51635/journal.json"
	var dat="res://ovni/Secours109-E121g.dat"
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var avant=FileAccess.get_file_as_bytes(p)
	var preuve=FileAccess.get_file_as_bytes(j)
	var autre=avant.duplicate()
	autre.append_array("\n# test\n".to_utf8_buffer())
	ecrire(p,autre)
	assert(not d.verifier68() and d.verrou and not d.ouvert60())
	var plan=s.controle()
	print("PLAN ",plan)
	assert(plan.get("nom")=="Experience121c.gd")
	ecrire(dat,autre)
	assert(not s.controle().has("nom") and not s.copier(plan))
	ecrire(dat,avant)
	ecrire(j,"{}".to_utf8_buffer())
	assert(not s.controle().has("nom") and not s.copier(plan))
	ecrire(j,preuve)
	assert(s.controle()==plan)
	s.actualiser()
	assert(s.reparer.visible)
	s.restaurer()
	assert(s.relance and d.verrou and d.integre() and not d.ouvert60())
	var garde=false
	for dossier in DirAccess.get_directories_at(s.MODULES):
		var bak=s.MODULES+dossier+"/Experience121c.gd.bak"
		if FileAccess.file_exists(bak) and FileAccess.get_file_as_bytes(bak)==autre:garde=true
	assert(garde)
	assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(p))==OK)
	assert(not d.integre())
	assert(s.copier(s.controle()))
	assert(d.verrou and d.integre())
	print("SECOURS_OK")
	quit()
