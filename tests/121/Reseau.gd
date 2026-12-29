extends SceneTree
const N=preload("res://ovni/NeuronesAlina.gd")
const S={"zone":"parvis","amis":12,"ennemis":5,"groupe":4,"energie":85.,"pv":85.}

func _initialize():run.call_deferred()

func run():
	var n=N.new()
	assert(n.valide(n.cerveau))
	var original=n.risque(S,"garde")
	# Mêmes observations et options. Seuls les poids du réseau initial changent.
	for signe in [1.,-1.]:
		var essai=N.new()
		for j in 8:
			essai.cerveau.W1[j].fill(0.)
			essai.cerveau.b1[j]=0.
			essai.cerveau.W1[j][0]=signe
			essai.cerveau.W1[j][1]=-signe
			essai.cerveau.W2[j]=1.
		essai.cerveau.b2=0.
		essai.pilote.percevoir(essai,S,4.,false,0.)
		assert(essai.decider("Action",{"garde":0.,"assaut":0.})==("assaut" if signe>0. else "garde"))
		assert(essai.decider("Arme",{"sabre":0.,"pistolet":0.})==("pistolet" if signe>0. else "sabre"))
		assert(essai.decider("Formation",{"flancs":0.,"protection":0.})==("flancs" if signe>0. else "protection"))
		assert(essai.decider("Action",{"repli":0.})=="repli")
	assert(is_equal_approx(original,n.risque(S,"garde")))
	for i in 2010:n.apprendre(S,n.ACTIONS[i%5],i%3==0)
	assert(n.cerveau.memoire.size()==2000 and n.cerveau.ecarts.size()==200 and n.observations==2010)
	assert(n.effectifs==[400,400,400,400,400])
	assert(n.sauver())
	var lu=N.new()
	assert(lu.observations==2010 and is_equal_approx(lu.risque(S,"garde"),n.risque(S,"garde")))
	assert(not n.Pilotage.valide({"flancs":[2.]}))
	assert(not n.Pilotage.valide({"flancs":[0.,0.,0.,0.,0.,0.,NAN]}))
	assert(not n.Pilotage.valide({"inconnu":[0.,0.,0.,0.,0.,0.,0.]}))
	assert(not n.Pilotage.valide({"garde":[0.,0.,0.,0.,0.,0.,.401]}))
	var f=FileAccess.open(N.SAUVEGARDE,FileAccess.WRITE)
	f.store_string("{}")
	f.close()
	n.apprendre(S,"assaut",true)
	assert(not n.sauver())
	var invalide=N.new()
	assert(invalide.lecture_seule and not invalide.sauver() and FileAccess.get_file_as_string(N.SAUVEGARDE)=="{}")
	print("RESEAU_OK ",original)
	quit()
