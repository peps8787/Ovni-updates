extends SceneTree
# Uniquement dans une copie jetable de la 121b, avec un profil de test isolé.
const M=preload("res://ovni/Memoire109.gd")
const IA=preload("res://ovni/Recherche109c.gd")

func _initialize():run.call_deferred()

func ecrire(path:String,data:String):
	var f=FileAccess.open(path,FileAccess.WRITE)
	assert(f)
	f.store_string(data)
	f.close()

func sceller(d:Dictionary)->String:
	var brut=JSON.stringify(d)
	return brut.sha256_text()+"\n"+brut

func preparer():
	assert(not FileAccess.file_exists(M.FICHIER) and not FileAccess.file_exists(M.FICHIER+".bak"))
	var d=M.new().d
	d.nombre=2
	var src=IA.lignes()
	for n in [437,595]:
		var f={"cle":"trajet" if n==437 else "frappe","ligne":n-18,"original":src[n][1],
			"propose":src[n][1].replace("45.","40.").replace("5.","4."),"raison":"Test","risque":"Test",
			"ms":30,"combat":1,"zone":"hall","occurrences":1,"statut":"acceptée" if n==437 else "brouillon",
			"debut":1 if n==437 else 0,"avant":M.SUIVI.bilan(),"apres":M.SUIVI.bilan()}
		f.id=IA.identifiant(f)
		d.journal.append(f)
	ecrire(M.FICHIER,sceller(d))
	ecrire(M.FICHIER+".bak",sceller(d))
	var m=M.new()
	assert(m.bloque)
	print("BLOCAGE_121B_OK")

func cliquer(a,nom:String):
	for b in a.actions.get_children():
		if b.text==nom:
			b.pressed.emit()
			return
	assert(false,nom)

func run():
	await process_frame
	var mode=OS.get_cmdline_user_args()[0]
	if mode=="preparer":
		preparer()
		quit()
		return
	var menu=root.get_node("DiagnosticTemple47")
	assert(menu.integre() and not menu.actif)
	var original=FileAccess.get_file_as_string(M.FICHIER)
	var sauvegarde=FileAccess.get_file_as_string(M.FICHIER+".bak")
	var donnees=JSON.parse_string(original.substr(65))
	if mode=="secours":
		ecrire(M.FICHIER,"somme incorrecte")
		ecrire(M.FICHIER+".bak","illisible")
	elif mode=="repli":
		ecrire(M.FICHIER,"somme incorrecte")
	elif mode in ["identifiant","injection","version"]:
		if mode=="identifiant":donnees.journal[0].id="faux"
		if mode=="version":donnees.version=99
		if mode=="injection":
			donnees.journal[0].propose+="\n\tpass"
			donnees.journal[0].id=IA.identifiant(donnees.journal[0])
		ecrire(M.FICHIER,sceller(donnees))
		ecrire(M.FICHIER+".bak",sceller(donnees))
	var av=FileAccess.get_sha256(M.FICHIER)
	var bak=FileAccess.get_sha256(M.FICHIER+".bak")
	if menu.verrou:menu.activer68(menu.raison!=menu.OFF)
	menu.bascule()
	var a=menu.atelier109
	var m=a.memoire
	a.ouvrir()
	cliquer(a,"Exporter mon travail")
	assert(a.page==14)
	var rep=a.dossier_tel()
	if mode in ["secours","version","identifiant","injection"]:
		assert(m.bloque and not m.sauver() and not m.exporter({},[]))
		cliquer(a,"Exporter une copie de secours")
		var noms=DirAccess.get_files_at(rep)
		assert(noms.size()==1 and noms[0].begins_with("Alina_Secours_"))
		var j=JSON.parse_string(FileAccess.get_file_as_string(rep.path_join(noms[0])))
		assert(j.format=="Alina-Secours-121c" and not j.has("memoire"))
		for nom in ["alina109.dat","alina109.dat.bak"]:
			assert(Marshalls.base64_to_raw(j.secours.fichiers_base64[nom])==FileAccess.get_file_as_bytes("user://"+nom))
		assert(av==FileAccess.get_sha256(M.FICHIER) and bak==FileAccess.get_sha256(M.FICHIER+".bak"))
		print("PROTECTION_OK ",mode)
		quit()
		return
	assert(not m.bloque and m.recuperation==(mode=="repli"))
	assert(m.valide(m.d) and m.d.nombre==donnees.nombre and m.d.victoires==donnees.victoires)
	assert(m.d.journal.size()==donnees.journal.size())
	var script=IA.compiler(m.d.journal)
	assert(script)
	var actives=0
	var brouillons=0
	for i in m.d.journal.size():
		var f=m.d.journal[i]
		var ancien=donnees.journal[i]
		for k in ancien:
			if k not in ["ligne","id"]:assert(f[k]==ancien[k])
		if f.has("raison"):assert(IA.conforme(f,IA.lignes()))
		if f.statut in ["acceptée","brouillon"]:
			assert(M.SUIVI.conforme(f,m.d))
			assert(script.source_code.get_slice("\n",int(f.ligne)-1)==(f.propose if f.statut=="acceptée" else f.original))
			if f.statut=="acceptée":actives+=1
			else:brouillons+=1
	var reseau=a.neurones120
	var historique=reseau.experience.exporter().duplicate(true)
	reseau.experience.relire(m.d.combats)
	assert(historique==reseau.experience.exporter())
	cliquer(a,"Exporter sur le téléphone")
	assert(a.texte.text.contains("Copie vérifiée"),a.texte.text)
	var nom=a.texte.text.get_slice("\n",1)
	var archive=FileAccess.get_sha256(nom)
	# Le format JSON de Godot relit tous les nombres comme des flottants.
	var attendu=JSON.parse_string(JSON.stringify(m.d,"",true,true))
	var exporte=JSON.parse_string(FileAccess.get_file_as_string(nom))
	assert(exporte.memoire==attendu and reseau.valide(exporte.cerveau121c.reseau))
	assert(exporte.cerveau121c.experience.observations==historique.observations)
	cliquer(a,"Exporter sur le téléphone")
	assert(nom!=a.texte.text.get_slice("\n",1) and FileAccess.get_sha256(nom)==archive)
	cliquer(a,"Exporter localement")
	var relais=JSON.parse_string(FileAccess.get_file_as_string(M.EXPORT))
	assert(relais.cerveau121c==exporte.cerveau121c and relais.memoire==attendu)
	assert(av==FileAccess.get_sha256(M.FICHIER) and bak==FileAccess.get_sha256(M.FICHIER+".bak"))
	assert(m.sauver())
	assert(FileAccess.get_file_as_string(M.FICHIER+".bak")==(sauvegarde if mode=="repli" else original))
	var nouveau=M.new()
	assert(not nouveau.bloque and nouveau.d==attendu)
	menu.urgence()
	assert(not menu.actif)
	print("EXPORT_OK ",mode," combats ",m.d.nombre," actives ",actives," brouillons ",brouillons," observations ",historique.observations)
	quit()
