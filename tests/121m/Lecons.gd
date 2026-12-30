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
	print("OK 121m")
	champ.free()
	choix.free()
	lab.free()
	quit()
