extends SceneTree
# Doubles du menu, du relais et du modèle. Les données de test ne sont pas distribuées.
class Sonde extends Node:
	var atelier109
	var acces109
	var prive79=false
	var stop=false
	var choix71=false
	var profil70=1
	var demande70
	var amorce72
	var charge75=false
	func ouvert60():return not stop
	func verifier68():return not stop

class Requete extends Node:
	signal request_completed(resultat,http,headers,body)
	var timeout
	var message
	func cancel_request():pass
	func request(_u,_h=[],_m=0,corps=""):
		message=corps
		return OK
	func livrer(d):request_completed.emit(OK,200,[],JSON.stringify(d).to_utf8_buffer())

class Atelier extends Node:
	var liste
	var visible=false
	var ferme=false
	var memoire={"bloque":false,"d":{"combats":[],"journal":[]}}
	var cle_i=""
	var auto121i=true
	var actif=false
	var demande_c
	var association_i
	var requete121i
	var ticket_i=""
	var duo117
	var chaud=false
	func surchauffe():return chaud
	func requete_i(parent):
		var r=Requete.new()
		parent.add_child(r)
		return r
	func envoyer_i(_r,_n,_c):return OK
	func verifier_i(_h,_b,_n,_c):return {"etat":"pret"}

var g
var b
var s
var ext
var tmp
var refs={}
func _initialize():run.call_deferred()

func importer(n,mode,pack=""):
	b.commencer(n,mode,pack)
	assert(b.depot,b.bilan)
	while b.depot:b.avancer(g)
	print(b.bilan)
	for f in b.fiches.values():refs[f.nom.get_file()]=f

func reponse(actions,note="Essai du banc",fini=true):
	return JSON.stringify({"note":note,"actions":actions,"demandes":[],"attendre":600,"fini":fini})

func plan(actions,fini=true):
	assert(g.recevoir(reponse(actions,"Essai du banc",fini),100,{"simulation":true}))
	assert(not g.refus,g.refus)

func run():
	await process_frame
	await process_frame
	tmp=OS.get_cmdline_user_args()[0]
	s=root.get_node("ExamenLibre127")
	ext=root.get_node("BibliothequeAlina128")
	g=s.g
	b=g.bib
	assert(g.active.id=="temoin" and g.numero==1 and s.vue.g==s.g)
	assert("condition|" in g.demande({}).messages[0].content)
	root.get_node("MemoireAlina129").set_process(false)
	var d=Sonde.new()
	d.name="DiagnosticTemple47"
	root.add_child(d)
	var a=Atelier.new()
	d.atelier109=a
	d.add_child(a)
	s.delai=0
	s._process(.4)
	s.ouvrir()
	var v=s.vue
	v.basculer()
	assert(v.partie.get_script().resource_path=="res://examen127/Partie.gd")
	v.toucher(Vector2i(2,1))
	assert(v.partie.fin.begins_with("Mission réussie"))
	v.basculer()
	v.fermer()
	ext.ouvrir()
	var r=ext.rayon
	assert(r.visible)
	r.saisir()
	r.nom_pack.text="Prototypes"
	r.editeur.text="func calcul(x):\n\treturn x + 3\nvar secret = 42"
	r.ajouter_code()
	while b.depot:b.avancer(g)
	assert(b.fiches.size()==1)
	var code=b.fiches.keys()[0]
	assert("calcul" in b.page(code,1).texte_non_executable and not "42" in b.page(code,1).texte_non_executable)
	b.commencer(tmp+"/refus.zip","zip")
	assert(not b.depot and "refusé" in b.bilan,b.bilan)
	importer(tmp+"/ressources","dossier","Prototypes")
	var perso=refs["Commandant.glb"]
	assert(perso.type=="modèle" and perso.animations.size()==16 and perso.os.size()==55 and perso.triangles==50528)
	assert(perso.dependances.size()==15)
	print("Commandant • ",perso.triangles," triangles, ",perso.os.size()," os, ",perso.animations.size()," animations")
	assert(refs["bleu.tres"].type=="matériau")
	assert(refs["forme.obj"].triangles==2 and refs["forme.obj"].dependances.size()==2)
	assert(refs["inconnu.xyz"].type=="isolé" and refs["ressource.tscn"].type=="isolé" and refs["test.gd"].type=="code")
	assert(refs["manque.gltf"].type=="isolé")
	importer(tmp+"/pack.zip","zip")
	assert(refs["triangle.gltf"].triangles==1 and refs["code.py"].type=="code")
	var image=refs["texture.jpg"]
	assert(image.palette.size()==9 and image.analyse_image.contraste>0)
	assert(refs["primitives.tscn"].triangles==12)
	importer("OVNI","jeu")
	var avion=refs["NavetteV188.glb"]
	var terrain=refs["iska.glb"]
	assert(avion.triangles>0 and terrain.triangles>0)
	var total=b.fiches.size()
	assert(b.extrait(0,2)[0][3]=="modèle" and b.extrait(0,2)[1][3]=="texture")
	var vu={}
	for i in 200:
		for f in b.extrait(i,2):vu[f[0]]=true
	assert(vu.size()==total)
	importer("res://models/NavetteV188.glb","fichier","Prototypes")
	assert(b.fiches.size()==total and b.doubles==1 and b.noms_packs(avion.id).size()==2)
	r.explorer()
	r.ouvrir_fiche(r.ids.find(perso.id))
	r.previsualiser()
	await process_frame
	assert(r.zone.visible and r.support.get_child_count()==1)
	assert(r.support.find_children("*","AnimationPlayer",true,false)[0].is_playing())
	print("Panneau ",r.size," • emprise minimale ",r.get_combined_minimum_size())
	assert(r.get_combined_minimum_size().x<=1440)
	r.fermer()
	# Essai du chemin 127 jusqu'à /chat/completions, sans aucun accès réseau.
	a.cle_i="cle-interne-de-test"
	a.chaud=true
	s.cycle()
	assert(not s.req)
	a.chaud=false
	s.cycle()
	s.req.livrer({})
	s.req.livrer({"status":"ok"})
	assert("bibliotheque" in s.req.message and not a.cle_i in s.req.message)
	s.req.livrer({"choices":[{"message":{"content":reponse(["carte|alpha|Banc A|vide","depart|1|1","mission|A|Tenir","but|b|A|survivre|1|1|3","decor|sol|Fond|salle|0|0|24|16|jade","modele|sol|"+terrain.id+"|0|fixe","decor|nav|Transport|navette|4|3|3|3|azur","modele|nav|"+avion.id+"|90|auto","groupe|u|Essai|ami|assaut|5|4|4|1","formation|u|5,4/6,4","trajet|u|7,4/7,6","modele|u|"+perso.id+"|0|auto","matiere|u|"+image.id,"debarquer|u|nav","talent|u|Test de capacité|1|6 degats","classer|"+image.id+"|Tissus","etudier|"+code+"|1","programme|charge|Charge|2|2|tour|1|$stock 1 + =stock $stock protection","idee|aile|Voler|Simulation aérienne"])},"finish_reason":"stop"}]})
	assert(g.active.id=="alpha",g.refus)
	assert("calcul" in g.demande({}).messages[1].content)
	assert(b.fiches[image.id].categorie=="Tissus")
	g.court=true
	assert("matiere|" in g.demande({}).messages[0].content)
	g.court=false
	s.ouvrir()
	v.basculer()
	await process_frame
	assert(v.relief and v.partie and v.partie.p.id=="alpha")
	v.passer()
	assert(v.partie.unites[1].profil[2]==6)
	assert(v.partie.bouclier==1 and v.partie.departs and v.partie.unites.size()==3)
	assert(v.relief.volumes.find_children("*","AnimationPlayer",true,false).size()==2)
	v.passer()
	v.passer()
	assert(v.partie.fin.begins_with("Mission réussie"))
	v.retenir()
	v.retour.text="Comparaison du banc"
	v.noter()
	plan(["correction|a|Revoir le trajet|Détour","trajet|u|8,4/8,5","correction|b|Doser la charge|Difficulté","programme|charge|Charge|2|2|tour|1|2 protection","correction|c|Revoir la portée|Portée excessive","profil|u|8|4|1"])
	assert(g.active.version==2 and v.partie.p.version==1)
	assert(g.mesures.attente.size()==1)
	for i in 25:g.mesures.pas(g)
	assert(g.dernier_rejeu.has("apres") and g.dernier_rejeu.apres.tours==3)
	assert(g.dernier_rejeu.individuelles.size()==3 and g.dernier_rejeu.individuelles["2"].has("apres"))
	v.basculer()
	v.derniere()
	v.section(2)
	plan(["carte|beta|Autre|vide","depart|0|0","mission|B|Avance","but|fin|B|atteindre|1|0|1","reprendre|p|alpha|charge|1|2"])
	v.derniere()
	v.basculer()
	v.toucher(Vector2i(1,0))
	assert(v.partie.fin.begins_with("Mission réussie"))
	v.basculer()
	plan(["carte|batiment|Bâtiment|temple"],false)
	assert(g.active.temple.lignes==4826 and g.active.objets.size()>0)
	v.derniere()
	v.basculer()
	assert(v.partie.visite)
	v.passer()
	v.basculer()
	assert(g.recevoir(reponse(["programme|x|Inconnu|1|2|tour|1|systeme"],"Hors langage",false),101))
	assert(g.refus and g.idees.back().intention=="Hors langage")
	s.cycle()
	d.stop=true
	s.delai=0
	s._process(.4)
	assert(not s.req and not v.visible)
	d.stop=false
	var refus=g.construire(JSON.parse_string(reponse(["carte|mur|Collision|vide","depart|1|1","decor|o|Obstacle|mur|1|1|1|1|jade"],"Blocage",false)),111)
	assert("bloqué" in refus.erreur)
	var chute=g.construire(JSON.parse_string(reponse(["carte|perte|Défaite|vide","depart|1|1","mission|Survie|Tenir","but|b|Fin|survivre|1|1|2","groupe|e|Adversaire|ennemi|assaut|2|1|1|0","profil|e|6|2|30"])),112)
	var bataille=preload("res://atelier128/Partie.gd").new(chute.plan)
	assert(bataille.jouer(bataille.heros.case) and bataille.fin.begins_with("Défaite"))
	var chemin=s.exporter()
	assert(chemin)
	var doc=JSON.parse_string(FileAccess.get_file_as_string(chemin))
	assert(doc.corrections_experimentales.size()==3 and doc.cartes.size()==4 and doc.versions_retenues.size()==1)
	assert(doc.bibliotheque.size()==total and doc.packs.size()==3)
	print("BANC_OK • ",doc.bibliotheque.size()," ressources • ",doc.cartes.size()," cartes • ",g.liste.size()," versions")
	quit()
