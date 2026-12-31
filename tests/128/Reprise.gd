extends SceneTree
func _initialize():run.call_deferred()
func run():
	await process_frame
	var g=root.get_node("ExamenLibre127").g
	assert(not g.erreur,g.erreur)
	assert(g.cartes.size()==4 and g.liste.size()==5 and g.favoris.size()==1)
	assert(g.cartes.alpha.version==2 and g.mesures.attente.is_empty())
	var p=g.cartes.alpha
	var j=preload("res://atelier128/Partie.gd").new(p)
	assert(j.jouer(j.heros.case) and j.bouclier==2)
	var modele=g.bib.charger(p.objets.u.modele)
	assert(modele and modele.find_children("*","AnimationPlayer",true,false))
	assert(g.bib.noms_packs(p.objets.nav.modele).size()==2)
	assert(g.bib.fiches[p.objets.u.matiere].categorie=="Tissus")
	assert(g.mesures.corrections(g.journal).size()==3)
	assert(g.recevoir(JSON.stringify({"note":"Reprise","actions":["carte|alpha|Banc A|ici","profil|u|8|5|2"],"demandes":[],"attendre":7200,"fini":true}),300))
	assert(g.active.version==3 and g.active.objets.u.profil[2]==2 and g.prochaine==7500,g.refus)
	assert(g.reprendre_version(p) and g.active.version==4 and g.active.objets.u.profil[2]==1 and g.liste.size()==7)
	print("REPRISE_OK • navigation et reprise de alpha v3 puis retour v2 → v4")
	quit()
