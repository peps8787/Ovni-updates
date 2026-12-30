extends "res://play/Duel121L.gd"

# Reprendre le duel installé, au niveau du parvis haut entre la porte et les marches.
func escorte():
	var c=alina()
	if c and c.vie>0. and not op.zone121k(c.global_position):
		c.global_position=Vector3(-3.,0.,35.)
		c.dernier_sol=0.
		c.velocity=Vector3.ZERO
	op.refresh_squad()

func decors():
	super.decors()
	podium.position+=decalage

func avancer(dt:float):
	super.avancer(dt)
	if fini or not is_instance_valid(boss):return
	if t<ENTREE:
		podium.position.y=-smoothstep(4.7,5.,t)
		op.objective="Duel sur le parvis • tiens-toi prêt"
	elif not op.zone121k(jeu.walker.position):
		op.objective="Reviens sur le parvis du Temple"

func combattre(dt:float):
	boss.position.y=0.
	super.combattre(dt)
	boss.position=boss.position.clamp(Vector3(-8.,0.,32.),Vector3(8.,0.,47.5))
