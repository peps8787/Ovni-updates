extends "res://play/Duel121L.gd"

func escorte():
	# Les survivants suivent leur chemin, y compris si le joueur arrive avant eux.
	# Rapatrier uniquement le corps vivant d'Alina si elle a perdu le groupe.
	var c=alina()
	if c and c.vie>0. and not op.zone121k(c.global_position):
		c.global_position=Vector3(-1.,SOL,-137.5)
		c.dernier_sol=SOL
		c.velocity=Vector3.ZERO
	op.refresh_squad()

func decors():
	super.decors()
	podium.position+=decalage
