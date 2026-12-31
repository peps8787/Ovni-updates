extends "res://Banc.gd"

func run():
	await process_frame
	await process_frame
	s=root.get_node("ExamenLibre127")
	g=s.g
	b=g.bib
	root.get_node("MemoireAlina129").set_process(false)
	var d=Sonde.new()
	d.name="DiagnosticTemple47"
	root.add_child(d)
	var a=Atelier.new()
	d.atelier109=a
	d.add_child(a)
	s.delai=0
	s._process(.4)
	for f in b.fiches.values():refs[f.nom.get_file()]=f
	var cube=refs["primitives.tscn"]
	var corps=refs["Commandant.glb"]
	s.etat="Termux • connexion 13, HTTP 0 • nouvel essai automatique"
	s.prochain=1234
	var ext130=root.get_node("BibliothequeAlina128")
	ext130._process(.5)
	assert(g.repli and g.incident_relais==1234)
	assert("courte étape" in g.demande({}).messages[0].content)
	s.etat=""
	assert(g.construire(JSON.parse_string(reponse(["carte|crime|Refus|vide","but|b|Fin|libre|2|2|1","condition|b|1 vie"],"Contrôle",false)),111).has("erreur"))
	assert(g.construire(JSON.parse_string(reponse(["carte|grand|Refus|vide","taille|99999|99999"],"Contrôle",false)),111).has("erreur"))
	# Relecture fidèle d’un premier brouillon de Qwen Linux, avec des espaces dans la clé.
	var nombre=g.liste.size()
	var ancien=g.active
	assert(g.recevoir('{"actions": [], "attendre": 0, "demandes": [], "fini": false, "note": "Il semble que la carte a été générée avec succès. Veuillez me donner une nouvelle instruction ou une nouvelle carte pour commencer."}',123,{"relecture_qwen_pack":true}))
	assert(g.liste.size()==nombre and g.active==ancien and g.reflexion and g.prochaine==183)
	assert("reflexion_sans_action" in g.demande({}).messages[1].content)
	s.ouvrir()
	s.vue.section(1)
	s.vue.fermer()
	print("REFLEXION_OK • aucune carte fantôme")
	var brut='{"actions":["carte|test map à Lina|test map à Lina|vide","depart|0|0"],"attendre":1,"demandes":["Qu\'est-ce qu\'il y a sur cette carte ?"],"fini":false,"note":"10"}'
	assert(g.recevoir(brut,100,{"relecture_qwen":true}))
	assert(not g.reflexion and not g.refus and g.active.id=="test_map_à_Lina" and g.active.depart==[0,0])
	s.ouvrir()
	s.vue.essayer_libre()
	assert(s.vue.immersion.jeu.visite)
	for i in 12:await physics_frame
	s.vue.immersion.fermer()
	s.vue.fermer()
	print("BROUILLON_QWEN_OK")
	var commandes=["carte|libre|Banc libre|vide","taille|56|36","depart|2|5","mission|A|Avance","decor|o|Cube|mur|2|3|1|1|jade","modele|o|"+cube.id+"|0|fixe","espace|o|2.5|0|3.5|0|1","groupe|a|Appui|ami|guide|5|3|1|0","conduite|a|5","modele|a|"+corps.id+"|0|auto","but|b|Fin|libre|2|1|1","condition|b|tour 4 >= pv 0 > et"]
	plan(commandes)
	assert(not g.repli)
	print("LANGAGE_OK ",g.active.largeur," x ",g.active.hauteur)
	var avant=g.active
	s.ouvrir()
	var v=s.vue
	v.libre130.pressed.emit()
	var monde=v.immersion
	assert(monde and monde.terrain.triangles==12)
	assert(monde.corps["a#0"].find_children("*","AnimationPlayer",true,false).size()==1)
	var touche=InputEventScreenTouch.new()
	touche.position=Vector2(120,450)
	touche.pressed=true
	monde._gui_input(touche)
	var drag=InputEventScreenDrag.new()
	drag.position=Vector2(120,360)
	drag.relative=Vector2(0,-90)
	monde._gui_input(drag)
	assert(monde.curseur==Vector2.UP)
	for i in 145:await physics_frame
	print("MARCHE ",monde.pilote.position," ",monde.distance," nav ",monde.terrain.pret," ",monde.jeu.destinations)
	assert(monde.terrain.pret and monde.distance>.4 and monde.pilote.position.z>=4.)
	assert(monde.jeu.destinations.has("a#0") and monde.trajets.has("a#0"))
	a.chaud=true
	var t=monde.jeu.tour
	for i in 65:await physics_frame
	assert(monde.jeu.tour==t)
	a.chaud=false
	plan(["carte|libre|Banc libre|ici","condition|b|tour 5 >"])
	v.ajout()
	assert(monde.jeu.p.version==1 and v.version==avant)
	for i in 135:await physics_frame
	assert(monde.jeu.fin.begins_with("Mission réussie"))
	monde.fermer()
	var resultat=g.mesures.libres[g.mesures.cle(avant)]
	assert(resultat.victoires==1 and resultat.incidents>0)
	print("COLLISION_OK ",resultat)
	plan(["carte|hall|Essai hall|temple","hall|1|masquer","hall|2|2|2|2|1|1|1|45|#113355|1","inspecter|1"],false)
	assert("hall" in g.demande({}).messages[1].content)
	v.derniere()
	v.essayer_libre()
	for i in 70:await physics_frame
	assert(v.immersion.terrain.temple and v.immersion.terrain.solides.has("hall2"))
	print("HALL_OK ",v.immersion.terrain.solides.size())
	v.immersion.fermer()
	plan(["carte|tir|Banc tir|vide","depart|2|4","mission|B|Tir","but|b|Fin|eliminer|2|2|1","groupe|e|Cible|ennemi|assaut|2|2|1|0"])
	v.derniere()
	v.essayer_libre()
	v.immersion.tirer()
	for i in 70:await physics_frame
	assert(v.immersion.jeu.pertes==1 and v.immersion.jeu.fin.begins_with("Mission réussie"))
	v.immersion.fermer()
	var doc=JSON.parse_string(FileAccess.get_file_as_string(s.exporter()))
	assert(doc.essais_3d.size()==4 and doc.format=="Examen-Alina-130")
	assert(doc.corrections_experimentales[0].individuel.has("apres"))
	assert(doc.journal.any(func(e):return e.type=="tour3d" and e.positions_3d.has("joueur")))
	v.essayer_libre()
	d.stop=true
	s.delai=0
	s._process(.4)
	assert(not v.immersion and not v.visible)
	print("LIBRE_OK • tir, export, reprise et isolement")
	quit()
