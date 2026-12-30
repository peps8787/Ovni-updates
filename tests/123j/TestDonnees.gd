extends SceneTree
func _initialize():run.call_deferred()
func run():
	var liste=OS.get_cmdline_user_args()
	if liste.size()!=2 or OS.get_environment("ALINA_BANC_123J")!="1" or not OS.has_feature("linux") or OS.has_feature("android"):
		printerr("Lancer uniquement le banc isolé de tests/123j.")
		quit(2)
		return
	if FileAccess.file_exists("user://alina109.dat") or FileAccess.file_exists("user://alina109.dat.bak"):
		printerr("Profil de jeu existant. Arrêt sans écriture.")
		quit(2)
		return
	var data=JSON.parse_string(FileAccess.get_file_as_string(liste[0]))
	var m=load("res://ovni/Memoire109.gd").new()
	print("ouvrir ",m.bloque," ",m.d.nombre)
	assert(data is Dictionary and data.get("format")=="Alina-115-Tel-1")
	m.d=data.memoire
	assert(m.valide(m.d))
	var ok=m.sauver()
	assert(ok)
	print("Mémoire de test sauvegardée")
	var h=load("res://memoire123j/Historique.gd").new()
	h.assembler(m,data.incidents.combats,data.incidents.interruptions.size())
	print("bilan ",h.ids.size()," ",h.concernes," ",h.total," ",h.retrouves," ",h.manquants," ",h.conflit)
	print("archive ",h.relire_export(m,liste[1])," ",h.traces.size())
	var r=load("res://memoire123j/Revision.gd").new()
	r.commencer(h,m)
	var t=Time.get_ticks_msec()
	while not r.termine:r.pas(m)
	print(r.enregistrer(m)," ",Time.get_ticks_msec()-t,"ms ",r.simulations)
	for k in r.scores:
		var s=r.scores[k].duplicate()
		s.erase("exemple")
		print(k," ",r.resultat[k]," ",s)
	print("Journal ",m.d.journal.size()," simulations enregistrées ",m.d.essais)
	var nouveau=load("res://ovni/Memoire109.gd").new()
	print("Relu ",nouveau.d.nombre," ",nouveau.d.journal.size()," ",nouveau.bloque," ",nouveau.alerte)
	assert(r.valide and not nouveau.bloque and nouveau.d.nombre==data.memoire.nombre)
	assert(nouveau.d.journal==JSON.parse_string(JSON.stringify(m.d.journal)))
	var f=FileAccess.open("user://revue-privee.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"scores":r.scores,"statuts":r.resultat,"simulations":r.simulations,"lignes":r.a_faire}))
	f.close()
	print("VALIDÉ 123j • essai isolé")
	quit()
