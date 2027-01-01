extends SceneTree
const M=preload("res://auto134/Modeles.gd")
const Livre=preload("res://duo140/Inventions.gd")
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or FileAccess.file_exists(Livre.FICHIER):
		quit(2)
		return
	var ticket={"essais":["abc"],"origines":["Qwen 32B"],"motifs":[""]}
	assert(M.valider140(ticket,true,1) and not M.valider140(ticket,false,1))
	assert(not M.valider140(ticket,true,2))
	for origine in ["Qwen","Test",null,3,{}]:
		ticket.origines[0]=origine
		assert(not M.valider140(ticket,true,1))
	assert(M.valider140({},true,3))
	assert(M.COMMANDE_3B.ends_with("alina140.sh --local"))
	if OS.get_environment("VERSION_BANC")=="140a":
		assert(M.COMMANDE_32B.ends_with("bash ~/alina140a.sh") and "--cloudflare" not in M.COMMANDE_32B)
	else:assert(M.COMMANDE_32B.ends_with("alina140.sh --cloudflare"))
	var livre=Livre.new()
	livre.rng.seed=1234
	for tour in 36:
		for i in Livre.SUJETS.size():
			var nom=Livre.SUJETS[i]
			var usage=Livre.USAGES[i]
			var f=livre.composer(nom,usage)
			assert(livre.inscrire(nom,f,"Alina locale"))
			assert(not livre.inscrire(nom,f,"Alina locale"))
			assert(Livre.lire(f,Livre.duree(f)+.01).is_empty())
			for k in 20:
				var etape=Livre.lire(f,Livre.duree(f)*k/20.)
				assert(etape.size()==13)
				for v in etape:assert(is_finite(v) and absf(v)<=1.)
	assert(livre.liste.size()==16)
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	for i in 35:await process_frame
	var a=d.atelier109
	d.ouvrir109()
	a.duo117.ouvrir()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 20:await process_frame
	e.inventions=livre
	e.acces.pressed.emit()
	var panneau=e.panneau
	assert(not e.proposition("212","{}",true,"Qwen 32B"))
	assert(not e.proposition("Ahsoka","{}",false,"Qwen 32B"))
	for nom in ["B2","212"]:
		panneau.boutons[nom].pressed.emit()
		for i in 5:await process_frame
		assert(panneau.bouton_gestes.text=="Inventions")
		panneau.bouton_gestes.pressed.emit()
		assert(panneau.page=="Inventions" and panneau.lecture140.nom==nom and panneau.navigation140.visible)
		var debut=panneau.lecture140
		panneau.jouer140(.42)
		assert("lancements en partie" in panneau.texte.text)
		panneau.lire140(1)
		assert(panneau.lecture140.id!=debut.id)
		panneau.inventions140()
		assert(panneau.lecture140.id==debut.id)
		for f in panneau.catalogue140:
			panneau.lecture140=f
			for i in 60:
				panneau.jouer140(.05)
				assert(panneau.modele.pivot(0).is_finite() and not panneau.modele.echec)
			assert(f.lectures==0)
		panneau.journal(false)
		assert(not panneau.navigation140.visible)
		var premier=livre.choisir(nom,"libre")
		livre.jouer(premier)
		assert(livre.choisir(nom,"libre").id!=premier.id)
	panneau.fermer()
	e.sauver()
	var suite=Livre.new()
	suite.charger()
	assert(not suite.verrou and suite.numero==livre.numero and suite.liste.size()==16)
	assert(suite.catalogue("212","libre")[0].lectures==1)
	var fichier=FileAccess.open(Livre.FICHIER,FileAccess.WRITE)
	fichier.store_string("{}")
	fichier.close()
	var erreur=Livre.new()
	erreur.charger()
	assert(erreur.verrou)
	erreur.sale=true
	erreur.sauver()
	assert(FileAccess.get_file_as_string(Livre.FICHIER)=="{}")
	print("ATELIER_OK • origines, création, aperçu des 16 gestes du duo, reprise et carnet endommagé")
	quit()
