extends SceneTree
# Profil jetable. Le banc du jeu conserve sa décision sur chaque proposition.
const Ecole=preload("res://auto134/Ecole.gd")
const M=preload("res://auto134/Modeles.gd")
const NOM="Ahsoka"

func _initialize():run.call_deferred()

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
		assert(not FileAccess.file_exists(e.FICHIER))
		e.chercher(NOM)
		assert(e.programmes.has(NOM))
		e.stats(NOM).parades=14
		e.bilan140=["Qwen 3B • 32B • format de réponse inconnu"]
		e.sauver()
		assert(not e.pending)
		print("AVANT_OK • profil de la 140b")
	else:
		assert(not e.verrou and e.stats(NOM).parades==14 and e.bilan140.size()==1)
		var init=e.programmes[NOM].version
		var texte=FileAccess.get_file_as_string(args[1])
		var ok=e.proposition(NOM,texte,true,"Qwen 32B")
		print("BANC • ",e.dernier[NOM])
		assert(ok and not e.pending and e.gestes.size()==1)
		assert(not e.proposition(NOM,texte,true,"Qwen 32B"))
		var copie=Ecole.new()
		copie.charger()
		assert(not copie.verrou and copie.programmes[NOM].version==init+1 and copie.gestes.size()==1)
		var g=copie.gestes[0]
		assert(g.modele=="Qwen 32B" and g.idee=="ZYPX" and g.poses.orientation=="46835")
		assert(copie.stats(NOM).parades==14)
		copie.free()
		print("CARNET_OK • proposition 32B relue, doublon refusé et mesures préservées")
		assert(M.COMMANDE_32B.ends_with("bash ~/alina140c.sh") and M.COMMANDE_3B.ends_with("bash ~/alina140c.sh --local"))
		var rep={"etat":"analyse","en_cours":{"moteur":"32B","motif":"","secondes":3}}
		assert("Copier 32B" in M.suivi(rep,0))
		rep.en_cours.relais="140c"
		assert("Copier 32B" not in M.suivi(rep,0))
		print("COMMANDES_OK • 32B et mode local, avertissement sur ancien relais")
	quit()
