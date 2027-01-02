extends SceneTree
# Les deux missions 188 ont leur propre HUD. Tester aussi le fichier de la campagne.
func _initialize():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	var op=preload("res://play/Operation.gd").new()
	var h=preload("res://play/Controls.gd").new()
	op.game={"pilot":{"drag_left":Vector2.ZERO},"move_axis":Vector2.ZERO,"actions":{"moving":false}}
	op.temple_v9=true
	op.soutien188.pilote=true
	var nav=op.soutien188.vol150
	h.op=op
	h.size=Vector2(1440,810)
	h.tap("FPS49")
	assert(h.panneau49)
	h.tap("FPS49")
	assert(not h.panneau49)
	var centre=Vector2(157,h.size.y-159)
	h.press(2,centre)
	h.drag(2,centre+Vector2(65,0),Vector2(65,0))
	assert(nav.axe==Vector2.RIGHT)
	h.release(2)
	assert(nav.axe==Vector2.ZERO)
	h.press(3,centre+Vector2(0,65))
	assert(nav.axe==Vector2.DOWN)
	h.clear()
	assert(nav.axe==Vector2.ZERO and h.left==-1)
	for id in ["Monter150","Descendre150","Deposer150"]:
		h.buttons={id:Rect2(500,500,80,40)}
		h.press(4,Vector2(540,520))
		assert(nav.altitude==(18. if id=="Monter150" else 15.))
	assert(nav.message=="Engage le combat avant la dépose" and nav.reserve==12)
	h.free()
	# Hors scène, _ready() n’a pas rattaché ces deux nœuds.
	op.marker.free()
	op.weapon.free()
	op.free()
	print("COMMANDES_OK • play/Controls.gd, FPS, joystick, relâchement, altitude et dépose")
	quit()
