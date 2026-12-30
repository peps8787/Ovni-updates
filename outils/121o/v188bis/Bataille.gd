extends "res://origine119/ztt/Battle53.gd"

func setup(operation):
	super.setup(operation)
	set_turret(true)

func waves(_dt:float):
	pass

func status()->String:
	if op.duel121l:return "Dernier combat  •  Hall vitré"
	if op.gallery.ouvert:return "3 escaliers  •  Passage libre"
	return "Vague %d/%d   ·   Réserve %d"%[op.lot,op.total_lots,op.file.size()]

func step(dt:float):
	super.step(dt)
	if io_inside and escort and escort.health>0.:
		escort.position.y=op.gallery.floor_y(escort.position,escort.position.y)
		g.io.position=escort.position
