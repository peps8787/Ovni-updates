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
func run():
	var d=Sonde.new()
	var a=Atelier.new()
	root.add_child(d)
	d.add_child(a)
	d.atelier109=a
	a.cle_i="simulation130k"
	var s=preload("res://examen127/Examen.gd").new()
	root.add_child(s)
	s.set_process(false)
	s.a=a
	s.diag=d
	s.g=preload("res://atelier128/Galerie.gd").new()
	s.g.dossier="user://atelier130k/"
	DirAccess.make_dir_recursive_absolute(s.g.dossier)
	s.g.ouvrir()
	s.vue=preload("res://atelier128/Vue.gd").new()
	s.add_child(s.vue)
	s.vue.initialiser(s)
	s.vue.ouvrir()
	s.demander130()
	s.repos130h=0
	s.cycle()
	s.req.livrer({})
	s.req.livrer({"status":"ok"})
	var charge=JSON.parse_string(s.req.message)
	s.req.livrer({"choices":[{"message":{"content":charge.messages[1].content}}]})
	assert(s.g.active.fini)
	print("DEMANDE ",s.etat," ",s.g.active.fini)
	for i in 5:
		var ancien=s.g.active.id
		s.vue.locale130k()
		assert(s.g.active.id!=ancien and s.g.active.fini)
		print("CARTE ",s.g.active.id," ",s.g.active.depart)
	s.vue.basculer()
	assert(not s.vue.partie.visite)
	print("LOCALE ",s.etat," ",s.vue.partie.visite)
	var c=preload("res://temple130k/Reflexion.gd").new()
	a.requete121i=a.requete_i(s)
	a.tentative121i={"envoi":1,"motif":"avis périmé"}
	c.observer(s,a.parcours)
	a.requete121i.livrer({"choices":[{"message":{"content":JSON.stringify({"avis":"garde","raison":"danger"})}}]})
	assert("garde (danger)" in c.dernier)
	print("AVIS ",c.dernier)
	d.stop=true
	s.demander130()
	assert(not s.req)
	print("STOP ",s.req)
	d.bouton_tactique121i.free()
	s.queue_free()
	d.queue_free()
	await process_frame
	quit()
