extends SceneTree
# Test facultatif du serveur local Qwen 1,5B sur profil vierge sans connexion au profil du joueur.
const G=preload("res://atelier128/Galerie.gd")
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux") or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://modele131")):
		quit(2)
		return
	var g=G.new()
	g.dossier="user://modele131/"
	g.ouvrir()
	var s=g.studio131
	var req=HTTPRequest.new()
	root.add_child(req)
	req.timeout=300
	assert(req.request("http://127.0.0.1:18770/v1/models")==OK)
	var model=await req.request_completed
	var id=JSON.parse_string(model[3].get_string_from_utf8()).data[0].id
	print("MOTEUR ",id)
	assert(s.profil(JSON.parse_string(model[3].get_string_from_utf8())))
	for i in 7:
		var charge=s.demander(g,false,{})
		charge.seed=6123+i
		var contexte=JSON.parse_string(charge.messages[1].content)
		print("REQUETE ",i," ",s.phase," ",charge.messages[1].content.left(320))
		assert(req.request("http://127.0.0.1:18770/v1/chat/completions",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(charge))==OK)
		var retour=await req.request_completed
		var texte=retour[3].get_string_from_utf8()
		assert(retour[1]==200,texte.left(400))
		var reponse=JSON.parse_string(texte)
		var brut=reponse.choices[0].message.content
		print("REPONSE ",brut.left(700))
		assert(g.recevoir(brut,1000+i,contexte))
		print("BILAN ",s.resume," ",s.trace," ",s.lecons.slice(-3))
		if s.dernier and (s.phase=="terrain" or i>=4):break
	assert(s.dernier and s.trace.decisions>0 and s.trace.talents>0)
	print("MODELE_OK ",s.dernier.nom," ",s.dernier.version," ",s.phase)
	g.bib.liberer()
	quit()
