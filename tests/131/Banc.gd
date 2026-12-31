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
	func entre_parties109b():return false
	var bouton_tactique121i=Button.new()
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
	var prochaine121i=0
	var tentative121i={}
	var parcours={"actif":true,"bataille":{"ms":1234},"etat":"avis en attente"}
	func garde121i():return ""
func _initialize():run.call_deferred()
const G=preload("res://atelier128/Galerie.gd")
const C=preload("res://atelier131/Compagnons.gd")
const P=preload("res://atelier131/Projet.gd")
class Acteur extends Node:
	var plan={"regles":{"avant":true}}
func envoyer(g,lignes):
	var charge=g.studio131.demander(g,false,{})
	var ctx=JSON.parse_string(charge.messages[1].content)
	assert(g.recevoir(JSON.stringify({"actions":lignes}),1100+g.numero,ctx))
	print("ETAPE ",g.studio131.phase," ",g.studio131.resume)
	return ctx
func run():
	if OS.get_environment("BANC_131")!="1" or not OS.has_feature("linux") or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://banc131")):
		quit(2)
		return
	var d=Sonde.new()
	var a=Atelier.new()
	root.add_child(d)
	d.add_child(a)
	d.atelier109=a
	a.cle_i="simulation131"
	var s=preload("res://examen127/Examen.gd").new()
	root.add_child(s)
	s.set_process(false)
	s.a=a
	s.diag=d
	var g=G.new()
	s.g=g
	g.service=weakref(s)
	g.dossier="user://banc131/"
	g.ouvrir()
	s.vue=preload("res://atelier128/Vue.gd").new()
	s.add_child(s.vue)
	s.vue.initialiser(s)
	s.vue.ouvrir()
	s.repos130h=0
	assert(s.vue.lancer131.text=="Créer de zéro")
	for taille in ["0.5","1.5"]:
		s.vue.lancer131.pressed.emit()
		s.req.livrer({})
		s.req.livrer({"status":"ok"})
		assert(s.req.message=="")
		s.req.livrer({"data":[{"id":"qwen2.5-"+taille+"b-instruct-q4_k_m.gguf"}]})
		if taille=="0.5":assert(not s.req and "1,5B" in s.etat)
	assert(not g.studio131.profil({"data":[{"id":"Qwen-1.5b","meta":{"n_params":400000000}}]}))
	var charge=JSON.parse_string(s.req.message)
	assert(charge.has("grammar") and not a.cle_i in str(charge))
	s.req.livrer({"choices":[{"message":{"content":JSON.stringify({"actions":["1: Initier la mission"]})}}]})
	assert(g.refus and not g.liste)
	var ctx=envoyer(g,["monde|Crique|12|14","depart|1|1","mission|Phares|Rejoins le quai","but|Quai|atteindre|10|11|1","decor|Fort|mur|1|1|2|2|jade","ennemi|Guetteur|garde|19|8|1"])
	assert(ctx.has("a_corriger") and g.studio131.phase=="equipage" and not g.liste and g.studio131.lecons.size()>1)
	var copie=G.new()
	copie.dossier=g.dossier
	copie.ouvrir()
	assert(copie.studio131.phase=="equipage" and copie.studio131.chantier.nom=="Crique")
	copie.bib.liberer()
	var equipage=["compagnon|Ambre|B2|1|1|9|3|3","si|pv|<|2|reculer","si|distance|<=|3|tirer","sinon|suivre","talent|Soin|1|+","compagnon|Nacre|212|5|3|9|4|1","si|distance|>|6|approcher","sinon|tirer","talent|Charge|2|1 impact"]
	envoyer(g,equipage)
	assert(g.refus and not g.liste)
	equipage[4]="talent|Soin|1|2 vie"
	ctx=envoyer(g,equipage)
	assert(ctx.has("a_corriger") and not g.refus and g.liste.size()==1)
	assert(g.active.fini and g.studio131.temple.size()==2 and g.studio131.trace.decisions>0)
	var code=g.studio131.temple.B2
	assert(C.choisir(code,{"pv":1,"distance":1})==2)
	assert(C.choisir(code,{"pv":8,"distance":1})==3)
	assert(C.choisir(code,{"pv":8,"distance":8})==5)
	var compagnon=C.new()
	var acteur=Acteur.new()
	compagnon.poser(acteur,code,{"pv":1,"distance":1})
	assert(acteur.plan.regles.toujours.faire=="reculer")
	compagnon.restaurer()
	assert(acteur.plan.regles.avant)
	acteur.free()
	compagnon.free()
	var v1=JSON.stringify(g.active)
	assert(P.tester(g.active)==g.studio131.trace)
	envoyer(g,["decor|obstacle|Mur|mur|0|0|12|14|jade"])
	assert(g.refus and v1==JSON.stringify(g.active))
	envoyer(g,["profil|ami1|7|3|3"])
	assert(g.liste.size()==2 and g.active.version==2 and not g.refus)
	assert(g.noter({"type":"bug","carte":g.active.id,"version":2,"retour":"case encombrée"}))
	assert(g.studio131.phase=="evolution")
	s.vue.derniere()
	s.vue.section(1)
	s.vue.changer131()
	assert(not g.studio131.actif)
	s.vue.changer131()
	assert(g.studio131.actif)
	var chemin=g.exporter([],[])
	var doc=JSON.parse_string(FileAccess.get_file_as_string(chemin))
	assert(doc.format=="Examen-Alina-131" and doc.atelier131.banc.decisions>0)
	var relu=G.new()
	relu.dossier=g.dossier
	relu.ouvrir()
	assert(relu.active.version==2 and relu.studio131.lecons==g.studio131.lecons and relu.studio131.phase=="evolution")
	relu.bib.liberer()
	s.vue.section(0)
	s.vue.basculer()
	assert(not s.vue.partie.visite)
	s.vue.clore()
	d.stop=true
	s.demander130()
	assert(not s.req)
	print("BANC_OK • 1,5B • corrections • versions • Temple • STOP • ",g.studio131.trace)
	d.bouton_tactique121i.free()
	g.bib.liberer()
	s.queue_free()
	d.queue_free()
	await process_frame
	quit()
