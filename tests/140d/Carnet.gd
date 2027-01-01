extends SceneTree
# Migration sur un profil jetable, avec un geste libre, onze anciens et une archive.
const Ecole=preload("res://auto134/Ecole.gd")
const M=preload("res://auto134/Modeles.gd")
const NOM="Ahsoka"

func _initialize():run.call_deferred()

func profil(e):
	assert(not FileAccess.file_exists(e.FICHIER))
	e.chercher(NOM)
	assert(e.programmes.has(NOM))
	e.stats(NOM).parades=103
	e.stats(NOM).metres=2983.7
	e.bilan140=["Qwen 3B • 32B • format de réponse inconnu"]
	var pistes={"saut":0,"rythme":"7555","orientation":"22224","buste":"664","tete":"424",
		"genouG":"2444","genouD":"534","pas":"364","brasG":"5744","hautG":"624",
		"coudeG":"645","lameG":"644","brasD":"1344","hautD":"264","coudeD":"744","lameD":"324"}
	e.gestes.append({"modele":"Qwen 3B","id":1,"poses":pistes,"departs":3,"impacts":2,"idee":"Premier","contact":true})
	e.archives_libres=[pistes.merged({"orientation":"66642","saut":1},true)]
	var ancien={}
	for t in e.Geste.ETAPES:ancien[t]={"bras_g":2,"bras_d":-2,"arc_g":1,"arc_d":0,"pivot":1,"genoux":2}
	for i in range(2,13):
		e.gestes.append({"modele":"Qwen 1,5B","id":i,"poses":ancien,"departs":0,"impacts":0})
	e.sauver()
	assert(not e.pending)
	print("AVANT_OK • profil 140c, 12 gestes, 1 archive, 103 parades")

func agrandir(e):
	# Remplissage synthétique réservé au contrôle du stockage.
	for n in [128,129,768]:
		for i in range(e.gestes.size(),n):
			var g=e.gestes.back().duplicate(true)
			g.id=i+1
			e.gestes.append(g)
		e.sauver()
		assert(not e.pending)
		var copie=Ecole.new()
		copie.charger()
		assert(not copie.verrou and copie.gestes==e.gestes and copie.stats(NOM).parades==103)
		copie.free()
	var texte=FileAccess.get_file_as_string(e.FICHIER)
	assert(texte.length()>200000 and JSON.parse_string(texte).gestes.size()==768)
	print("VOLUME_OK • 128, 129 puis 768 gestes de test relus, ",texte.length()," caractères")
	# Le jeu verrouille une sauvegarde incomplète au lieu de l'écraser.
	var f=FileAccess.open(e.FICHIER,FileAccess.WRITE)
	f.store_string(texte.left(-18))
	f.close()
	var abime=Ecole.new()
	abime.charger()
	assert(abime.verrou)
	abime.sauver()
	assert(FileAccess.get_file_as_string(e.FICHIER)==texte.left(-18))
	abime.free()
	e.sauver()
	assert(FileAccess.get_file_as_string(e.FICHIER)==texte)
	print("VERROU_OK • grand carnet tronqué protégé")

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var e=Ecole.new()
	root.add_child(e)
	e.set_process(false)
	e.set_physics_process(false)
	e.rng.seed=177
	var args=OS.get_cmdline_user_args()
	if args[0]=="avant":
		profil(e)
	else:
		assert(not e.verrou and e.stats(NOM).parades==103 and e.bilan140.size()==1)
		assert(e.gestes.size()==12 and e.gestes[0].impacts==2 and e.archives_libres.size()==1)
		var init=e.programmes[NOM].duplicate(true)
		var anciens=e.gestes.duplicate(true)
		var texte=FileAccess.get_file_as_string(args[1])
		assert(e.proposition(NOM,texte,true,"Qwen 32B"),e.retour)
		print("BANC_OK • ",e.dernier[NOM])
		assert(not e.pending and e.gestes.size()==13 and e.gestes.slice(0,12)==anciens)
		assert(not e.proposition(NOM,texte,true,"Qwen 32B") and "variante du geste 13" in e.retour)
		var copie=Ecole.new()
		copie.charger()
		assert(not copie.verrou and copie.programmes[NOM].version==init.version+1)
		assert(copie.programmes[NOM].code==init.code and copie.gestes.size()==13)
		assert(copie.gestes==e.gestes and copie.archives_libres==e.archives_libres)
		var g=copie.gestes.back()
		assert(g.id==13 and g.modele=="Qwen 32B" and g.idee=="DUALSPINBLADETWIST" and not g.contact)
		assert(g.poses.orientation=="24684" and g.poses.genouG=="58371" and g.poses.rythme=="35746")
		assert(copie.stats(NOM).parades==103 and is_equal_approx(copie.stats(NOM).metres,2983.7))
		copie.free()
		print("CARNET_OK • 12 anciens intacts, 13e relu, doublon refusé, tactiques, archive et mesures préservées")
		assert(M.COMMANDE_32B.ends_with("bash ~/alina140d.sh") and M.COMMANDE_3B.ends_with("bash ~/alina140d.sh --local"))
		var rep={"etat":"analyse","en_cours":{"moteur":"32B","motif":"","secondes":3,"relais":"140c"}}
		assert("Copier 32B" in M.suivi(rep,0))
		rep.en_cours.relais="140d"
		assert("Copier 32B" not in M.suivi(rep,0))
		print("COMMANDES_OK • 32B et mode local, avertissement sur ancien relais")
		agrandir(e)
	quit()
