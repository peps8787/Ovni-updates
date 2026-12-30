extends "res://origine119/Parvis.gd"

# Les deux transports de réserve arrivent à pied par les galeries.
func transports188():
	manual.repartir()

func reserve188():
	pass

func soleil2284():
	super.soleil2284()
	$Temple/Soleil.light_energy*=.48
	$Temple/Soleil.directional_shadow_max_distance=36.
