extends SceneTree
# Construire un carnet courant avec la 140a, le rouvrir dans la 140b.
const Ecole=preload("res://auto134/Ecole.gd")
const Labo=preload("res://auto134/Labo.gd")
const M=preload("res://auto134/Modeles.gd")
const P=preload("res://auto134/Programme.gd")
const NOM="Ahsoka"

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var e=Ecole.new()
	e.rng.seed=177
	if OS.get_cmdline_user_args()[0]=="avant":
		assert(not FileAccess.file_exists(e.FICHIER))
		var code=P.ecrire(e.rng,{})
		code.merge({"vitesse":5,"distance":15,"soin":70,"rappel":8,"priorite":"couverture","approche":"directe"},true)
		code.tactiques=[{"si":"reprise","portee":2,"faire":"inverser"},{"si":"blocage","portee":8,"faire":"inverser"},{"si":"renfort","portee":2,"faire":"secourir"}]
		assert(e.evaluer(NOM,code,"Invention locale"))
		assert(is_equal_approx(e.resultats[NOM].points,112.62) and e.resultats[NOM].situations.size()==6)
		e.programmes[NOM].version=7
		e.programmes[NOM].origine="Qwen 3B • geste 1"
		var pistes={}
		for k in e.Libre.PISTES:pistes[k]="048"
		pistes.merge({"saut":0,"rythme":"122"})
		e.gestes=[{"id":1,"modele":"Qwen 3B","idee":"Essai","departs":2,"impacts":1,"poses":pistes,"contact":true}]
		e.bilan140=["Qwen 3B • 32B • format de réponse inconnu"]
		e.stats(NOM).parades=14
		e.stats(NOM).metres=137.
		e.sauver()
		assert(not e.pending)
		print("AVANT_OK • v7, 112.62, 6 décisions, bilan et geste")
	else:
		e.charger()
		assert(not e.verrou and e.programmes[NOM].version==7)
		assert(e.gestes.size()==1 and e.gestes[0].impacts==1 and e.bilan140.size()==1)
		var init=e.resultats[NOM]
		assert(is_equal_approx(init.base,112.62) and init.situations.size()==6)
		var premier=e.programmes[NOM].code.duplicate(true)
		# Un nouveau succès ne doit pas acheter la perte d'un ancien.
		var echange=premier.duplicate(true)
		echange.tactiques[1].portee=12
		echange.soin=60
		assert(not e.evaluer(NOM,echange,"Invention locale"))
		var ancien=init
		for i in 60:
			e.chercher(NOM)
			var b=e.resultats[NOM]
			assert(b.points>=ancien.points and is_equal_approx(b.base,112.62))
			assert(not P.perte(ancien.defis,b.defis) and b.situations.size()==6)
			ancien=b
		assert(ancien.points>init.points and ancien.defis.size()==6)
		assert(not e.evaluer(NOM,premier,"Qwen"))
		assert(e.stats(NOM).parades==14 and e.stats(NOM).frappes==0 and e.stats(NOM).metres==137.)
		var copie=Ecole.new()
		copie.charger()
		assert(not copie.verrou and copie.resultats[NOM].points==ancien.points and copie.gestes==e.gestes)
		copie.free()
		var panneau=Labo.new()
		panneau.ecole=e
		panneau.pause=Button.new()
		for k in ["titre","etat","texte"]:panneau.set(k,Label.new())
		panneau.actualiser()
		assert("plafond" not in panneau.titre.text and "Défis tactiques • 6/6" in panneau.texte.text)
		assert("0 frappes • 14 parades" in panneau.texte.text)
		for k in ["pause","titre","etat","texte","vue","outils_gestes"]:panneau.get(k).free()
		panneau.free()
		print("PROGRES_OK • ",init.points," → ",ancien.points," • données du carnet et mesures conservées")
		for nom in ["B2","212"]:
			var b=P.tester(premier,nom)
			assert(b.defis.is_empty() and b.points==b.base)
		assert(M.COMMANDE_32B.ends_with("bash ~/alina140b.sh") and M.COMMANDE_3B.ends_with("bash ~/alina140b.sh --local"))
		print("COMMANDES_OK • 32B et mode local")
	e.free()
	quit()
