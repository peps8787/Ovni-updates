extends SceneTree
# Le lanceur et le menu restent ceux du démarrage pendant Mise facile.
class Local extends "res://ovni/Depart.gd":
	var dossier: String
	var recus: Array = []
	func _telecharger(url: String) -> PackedByteArray:
		if url.begins_with(API):
			return FileAccess.get_file_as_bytes(dossier+"/page"+url.get_slice("&page=",1)+".json")
		assert(url.begins_with(SOURCE) and url.ends_with("/Retour-109j.zip"))
		recus.append(url.get_file())
		return FileAccess.get_file_as_bytes(dossier+"/Retour-109j.zip")

func _initialize():
	run.call_deferred()

func run():
	await process_frame
	var args = OS.get_cmdline_user_args()
	var menu = root.get_node("DiagnosticTemple47")
	var secours = root.get_node("SecoursAtelier109k")
	var avant = menu.get_script().source_code.sha256_text()
	assert(menu.integre() and not menu.actif)
	var d = Local.new()
	d.dossier = args[0]
	root.add_child(d)
	var page = 1
	while true:
		var data = JSON.parse_string(FileAccess.get_file_as_string(d.dossier+"/page%d.json"%page))
		for v in data:
			for a in v.assets:
				# Même sans cache pour les paquets écartés, ils ne doivent pas revenir.
				if not a.name.begins_with("109l-") and not a.name.begins_with("109m-") and not a.name.begins_with("109n-") and a.name!="Retour-109j.zip":
					d.prefs.set_value(d.cible,a.digest.trim_prefix("sha256:"),"ancienne version")
		if data.size()<100:break
		page+=1
	d.choix.set_pressed_no_signal(true)
	await d._verifier()
	var reprise = args[1]=="reprise"
	assert(d.nombre==(0 if reprise else 1))
	assert(d.recus==([] if reprise else ["Retour-109j.zip"]))
	if reprise:assert(d.statut.text=="Jeu à jour")
	var disque = FileAccess.get_sha256("res://ovni/Diagnostic47.gd")
	assert(disque=="54d9b57aab73206d1aa1ad54ee1a5e21e6207d8150743e9a46b0cb46b6af11b4")
	secours.actualiser()
	assert(not secours.bouton.visible)
	if avant!=disque:
		assert(not menu.integre() and not menu.actif)
		assert(secours.controle().get("relancer")=="109j" and not secours.copier())
		if d.has_method("verifier_relance"):
			assert(d.get("relance_requise") and d.choix.disabled)
			assert(d.get("jouer").text=="Fermer le jeu")
	else:
		assert(menu.integre())
		assert(menu.SCRIPTS70["res://ovni/Atelier109.gd"]==FileAccess.get_sha256("res://ovni/Atelier109.gd"))
		for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
			assert(root.get_node(nom).controle().get("avant")==null)
	d.compteur += 1
	Engine.time_scale = 100.0
	await create_timer(6.5).timeout
	print("RETOUR_OK ",d.statut.text)
	quit()
