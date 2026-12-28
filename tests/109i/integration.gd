extends SceneTree
class Menu extends "res://ovni/Diagnostic47.gd":
	func entre_parties109b()->bool:return true
	func verifier68()->bool:return true
	func _ready():pass
	func _process(_dt):pass
	func _physics_process(_dt):pass
func _initialize():run.call_deferred()
func run():
	var m=Menu.new()
	root.add_child(m)
	m.add_child(m.opt61)
	assert(m.integre())
	m.rapide=Button.new()
	m.add_child(m.rapide)
	var a=load("res://ovni/Atelier109.gd").new()
	m.atelier109=a
	m.add_child(a)
	var ok=func():return true
	var sensor=[0]
	a.configurer(ok,ok,func():return sensor[0],ok,ok,ok,ok)
	var mode=OS.get_environment("MODE")
	if mode=="recover":
		await create_timer(1.0).timeout
		print("recover ",a.statut)
		assert(a.memoire.d.journal.size()==1)
		assert(a.ticket_disque_i().is_empty())
		print("PASS")
		quit()
		return
	if mode!="direct":
		a.ouvrir()
		a.afficher(16)
		a.saisie_i.text=OS.get_environment("PAIR")
		a.associer_i()
		await create_timer(0.35).timeout
		print(a.statut)
		if mode=="wrong":
			assert(a.cle_i.is_empty() and a.statut.contains("incorrect"))
			print("PASS")
			quit()
			return
		assert(a.cle_i!="")
		a.afficher(15)
	var f={"type":"defense","ms":10,"zone":"Temple","action":"assaut","pv":90,"energie":30,"amis":1,"ennemis":2,"groupe":1,"details":{}}
	a.conclure({"victoire":false,"pv":0,"minimum":0,"pertes":1,"choix":1,"ms":100,"faits":[f],"compte":{"defense":1},"erreurs":{"defense":f},"fps":60,"mesures":1,"phys_us":1,"mio":1,"max_groupe":1})
	await process_frame
	await process_frame
	print(a.statut)
	assert(a.demande_c)
	paused=true
	m._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	m._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if mode!="direct":
		await create_timer(0.25).timeout
		print("ACK ",a.statut)
		assert(a.statut.begins_with("Termux analyse"))
	if mode=="thermal":
		await create_timer(1.2).timeout
		sensor[0]=2
		a.suivre_c()
		assert(not a.ticket_disque_i().is_empty() and a.memoire.d.journal.is_empty())
		sensor[0]=0
		a.reprendre_i()
	if mode=="stop":
		a.arreter()
		await create_timer(0.6).timeout
		assert(a.ticket_disque_i().is_empty() and a.memoire.d.journal.is_empty())
		print("PASS")
		quit()
		return
	await create_timer(3.0).timeout
	print(a.statut)
	var d=load("res://ovni/Memoire109.gd").new().d
	assert(d.journal.size()==1 and d.journal[0].statut=="brouillon")
	print("PASS")
	quit()
