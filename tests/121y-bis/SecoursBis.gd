extends SceneTree
# Simule l'ancienne restauration de la 121y sur une copie de test.
func _initialize():
	run.call_deferred()

func ecrire(path:String,data:PackedByteArray):
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_buffer(data)
	f.close()

func run():
	if not "--copie-jetable" in OS.get_cmdline_user_args():
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	var s=root.get_node("SecoursAlina109")
	var p="res://ovni/Autonomie107.gd"
	var backup="res://ovni/Secours109-A121y.dat"
	var journal=s.MODULES+s.VERSIONS[0].id+"/journal.json"
	var initial=FileAccess.get_file_as_bytes(p)
	var preuve=FileAccess.get_file_as_bytes(journal)
	var ancienne=FileAccess.get_file_as_bytes("res://ovni/Secours109-A121f.dat")
	assert(initial==FileAccess.get_file_as_bytes(backup) and initial!=ancienne and not ancienne.is_empty())
	assert(d.integre() and not s.controle().has("nom"))
	assert(d.SCRIPTS70[p]==s.VERSIONS[0].auto and s.VERSIONS[0].version=="121y-bis")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	ecrire(p,ancienne)
	assert(not d.verifier68() and d.verrou and not d.actif)
	var plan=s.controle()
	assert(plan.get("nom")=="Autonomie107.gd" and plan.apres==d.SCRIPTS70[p])
	ecrire(backup,ancienne)
	assert(not s.controle().has("nom") and not s.copier(plan))
	ecrire(backup,initial)
	ecrire(journal,"{}".to_utf8_buffer())
	assert(not s.controle().has("nom") and not s.copier(plan))
	ecrire(journal,preuve)
	assert(FileAccess.get_file_as_bytes(p)==ancienne)
	s.actualiser()
	assert(s.reparer.visible and s.controle()==plan)
	s.restaurer()
	assert(s.relance and d.verrou and d.integre() and not d.ouvert60())
	assert(FileAccess.get_file_as_bytes(p)==initial)
	var garde=false
	for dossier in DirAccess.get_directories_at(s.MODULES):
		var bak=s.MODULES+dossier+"/Autonomie107.gd.bak"
		if FileAccess.file_exists(bak) and FileAccess.get_file_as_bytes(bak)==ancienne:garde=true
	assert(garde and not s.controle().has("nom"))
	print("SECOURS_BIS_OK")
	quit()
