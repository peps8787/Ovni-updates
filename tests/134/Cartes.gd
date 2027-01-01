extends SceneTree
const Partie=preload("res://atelier128/Partie.gd")
func _initialize():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	for ordre in ["1","3"]:
		var plan={"largeur":12,"hauteur":6,"depart":[1,2],"mission":[],"ordre":[],"objets":{
			"ami":{"type":"groupe","role":"assaut","nom":"Appui","camp":"ami","tour":0,"x":2,"y":2,"n":1,"conduite":[ordre]},
			"cible":{"type":"groupe","role":"garde","nom":"Cible","camp":"ennemi","tour":0,"x":9,"y":2,"n":1}}}
		var j=Partie.new(plan)
		var u=j.unites[1]
		var cible=j.unites[2]
		j.tour=1
		j.agir(u)
		assert(u.case==Vector2i(3,2) and cible.pv==5)
		for k in 5:j.agir(u)
		assert(j.tirs.size()==1 and cible.pv==3)
		j.p.objets.ami.conduite=["0"]
		j.agir(u)
		assert(j.tirs.size()==1)
		j.p.objets.ami.conduite=["7"]
		j.heros.pv=10
		for k in 5:j.agir(u)
		assert(j.heros.pv==11 and j.essais.back().soin==1)
		j.heros.pv=0
		j.agir(u)
		assert(j.heros.pv==0)
		print("CARTE_OK ",ordre," ",j.tirs)
		plan.mission=["Essai","Tenir"]
		plan.ordre=["but"]
		plan.objets.but={"type":"but","mode":"survivre","n":5,"nom":"Renforts","x":4,"y":1}
		plan.objets.ami.conduite=["7"]
		plan.objets.ami.talent={"nom":"Protection","delai":1,"programme":["1","protection"]}
		var bilan=preload("res://atelier131/Projet.gd").tester(plan)
		print("TEST MISSION ",bilan)
		assert(not bilan.has("erreur") and bilan.decisions>0)
	quit()
