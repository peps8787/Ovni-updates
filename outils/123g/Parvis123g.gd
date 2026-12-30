extends "res://play/Duel121L.gd"

func escorte():
	op.refresh_squad()

func decors():
	super.decors()
	podium.position+=decalage

func avancer(dt:float):
	super.avancer(dt)
	if fini or not is_instance_valid(boss):return
	if t<ENTREE:podium.position.y=-smoothstep(4.7,5.,t)
	elif boss.health>0. and not op.zone121k(jeu.walker.position):
		op.objective="Reviens sur le parvis • Anakin"

func combattre(dt:float):
	super.combattre(dt)
	var largeur:=2.45 if boss.position.z<38. else 20.25
	boss.position=boss.position.clamp(Vector3(-largeur,0.,30.4),Vector3(largeur,0.,48.5))
