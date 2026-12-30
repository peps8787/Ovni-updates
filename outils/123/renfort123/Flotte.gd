extends RefCounted

const TITRES = ["A · Origine", "B · Diorama", "C · Gunship"]
const PREF = "user://renfort123.cfg"

static func choix(monde) -> int:
	if not monde.has_meta("choix123"):
		var cfg := ConfigFile.new()
		var valeur := -1
		if cfg.load(PREF) == OK:
			valeur = clampi(int(cfg.get_value("vol","modele",-1)), -1, 2)
		monde.set_meta("choix123",valeur)
	return monde.get_meta("choix123")

static func rotation(monde) -> int:
	var numero := int(monde.get_meta("rotation123",1))
	monde.set_meta("rotation123",(numero+1)%3)
	var fixe := choix(monde)
	return fixe if fixe>=0 else numero

# Une seule ressource de maillage par appareil et par scène. Les instances la partagent.
static func coque(monde, id:int) -> Node3D:
	if id==0:
		var a=load("res://assaut/Escadrille.gd").appareil()
		a.rotation.y=-PI/2.
		a.scale=Vector3.ONE*.82
		a.position.y=-.25
		return a
	var cle="coque123_"+str(id)
	if not monde.has_meta(cle):
		var doc:=GLTFDocument.new()
		var etat:=GLTFState.new()
		var fichier:="res://renfort123/"+("B" if id==1 else "C")+".dat"
		var octets:=FileAccess.get_file_as_bytes(fichier)
		if octets.is_empty() or doc.append_from_buffer(octets,"",etat)!=OK:
			push_warning("Navette indisponible "+fichier)
			return null
		var original=doc.generate_scene(etat)
		if not is_instance_valid(original):return null
		var morceaux=original.find_children("*","MeshInstance3D",true,false)
		if original is MeshInstance3D:morceaux.append(original)
		if morceaux.size()==1:monde.set_meta(cle,morceaux[0].mesh)
		original.free()
		if not monde.has_meta(cle):return null
	var instance:=MeshInstance3D.new()
	instance.mesh=monde.get_meta(cle)
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance

static func appareil(monde,id:int,secours:=true) -> Node3D:
	var forme=coque(monde,id)
	if not is_instance_valid(forme):
		if not secours or id==0:return null
		return appareil(monde,0,false)
	var pivot=Node3D.new()
	pivot.name="Navette"+"ABC"[id]
	pivot.set_meta("modele123",id)
	pivot.add_child(forme)
	pivot.scale=Vector3.ONE*1.22
	for m in pivot.find_children("*","MeshInstance3D",true,false):
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_to_group("renfort123")
	return pivot
