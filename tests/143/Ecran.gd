extends SceneTree
# Vérification géométrique du bilan sur une copie de la 143 avec un profil jetable.
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	for i in 35:await process_frame
	d.ouvrir109()
	d.atelier109.duo117.ouvrir()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 20:await process_frame
	var dir=get_script().resource_path.get_base_dir()
	var ancien=load(dir.path_join("../138/Libre.gd").simplify_path()).ATTAQUE
	var geste=ancien.merged({"duree":15.25,"idee":"Essai long"})
	assert(e.proposition("Ahsoka",JSON.stringify(geste),true,"Qwen 3B"),e.retour)
	e.acces.pressed.emit()
	var panneau=e.panneau
	panneau.boutons["Ahsoka"].pressed.emit()
	var rep={"origines":["Qwen 32B","Qwen 3B","Qwen 3B"],"motifs":["","quota","quota"]}
	e.bilan140=[]
	for i in 3:e.bilan140.append(preload("res://auto134/Modeles.gd").detail140(rep,i))
	panneau.bouton_gestes.pressed.emit()
	for format in [Vector2i(1280,720),Vector2i(800,360),Vector2i(640,360),Vector2i(800,600)]:
		root.size=format
		for i in 12:await process_frame
		var b=panneau.outils_gestes.get_child(4)
		var t=panneau.texte
		var l=panneau.lecteur
		assert(b.text=="Copier 120B" and b.is_visible_in_tree() and panneau.page=="Gestes")
		assert(root.get_visible_rect().encloses(b.get_global_rect()))
		assert(root.get_visible_rect().encloses(l.get_global_rect()))
		for i in 3:assert(("%d/3 • "%(i+1)+e.bilan140[i]) in t.text)
		assert("Durée choisie par Alina • 15.25 s" in t.text)
		assert("15.25 s" in panneau.mesure.text)
		assert(l.size.y>0 and t.size.x<=l.size.x)
		l.scroll_vertical=9999
		await process_frame
		assert(t.get_global_rect().end.y<=l.get_global_rect().end.y+2)
		l.scroll_vertical=0
		print("FORMAT_OK ",format," • bouton accessible et trois origines dans le bilan")
	panneau.rejouer()
	panneau.montrer_geste(16.,true)
	assert(absf(panneau.modele.get_child(0).rotation.y)>.25)
	panneau.montrer_geste(14.55,true)
	assert(is_zero_approx(panneau.modele.get_child(0).rotation.y))
	print("APERÇU_OK • 15,25 s à demi-vitesse, pose à 16 s, fin à 30,5 s")
	d.stop()
	print("ECRAN_OK")
	quit()
