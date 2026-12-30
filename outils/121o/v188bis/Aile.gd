extends "res://createur/v9_temple/Ailes.gd"
# Le même repère sert aux modèles et aux boîtes, même après rotation.
var murs:=StaticBody3D.new()

func block(p:Vector3,d:Vector3):
	var c:=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=d
	c.position=p
	murs.add_child(c)

func preparer():
	plan=self
	add_child(murs)
	murs.collision_layer=4
	add_child(floor_body)
	floor_body.collision_layer=1

func guard(_x:float,_y:float,_z:float,_heading:float):
	# Aucune sentinelle décorative parmi les vrais combattants.
	pass

func escalier(x:float):
	preparer()
	position=Vector3(x-MID,0,-104.-START)
	stairs(self,1)
	for n in get_children():
		if n is Label3D:n.text="SORTIE NORD    /    HALL VITRÉ"
	flush()
