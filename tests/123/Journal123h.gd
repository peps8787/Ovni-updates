extends Node
var manual=self
var walker=Node3D.new()
var frozen=false
var finished=false
var stage=2
var objective="Franchir la porte"
var jet_on=false
var pro_hp=100.
var temple_v9=true
var visite92=false
var actions=self
var guards=[]
var units=[]
var moving=true
signal pas_refuse121i(g,but,freins)

class Diagnostic extends Node:
	var actif=true
	var verrou=false
	var prive79=false
	var atelier109=self
	var observation121i
	func presence70():return false
	func surchauffe():return false

func incident():
	push_error("Erreur de test 123h")

func erreur_script():
	var objet=null
	objet.impossible()

func _ready():
	var d=Diagnostic.new()
	d.name="DiagnosticTemple47"
	d.observation121i=load("res://ovni/Observation121i.gd").new()
	get_tree().root.add_child.call_deferred(d)
	add_child(walker)
	await get_tree().create_timer(.7).timeout
	var a=get_node("/root/AlinaJournal123h")
	assert(a.autorise and a.sonde and a.sonde.actif_en_jeu)
	incident()
	incident()
	erreur_script()
	push_warning("token=ne_pas_exporter")
	await get_tree().create_timer(.6).timeout
	frozen=true
	get_tree().paused=true
	await get_tree().create_timer(.5).timeout
	assert(a.panneau.visible)
	a.marquer()
	a.exporter()
	print("RESULTAT ",a.mode," ",a.info.text," ",a.compte)
	print("DETAIL ",str(a.erreurs.values()).left(390))
	assert(a.alertes.size()>0 and not a.rapport().contains("ne_pas_exporter"))
	assert(FileAccess.file_exists(a.CACHE))
	assert(a.compte>=4)
	assert(a.rapport().contains("res://Journal123h.gd"))
	var trouve=false
	for e in a.erreurs.values():
		if e.message.contains("Erreur de test") and e.nombre==2 and (e.ligne>0 or not e.pile.is_empty()):trouve=true
	assert(trouve)
	var n=a.compte
	a.suspendre()
	incident()
	await get_tree().create_timer(.6).timeout
	assert(a.compte==n)
	a.suspendre()
	await get_tree().create_timer(.5).timeout
	d.actif=false
	await get_tree().create_timer(.5).timeout
	assert(not a.autorise)
	print("OK 123h")
	get_tree().quit()
