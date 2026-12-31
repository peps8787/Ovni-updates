extends Node
# Le duo conserve ses corps, modèles, gestes, collisions et contrôles de tir.
# Seules ses décisions sont remplacées pendant la présence d’un programme testé.
const P=preload("res://atelier128/Programme.gd")
const NOMS=["B2","212"]
const ORDRES={0:"attendre",1:"approcher",2:"reculer",3:"tirer",5:"suivre"}
var anciens={}
var temps=0.
var acteur=0

func restaurer():
	for item in anciens.values():
		var n=item.lien.get_ref()
		if is_instance_valid(n) and is_same(n.plan.regles,item.pose):n.plan.regles=item.initial
	anciens.clear()

func _exit_tree():
	restaurer()

static func choisir(code,lectures):
	var action=int(code.sinon)
	for condition in code.regles:
		var champs=condition.split(" ")
		if champs.size()!=4 or not lectures.has(champs[0]):return 6
		if P.calcul(lectures[champs[0]],int(champs[1]),champs[2]):action=int(champs[3])
	return action

func poser(n,code,lectures):
	var cle=n.get_instance_id()
	if not anciens.has(cle):anciens[cle]={"lien":weakref(n),"initial":n.plan.regles}
	var item=anciens[cle]
	var action=choisir(code,lectures)
	var regles=item.initial
	if ORDRES.has(action):
		regles={"toujours":{"nom":code.nom,"faire":ORDRES[action],"vitesse":4}}
	item.pose=regles
	n.plan.regles=regles

func _physics_process(dt):
	var s=get_parent().s
	if not is_instance_valid(s) or s.suspendu or not s.autorise() or not s.g.get("studio131") or s.g.pause or not s.g.studio131.actif or not s.g.studio131.temple:
		restaurer()
		return
	var c=s.diag.get("corps70")
	var duo=s.a.duo117
	if not is_instance_valid(c) or not is_instance_valid(duo) or not duo.initialise or duo.carnet.bloque or not duo.carnet.etat.libre or duo.en_veille or c.rendu or c.suspendue or c.vie<=0:
		restaurer()
		return
	if get_tree().paused:return
	temps-=dt
	if temps>0:return
	temps=.12
	if acteur!=c.get_instance_id():
		restaurer()
		if not s.diag.verifier68():return
		acteur=c.get_instance_id()
	var codes=s.g.studio131.temple
	restaurer()
	for i in 2:
		var n=duo.acteurs[i]
		if not is_instance_valid(n) or duo.reculs[i] or not codes.has(NOMS[i]):continue
		var danger=c.permis() and c.hostile(c.menace)
		var lectures={"pv":int(c.vie),"distance":ceili(n.global_position.distance_to(c.menace.global_position)) if danger else 99999,
			"leader":ceili(n.global_position.distance_to(c.global_position)),"tour":int(n.duree),"bouclier":int(n.a_couvert),"ennemis":int(danger)}
		poser(n,codes[NOMS[i]],lectures)
