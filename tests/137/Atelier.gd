extends SceneTree
# Profil jetable. Le modèle et les menus sont réels. Seul le JSON de Qwen est injecté.
const Libre=preload("res://ahsoka135/Mouvement.gd")
const Ecole=preload("res://ahsoka135/EcoleCorps.gd")
func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or FileAccess.file_exists(Ecole.FICHIER):
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	for i in 35:await process_frame
	var a=d.atelier109
	d.ouvrir109()
	a.duo117.ouvrir()
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 20:await process_frame
	e.set_process(false)
	assert(d.bouton114.get_parent().get_child(0).text=="CHRONOS   /   137")
	for service in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(root.get_node(service).controle().is_empty())
	assert(e.programmes.size()==3 and e.autorise() and e.acces.is_visible_in_tree())
	e.acces.pressed.emit()
	var panneau=e.panneau
	var et=e.corps
	e.rng.seed=177
	# Un carnet 135 sans pistes reste lisible et son historique est conservé.
	et.carnet=["ancienne séance"]
	et.dernier=Time.get_datetime_string_from_system().left(16)
	assert(et.sauver())
	et.charger()
	assert(not et.bloque and not et.moteur.libre)
	panneau.ouvrir_etude("École")
	var creer=panneau.cours.get_children().back()
	assert(creer.text=="Créer de zéro")
	panneau.pause.pressed.emit()
	creer.pressed.emit()
	assert(not et.forcee and not e.actif)
	panneau.pause.pressed.emit()
	creer.pressed.emit()
	assert(et.forcee)
	for i in 14:et.avancer(e,et.dernier)
	assert(et.jours==1 and not et.forcee and et.carnet.back()=="ancienne séance")
	var retenu=et.moteur
	assert(retenu.libre and "6/6" in et.carnet.front())
	for ligne in retenu.lignes:
		assert(ligne[0] not in ["haut.L","attaque.L","coupe.R","pointe.R","bassin","DEF-thigh.L","buste"])
	for theme in ["Marche","Sabres","Garde","Repos","Sourire"]:
		panneau.lecon(theme)
		for j in 9:panneau._process(.05)
		assert(panneau.modele.moteur==retenu)
	panneau.ouvrir_etude("Code")
	assert("Création libre" in panneau.texte.text and "Frappe •" in panneau.texte.text)
	panneau.ouvrir_etude("Os")
	panneau.filtrer("")
	assert(panneau.choix_os.size()==1047)
	panneau.journal(false)
	for nom in ["B2","212","Ahsoka"]:
		panneau.boutons[nom].pressed.emit()
		assert(is_instance_valid(panneau.modele))
		panneau._process(.02)
		assert("Au Temple" in panneau.texte.text)
	var sauvegarde=Ecole.new()
	sauvegarde.charger()
	assert(not sauvegarde.bloque and sauvegarde.moteur.source()==retenu.source())
	# Des dates inversées, valeurs hors limites et charges inattendues sont refusées.
	e.suivant=1
	var demande=e.demande()
	var ctx=JSON.parse_string(demande.messages[1].content)
	assert(ctx.compagnon134=="Ahsoka" and ctx.creation137 and not ctx.has("programme"))
	var brouillon=Libre.attaque(e.rng)
	for i in 5:
		var mauvais=brouillon.duplicate(true)
		match i:
			0:mauvais.poses[1][0]=0
			1:mauvais.poses[1][9]=900
			2:mauvais.poses[1].pop_back()
			3:mauvais.poses[1][13]="script"
			4:mauvais.script="inconnu"
		e.reponse("Ahsoka",JSON.stringify(mauvais),true)
		assert(not et.proposition and et.moteur==retenu)
	e.reponse("Ahsoka",JSON.stringify(brouillon),true)
	assert(et.proposition and et.moteur==retenu)
	et.forcee=true
	et.avancer(e,et.dernier)
	et.avancer(e,et.dernier)
	var candidat=et.essais[1].programme
	assert(candidat.libre.origine=="Qwen" and et.moteur==retenu)
	assert(JSON.stringify(candidat.libre.pistes.frappe)==JSON.stringify(brouillon))
	assert(not et.proposition and et.retour.has("touches"))
	# Injecter un geste immobile. Il ne doit pas obtenir de points de contact valides.
	var fixe=candidat.libre.pistes.frappe.poses[0]
	for p in candidat.libre.pistes.frappe.poses:
		for j in range(1,p.size()):p[j]=fixe[j]
	assert(not et.mesurer(candidat).ok)
	e._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert(not et.banc and not et.essais and et.moteur==retenu)
	# Une sauvegarde de poses détériorée ne doit pas être écrasée.
	var data=JSON.parse_string(FileAccess.get_file_as_string(et.FICHIER))
	data.creation137.marche.poses[0][1]=500
	var fichier=FileAccess.open(et.FICHIER,FileAccess.WRITE)
	fichier.store_string(JSON.stringify(data))
	fichier.close()
	var temoin=FileAccess.get_sha256(et.FICHIER)
	var mauvais_carnet=Ecole.new()
	mauvais_carnet.charger()
	assert(mauvais_carnet.bloque and not mauvais_carnet.sauver() and FileAccess.get_sha256(et.FICHIER)==temoin)
	panneau.fermer()
	d.stop()
	assert(not e.autorise())
	print("ATELIER_137_OK ",et.carnet.front())
	quit()
