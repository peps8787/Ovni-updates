extends SceneTree
# Un véritable volume de collision. Ne requiert aucun modèle de jeu.
class Soldat extends Node3D:
	var walking=true
	var ragdoll=null
	var held_until=0.
	var rising=0.
	var indoor=true
	var index=9
	var role="garde"

func _initialize():run.call_deferred()

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var o=d.atelier109.observation121i
	o.commencer("murs",1)
	var g=Soldat.new()
	root.add_child(g)
	var mur=StaticBody3D.new()
	mur.collision_layer=4
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=Vector3(.1,2.,3.)
	mur.add_child(c)
	root.add_child(mur)
	mur.position.y=1.
	var a={"age":10.}
	var id=g.get_instance_id()
	for cas in ["porte","étage","manuel","chute","interrompu","mur"]:
		mur.position.z=6. if cas=="porte" else 0.
		for i in 3:await physics_frame
		o.segments.clear()
		g.position=Vector3(-.32,0.,0.)
		o.temps+=.4
		o.franchissement(g,id,a)
		o.temps+=.4 if cas=="interrompu" else .13
		g.position=Vector3(.32,1. if cas=="étage" else 0.,0.)
		g.ragdoll=cas=="chute"
		o.manuel=cas=="manuel"
		o.franchissement(g,id,a)
		g.ragdoll=null
		o.manuel=false
		if cas!="mur":assert(o.fiches.is_empty())
	assert(o.fiches.size()==1 and o.fiches.back().type=="traversée")
	assert(o.references.size()==1 and o.references.values()[0].n==1)
	print("MURS_OK ",o.sondes)
	o.finir()
	assert(not o.alerte)
	d.urgence()
	quit()
