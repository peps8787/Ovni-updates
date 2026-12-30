extends "res://origine119/Parvis.gd"

# Garder la formation, le soleil et les transports de TEST 188.
func reserve188():
	if manual and not manual.entered:super.reserve188()
