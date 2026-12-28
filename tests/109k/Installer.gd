extends SceneTree
# Uniquement dans une copie jetable du laboratoire officiel v106.
class Local extends "res://ovni/Depart.gd":
	func _finir(m:String)->void:print(m)
func _initialize():run.call_deferred()
func run():
	var d=Local.new()
	var paquets=[]
	for source in OS.get_cmdline_user_args():
		var temp="user://"+source.get_file()
		assert(DirAccess.copy_absolute(source,ProjectSettings.globalize_path(temp))==OK)
		var p=d._lire_zip(temp)
		assert(not p.is_empty())
		p.sha=FileAccess.get_sha256(temp)
		# Le laboratoire v106 ne contient pas les cartes du jeu.
		if source.get_file().left(4) in ["107-","107b","107c","107d","107e","108-","109f"]:
			p.entrees=p.entrees.filter(func(e):return e.path.begins_with("ovni/"))
		paquets.append(p)
	d._appliquer50(paquets)
	print("INSTALLATION ",d.nombre)
	for item in [d.statut,d.choix,d.requete,d]:item.free()
	quit()
