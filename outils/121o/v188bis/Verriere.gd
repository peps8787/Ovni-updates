extends "res://createur/restauration/Salons.gd"

func construire():
	plan=self
	archi=preload("res://createur/v9_temple/TempleV9.gd").new()
	add_child(archi)
	archi.add_child(archi.floor_body)
	archi.add_child(archi.beacon)
	archi.beacon.hide()
	add_child(floor_body)
	floor_body.collision_layer=4
	# La passerelle rejoint le palier commun des trois volées.
	scale=Vector3(1.55,1.,1.7)
	position=Vector3(0,HIGH,-148)-CENTRE_VITRE*scale
	hall_vitre()
	for n in get_children():
		if n is Label3D and n.text=="ASCENSEUR EST":n.text="RETOUR   /   GALERIES"
	flush()

func block(p:Vector3,d:Vector3):
	floor_slab(p,d)
