extends SceneTree
const M=preload("res://auto134/Modeles.gd")
const BILAN=["Qwen 32B","Qwen 3B • quota atteint • reprise à 00 h 00 UTC"]

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	for i in 35:await process_frame
	d.ouvrir109()
	d.atelier109.duo117.ouvrir()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	var avant=OS.get_cmdline_user_args()[0]=="avant"
	if avant:
		assert(M.COMMANDE_32B.ends_with("alina140.sh --cloudflare"))
		e.bilan140=BILAN.duplicate()
		e.sauver()
		assert(not e.pending)
		print("AVANT_OK • bilan 140 sauvegardé")
		quit()
		return
	assert(e.bilan140==BILAN and not e.verrou)
	var ticket={"essais":["","",""],"origines":["Qwen 3B","Qwen 3B","Qwen 3B"],"motifs":["enveloppe","tronquee","piste"]}
	assert(M.valider140(ticket,true,3))
	for i in 3:
		assert(["format de réponse","tronquée","champ refusé"][i] in M.detail140(ticket,i))
	ticket.motifs[0]="inconnu"
	assert(not M.valider140(ticket,true,3))
	for i in 20:await process_frame
	e.acces.pressed.emit()
	var p=e.panneau
	p.boutons["Ahsoka"].pressed.emit()
	p.bouton_gestes.pressed.emit()
	var b=p.outils_gestes.get_child(4)
	assert(b.text=="Copier 32B" and b.is_visible_in_tree())
	b.pressed.emit()
	assert(p.aide140 and M.AIDE_32B in p.texte.text and BILAN[1] in p.texte.text)
	assert("sha256sum -c -" in M.COMMANDE_32B and M.COMMANDE_32B.ends_with("bash ~/alina140a.sh"))
	assert("--cloudflare" not in M.COMMANDE_32B and "--local" not in M.COMMANDE_32B)
	p.outils_gestes.get_child(3).pressed.emit()
	assert(not p.aide140 and M.AIDE in p.texte.text)
	d.stop()
	print("APRES_OK • bilan relu, boutons et diagnostics")
	quit()
