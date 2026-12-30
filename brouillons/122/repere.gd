extends SceneTree
func _initialize():voir.call_deferred()
func voir():
	var h=preload("res://assaut/LAAT.glb").instantiate()
	root.add_child(h)
	for m in h.find_children("*","MeshInstance3D",true,false):
		print(m.name," ",m.global_transform*m.get_aabb())
	var a=preload("res://origine119/assaut/Fantassin.gd").new()
	root.add_child(a)
	a.preparer(501)
	a.actualiser(0.,0.,1.,0.)
	for m in a.fusil.find_children("*","MeshInstance3D",true,false):
		print(m.name," ",m.global_transform*m.get_aabb())
	quit()
