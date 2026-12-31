extends SceneTree
class Local extends "res://Depart.gd":
	var bilan=""
	func _ready():
		add_child(statut)
		add_child(choix)
		add_child(requete)
	func _finir(m:String)->void:bilan=m
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	root.add_child(d)
	var paquets=[]
	for f in ["123k-Temple.zip","123k-Reprise.zip"]:
		var p=d._lire_zip("res://"+f)
		p.sha=FileAccess.get_sha256(p.chemin)
		paquets.append(p)
	d._appliquer50([paquets[0]])
	print(d.bilan)
	assert(d.bilan.contains("Autonomie107"))
	d._appliquer50(paquets)
	print(d.bilan)
	assert(d.nombre==1 and d._est_installe(paquets[0].id))
	assert(FileAccess.get_file_as_string("res://ovni/Autonomie107.gd").contains("riposte123k"))
	d.nombre=0
	d._appliquer50(paquets)
	assert(d.bilan=="Jeu à jour")
	print("VALIDÉ")
	quit()
