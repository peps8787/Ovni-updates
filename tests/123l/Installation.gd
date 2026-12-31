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
	var avant={}
	for f in ["origine119/Parvis.gd","embarquement123i/Vol.gd"]:
		avant[f]=FileAccess.get_sha256("res://"+f)
	var paquets=[]
	for f in ["ancien.zip","123l-Canonnieres.zip"]:
		var p=d._lire_zip("res://"+f)
		p.sha=FileAccess.get_sha256(p.chemin)
		paquets.append(p)
	d._appliquer50([paquets[0]])
	assert(d.nombre==1)
	for f in avant:assert(avant[f]!=FileAccess.get_sha256("res://"+f))
	var autres={}
	for e in paquets[0].entrees:
		if not avant.has(e.path):autres[e.path]=FileAccess.get_sha256("res://"+e.path)
	d._appliquer50([paquets[1]])
	assert(d.nombre==2)
	for f in avant:assert(avant[f]==FileAccess.get_sha256("res://"+f))
	for f in autres:assert(autres[f]==FileAccess.get_sha256("res://"+f))
	d.nombre=0
	d._appliquer50(paquets)
	assert(d.bilan=="Jeu à jour")
	print("VALIDÉ")
	quit()
