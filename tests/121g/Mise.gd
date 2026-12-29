extends SceneTree
# Dans une copie de la 121c, profil de test. L'ancien menu est chargé.
class Local extends "res://ovni/Depart.gd":
	var adresse:String
	func _telecharger(url:String)->PackedByteArray:
		if url.begins_with(API):
			return FileAccess.get_file_as_bytes(adresse+"/page"+url.get_slice("&page=",1)+".json")
		assert(url.begins_with(SOURCE) and url.get_file() in ["121d-Alina.zip","121e-Alina.zip","121f-Alina.zip","121g-Alina.zip"])
		return FileAccess.get_file_as_bytes(adresse+"/"+url.get_file())
func _initialize():go.call_deferred()
func go():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre() and d.get_script().source_code.contains("CHRONOS   /   121c"))
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var n=d.atelier109.neurones120
	n.apprendre({"zone":"parvis","amis":20,"ennemis":7},"garde",false)
	assert(n.sauver())
	var h=FileAccess.get_sha256(n.SAUVEGARDE)
	var l=Local.new()
	root.add_child(l)
	l.adresse=OS.get_cmdline_user_args()[0]
	var page=1
	while true:
		var data=JSON.parse_string(FileAccess.get_file_as_string(l.adresse+"/page%d.json"%page))
		for v in data:
			for a in v.assets:
				if not a.name in ["121d-Alina.zip","121e-Alina.zip","121f-Alina.zip","121g-Alina.zip"]:
					l.prefs.set_value(l.cible,a.digest.trim_prefix("sha256:"),"version antérieure")
		if data.size()<100:break
		page+=1
	l.choix.set_pressed_no_signal(true)
	await l._verifier()
	print(l.nombre," ",l.statut.text)
	assert(l.nombre==4 and l.relance_requise and l.jouer.text=="Fermer le jeu" and not d.integre())
	for nom in ["SecoursAlina109","SecoursRecherche109g","SecoursAtelier109k"]:
		assert(not root.get_node(nom).controle().has("avant") and not root.get_node(nom).controle().has("nom"))
	assert(not d.verifier68() and d.verrou)
	assert(h==FileAccess.get_sha256(n.SAUVEGARDE))
	print("MISE_121C_121G_OK")
	quit()
