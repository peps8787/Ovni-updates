extends SceneTree
# Profil vide et code éphémère produits par liaison.py. Aucune saisie du joueur.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or not FileAccess.file_exists(OS.get_environment("CLE_BANC")):
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	e.rng.seed=177
	for i in 35:await process_frame
	var s=e.s
	var a=s.a
	assert(a.cle_i=="" and not s.g.pause and e.pret())
	s.pause()
	var avant=s.g.cartes.duplicate(true)
	var cle=FileAccess.get_file_as_string(OS.get_environment("CLE_BANC"))
	assert(a.code_valide_i(cle))
	var refus=OS.get_environment("REFUS")=="1"
	var ancien=(("1" if cle[0]=="0" else "0")+cle.substr(1)) if refus else cle
	assert(a.memoire.ecrire(a.CLE_I,ancien))
	a.cle_i=ancien
	a.configurer121h()
	var dernier=""
	var fin=Time.get_ticks_msec()+110000
	while Time.get_ticks_msec()<fin:
		await process_frame
		if dernier!=a.etat_lien121i:
			dernier=a.etat_lien121i
			print("LIAISON ",Time.get_ticks_msec()," ms • ",dernier)
		if refus and "403" in a.etat_relais121g:
			print("REFUS 403")
			assert(not a.termux121h and a.rappel121i.is_stopped() and e.suivant==0)
			assert(a.cle_i==ancien and a.lire_i(a.CLE_I,12)==ancien)
			assert("403" in a.etat_lien121i and "Associer" in a.etat_lien121i)
			d.ouvrir109()
			a.afficher(16)
			assert("403" in a.texte.text and a.saisie_i.secret)
			a.saisie_i.text=cle
			a.associer_i()
			refus=false
		if a.termux121h and e.suivant>0 and not is_instance_valid(s.req):break
	print("ÉCOLE ",s.etat)
	assert(a.cle_i==cle and a.lire_i(a.CLE_I,12)==cle)
	assert(a.termux121h and s.g.pause and s.g.cartes==avant and d.verifier68())
	assert(e.suivant==1 and s.etat=="Essai des compagnons terminé")
	var recu=false
	for fait in e.faits:
		if "Ahsoka • Qwen" in fait:
			print("ÉVALUATION ",fait)
			recu=true
	assert(recu)
	d.stop()
	print("LIAISON_OK")
	quit()
