extends Node
const HIST=preload("res://memoire129/Historique.gd")
const REV=preload("res://memoire129/Revision.gd")
const VUE=preload("res://memoire129/Vue.gd")
var d
var a
var suivi
var journal
var entree
var raccourci
var delai:=0.
var dernier:=-1
var surveille:=-1
var attente:=[]
var avertissement:=""
var veille:=false

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_priority=70

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED:veille=true
	if what==NOTIFICATION_APPLICATION_RESUMED:veille=false

func autorise()->bool:
	return not veille and is_instance_valid(d) and d.ouvert60() and not d.prive79 and is_instance_valid(a) and d.atelier109==a and not a.ferme and not a.memoire.bloque

func collecte()->bool:
	return autorise() and is_instance_valid(journal) and journal.permis() and not a.memoire.recuperation and a.hors_combat.call()

func indisponible()->String:
	if not collecte():return "Termine le combat et vérifie le suivi des bugs et la mémoire."
	if not is_instance_valid(suivi) or not suivi.actif or suivi.erreur_disque:return "Vérifie « Analyse et corrections auto » dans Menu IA."
	if a.actif or is_instance_valid(a.demande_c) or a.ticket_i or suivi.tache or suivi.file:return "Une autre analyse est en cours. Réessaie après sa fin."
	if a.surchauffe():return "Attends une température normale avant de relancer."
	return ""

func ouvrir():
	if not autorise() or not a.visible or is_instance_valid(a.vue_s) or not d.verifier68():return
	if not a.hors_combat.call():
		a.etat.text="Ouvre la mémoire complète entre deux combats."
		return
	var vue=VUE.new()
	a.colonne_s.hide()
	a.vue_s=vue
	a.add_child(vue)
	vue.initialiser(self)

func brancher():
	if not is_instance_valid(entree):
		entree=a.bouton(a.liste,"Mémoire complète",ouvrir,"09685e")
		a.liste.move_child(entree,0)
	entree.show()
	entree.text="Mémoire complète  ·  %d"%a.memoire.d.nombre
	if a.visible and a.page==15 and a.fiche_code.visible:
		if not is_instance_valid(raccourci) or raccourci.get_parent()!=a.fiche_code:
			raccourci=a.bouton(a.fiche_code,"",ouvrir,"09685e")
			a.fiche_code.move_child(raccourci,0)
		raccourci.show()
		raccourci.text="Tous les combats  ·  %d    /    Autocorrection"%a.memoire.d.nombre

func _process(dt):
	delai-=dt
	if delai>0:return
	delai=.14
	d=get_node_or_null("/root/DiagnosticTemple47")
	journal=get_node_or_null("/root/AlinaJournal123h")
	suivi=get_node_or_null("/root/AnalyseCombat123m")
	var actuel=d.atelier109 if is_instance_valid(d) else null
	if not is_instance_valid(a) or a!=actuel:
		a=actuel
		dernier=-1
		surveille=-1
		attente.clear()
		avertissement=""
	if not autorise():
		if is_instance_valid(entree):entree.hide()
		if is_instance_valid(raccourci):raccourci.hide()
		return
	brancher()
	if not collecte():return
	var m=a.memoire
	if dernier!=int(m.d.nombre):
		if not d.verifier68():return
		if m.d.nombre<dernier:attente.clear()
		for b in m.d.combats:
			if b.id>dernier:attente.append(b)
		dernier=int(m.d.nombre)
	if attente:
		if not HIST.conserver(attente.pop_front()):avertissement="Une fiche détaillée n’a pas pu être archivée. Vérifie le stockage."
		delai=.03
	if surveille!=dernier and indisponible()=="" and a.ticket_disque_i().is_empty() and d.verifier68():
		if REV.surveiller(m):surveille=dernier
		else:avertissement="Impossible de retirer une correction. Vérifie le stockage."
