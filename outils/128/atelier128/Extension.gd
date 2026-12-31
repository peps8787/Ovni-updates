extends CanvasLayer
# Le service 127 reste l'unique propriétaire du cycle, du relais et de STOP.
const Tab=preload("res://atelier128/Vue.gd")
const Galerie=preload("res://atelier128/Galerie.gd")
const Rayon=preload("res://atelier128/Rayon.gd")
var s
var g
var rayon
var entree
var acces
var suite=0.

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=125
	brancher.call_deferred()

func brancher():
	s=get_node_or_null("/root/ExamenLibre127")
	if not is_instance_valid(s) or not is_instance_valid(s.vue) or s.g.erreur or s.vue.visible:return
	g=Galerie.new()
	g.brancher(s)
	var vue=Tab.new()
	var ancienne=s.vue
	s.g=g
	s.add_child(vue)
	vue.initialiser(s)
	vue.hide()
	s.vue=vue
	ancienne.queue_free()
	rayon=Rayon.new()
	add_child(rayon)
	rayon.initialiser(s)
	vue.bibliotheque.pressed.connect(ouvrir)

func ouvrir():
	if not s.autorise() or not s.diag.verifier68() or s.vue.partie:return
	if s.vue.visible:s.vue.fermer()
	rayon.ouvrir()

func _exit_tree():
	if g:g.bib.liberer()

func _process(dt):
	if not is_instance_valid(rayon) or not is_instance_valid(s):return
	suite-=dt
	if suite>0:return
	suite=.1
	if not s.autorise():
		if rayon.visible:rayon.fermer()
		if is_instance_valid(entree):entree.hide()
		if is_instance_valid(acces):acces.hide()
		return
	if is_instance_valid(s.a.liste):
		if not is_instance_valid(entree):
			entree=s.a.bouton(s.a.liste,"Bibliothèque 3D • Packs",ouvrir,"09685e")
			s.a.liste.move_child(entree,0)
		entree.show()
	if is_instance_valid(s.diag.acces109):
		if not is_instance_valid(acces):
			var parent=s.diag.acces109.get_parent()
			acces=s.diag.bouton69(parent,"Bibliothèque 3D • Packs",ouvrir,"09685e")
			parent.move_child(acces,s.diag.acces109.get_index()+1)
		acces.show()
	var chaud=s.suspendu or s.a.surchauffe()
	if not g.erreur and not chaud and (g.bib.depot or (not g.pause and g.mesures.attente)) and s.diag.verifier68():
		if g.bib.depot:g.bib.avancer(g)
		else:g.mesures.pas(g)
	rayon.actualiser(chaud)
