extends SceneTree
# Uniquement dans une COPIE jetable. Simule un script modifié, puis le restaure.
func _initialize():run.call_deferred()
func run():
	if not "--copie-jetable" in OS.get_cmdline_user_args() or not OS.is_debug_build():
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.integre())
	var chemin="res://ovni/Innovation121f.gd"
	assert(chemin in d.SCRIPTS70)
	var avant=FileAccess.get_file_as_bytes(chemin)
	var f=FileAccess.open(chemin,FileAccess.WRITE)
	f.store_buffer(avant)
	f.store_string("\n# test\n")
	f.close()
	var refuse=not d.verifier68() and d.verrou and not d.ouvert60()
	f=FileAccess.open(chemin,FileAccess.WRITE)
	f.store_buffer(avant)
	f.close()
	assert(refuse and d.integre() and d.verrou)
	d._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	assert(not d.ouvert60())
	print("GUARDIAN_INNOVATION_OK")
	quit()
