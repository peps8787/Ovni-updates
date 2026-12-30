extends "res://createur/restauration/Salons.gd"
# L'ancienne porte d'ascenseur donne directement sur la galerie est.
func construire():
	plan=self
	rotation.y=-PI*.5
	position=Vector3(56.25,0,-36.55)-basis*BRIEF
	briefing()
	# L'ancien battant d'ascenseur ne doit pas recouvrir l'accès au rez-de-chaussée.
	for n in salon.find_children("*","MeshInstance3D",true,false):
		if n.mesh.surface_get_material(0).resource_name=="Door":n.hide()
	for n in get_children():
		if n is Label3D:n.text="GALERIE EST"
	# Le tambour extérieur du Créateur fermerait le passage de la galerie.
	details.clear()

func block(p:Vector3,d:Vector3):floor_slab(p,d)

func _ready():
	# Surface physique sous le sol du modèle, pour les projections.
	add_child(floor_body)
	floor_body.collision_layer=4
	floor_slab(BRIEF-Vector3.UP*.18,Vector3(26,.32,30))
