extends Node
var alliee
var delai=0.

func retirer():
	if is_instance_valid(alliee):
		alliee.hide()
		alliee.queue_free()
	alliee=null

func _exit_tree():
	retirer()

func _physics_process(dt):
	if get_tree().paused:return
	var s=get_parent().s
	if not is_instance_valid(s) or s.suspendu or not s.autorise() or s.g.pause:
		retirer()
		return
	var c=s.diag.get("corps70")
	if not is_instance_valid(c) or not is_instance_valid(c.jeu) or not is_instance_valid(c.jeu.manual) or c.rendu or c.conclu or c.vie<=0. or c.suspendue or c.pacifique or c.autonomie not in ["Libre","Menaces"]:
		retirer()
		return
	var op=c.jeu.manual
	if op.finished or not op.temple_v9 or op.visite92 or c.jeu.duo.actif or op.get("fuite126"):
		retirer()
		return
	if op.frozen:return
	if is_instance_valid(alliee) and alliee.leader!=c:retirer()
	if not is_instance_valid(alliee):
		delai-=dt
		if delai>0. or not s.diag.verifier68():return
		alliee=preload("res://ahsoka133/Alliee.gd").new()
		c.jeu.add_child(alliee)
		if not alliee.installer(c):
			delai=2.
			retirer()
			return
		c.set_meta("appui133",weakref(alliee))
	alliee.jouer(c,dt)
	if alliee.echec:retirer()
