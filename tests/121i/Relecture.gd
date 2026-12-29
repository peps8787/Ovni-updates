extends SceneTree
# Profil jetable qui vient de passer Physique.gd. Simule deux écritures incomplètes.
func _initialize():go.call_deferred()

func go():
	if not "--copie-jetable" in OS.get_cmdline_user_args():quit(2);return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var labo=d.atelier109
	var o=labo.observation121i
	assert(o.actif and o.fiches.size()==3 and o.compte.batailles==1)
	assert(o.compte.releves_mesures==1 and o.generation>=2)
	var avant=JSON.stringify(o.fiches)
	var ids={}
	for r in o.fiches:
		assert(not ids.has(r.id))
		ids[r.id]=true
	labo.memoire.bloque=true
	var partiel=JSON.parse_string(labo.donnees_tel())
	assert(partiel.secours.incomplet and partiel.cerveau121c.observation121i.fiches.size()==3)
	labo.memoire.bloque=false
	labo.neurones120.apprendre({"zone":"parvis","amis":20,"ennemis":7},"garde",false)
	assert(labo.neurones120.sauver())
	labo.memoire.bloque=true
	var tel=JSON.parse_string(labo.donnees_tel())
	assert(tel.format=="Alina-Secours-121c" and tel.secours.fichiers_base64.has("neurones_alina.json"))
	assert(JSON.stringify(tel.cerveau121c.observation121i.fiches)==avant)
	labo.memoire.bloque=false
	d.urgence()
	var chemins=[]
	var originaux=[]
	for i in 2:
		var chemin=o.FICHIER+str((o.generation+i)%2)+".json"
		chemins.append(chemin)
		originaux.append(FileAccess.get_file_as_bytes(chemin))
		var f=FileAccess.open(chemin,FileAccess.WRITE)
		f.store_string("incomplet")
		f.close()
		var copie=o.get_script().new()
		if i==0:
			assert(copie.generation==o.generation-1 and JSON.stringify(copie.fiches)==avant and copie.alerte!="")
		else:
			assert(copie.lecture_seule and not copie.actif and not copie.sauver())
			for p in chemins:assert(FileAccess.get_file_as_string(p)=="incomplet")
	for i in 2:
		var f=FileAccess.open(chemins[i],FileAccess.WRITE)
		f.store_buffer(originaux[i])
		f.close()
	print("RELECTURE_OK")
	quit()
