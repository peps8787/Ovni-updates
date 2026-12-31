extends SceneTree
# Commandes produites sur profil vierge par Qwen2.5 1,5B puis enregistrées
# telles quelles pour permettre une comparaison sans aléa ni serveur.
const TERRAIN=["monde|atelier258|30|20","depart|14|6","mission|tirer le bateau dans la tourb|consigne","but|victoire|survivre|7|30|6","decor|mur_épais|coffre|8|19|5|3|#FFCCB5","decor|tableau_français|pont|4|21|2|4|#FF99F2","decor|fenêtre_près_de_la_table|tour|6|7|2|3|#FF4CAB","ennemi|pirate_raideur|garde|8|5|2"]
const AMI=["compagnon|equipeuse|B2|4|6|5|8|2","si|distance|<=|20|approcher","sinon|attendre","talent|blessure|3|pv 17 == si 1 degats"]
const REVISION=["talent|ami1|patrouiller|6|1 protection 4 protection 5 protection 7 protection"]
const G=preload("res://atelier128/Galerie.gd")
const P=preload("res://atelier131/Projet.gd")
func _initialize():run.call_deferred()
func run():
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux") or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://combats131")):
		quit(2)
		return
	var g=G.new()
	g.dossier="user://combats131/"
	g.ouvrir()
	for lignes in [TERRAIN,AMI,REVISION]:
		var contexte=JSON.parse_string(g.studio131.demander(g,false,{}).messages[1].content)
		assert(g.recevoir(JSON.stringify({"actions":lignes}),1000,contexte) and not g.refus)
	var essai=g.studio131.comparaison
	print("ORIGINAL ",essai)
	assert(g.liste.size()==2 and essai.cas.size()==3 and not essai.recul)
	for tours in [6,12]:
		var a=0
		var b=0
		var nombre=0
		var baisses=0
		var hausses=0
		for role in ["garde","assaut","soutien","sniper","eclaireur"]:
			for n in ([1,2,3,4] if tours==6 else [4,8,12,16]):
				var v1=g.liste[0].duplicate(true)
				var v2=g.liste[1].duplicate(true)
				for p in [v1,v2]:
					p.objets.e7.role=role
					p.objets.e7.n=n
					p.objets.but1.n=tours
				var bilan=P.comparer(v1,v2,P.tester(v1),P.tester(v2))
				a+=bilan.avant
				b+=bilan.apres
				for c in bilan.cas:
					assert(c.avant.tours and c.apres.tours)
					baisses+=int(c.avant.gagne and not c.apres.gagne)
					hausses+=int(c.apres.gagne and not c.avant.gagne)
					nombre+=1
		assert(nombre==60 and a+hausses-baisses==b)
		print("COMBATS_OK • ",tours," tours • ",nombre," paires • avant ",a," • après ",b," • gains ",hausses," • reculs ",baisses)
	g.bib.liberer()
	quit()
