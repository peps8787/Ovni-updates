extends "res://play/Corps121L.gd"

# Clone scout trooper, thomas_125, CC BY 4.0. Rig et textures mobiles adaptés pour OVNI.
func installer(general)->bool:
	set_process(false)
	if not charger("res://vol132b/Scout.dat"):return false
	for i in 13:
		if not joints.has("segment"+str(i)):return false
	porteur=general
	name="TenueScoutG2"
	poser()
	return true

func poser():
	for i in 13:os.set_bone_pose(joints["segment"+str(i)],porteur.parts[i].transform)
