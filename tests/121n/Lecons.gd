extends SceneTree

func _initialize():
	var lab=load("res://ovni/Atelier109.gd").new()
	var champ=TextEdit.new()
	var choix=OptionButton.new()
	for nom in lab.parcours.LOGIQUES:choix.add_item(nom)
	for sujet in lab.parcours.SUJETS.values():
		champ.clear()
		lab.exemple121m(champ,choix,sujet)
		assert(choix.selected==3 and champ.text.contains(sujet[3]))
		champ.text="ma note"
		lab.exemple121m(champ,choix,sujet)
		assert(champ.text=="ma note")
	for i in range(3):
		var r=lab.parcours.evaluer(choix.selected,i)
		assert(r.bons==r.total)
		print(r.bons,"/",r.total)
	var profil={"questions":{"tir":{"exemples":[{"source":"Combat 46","version":1,"nombre":4,"occasions":34,"detail":"blocages"}],"texte":"prive"}},"batailles":[{"combat":46},{"combat":47}]}
	var bilan=lab.revue121m(profil)
	assert(bilan.combats[0].rappels.size()==1 and bilan.combats[1].rappels.is_empty())
	assert(not str(bilan).contains("prive"))
	var lignes=lab.revue121n([{"id":48,"victoire":true,"compte":{"pistolet_ok":8,"trajet":0}}],[{"combat":48,"replis":2}])
	assert(lignes[0].issue=="indisponible" and lignes[0].replis==null)
	assert(lignes[1].issue=="victoire" and lignes[1].impacts==8 and lignes[1].replis==2)
	assert(lignes[1].trajets==0 and lignes[1].parois==null)
	assert(lab.resume121n(lignes[1]).contains("parois ?"))
	assert(lab.parcours.SUJETS.has("repli"))
	print("OK 121n")
	champ.free()
	choix.free()
	lab.free()
	quit()
