extends "res://origine119/ztt/Battle53.gd"

func waves(dt:float):
	if not op.entered:super.waves(dt)

func status()->String:
	if not op.entered:return super.status()
	if op.duel121l:return "Dernier combat  •  Parvis"
	if op.gallery.ouvert:return "Galeries libres  •  Retour au parvis"
	return "Front %d   ·   Réserve %d"%[op.stage-2,op.reserve_bis]

func step(dt:float):
	super.step(dt)
	if io_inside and escort and escort.health>0.:
		escort.position.y=op.gallery.floor_y(escort.position,escort.position.y)
		g.io.position=escort.position
