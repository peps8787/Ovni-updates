extends RefCounted

# Un seul appel sur le parvis, indépendant de la réserve ennemie et des bonus.
static func appeler(op)->bool:
	var jeu=op.game
	if op.fuite126 or op.entered or op.frozen or op.finished or not jeu.battle_deployed:return false
	if not jeu.actions.moving or jeu.enemies_static() or jeu.has_meta("escouade132b"):return false
	var p:Vector3=jeu.walker.position
	if p.z<41. or not jeu.guards.any(func(u):return u.is_rex and u.allied and u.health>0. and not u.escaped):return false
	var cote:=1 if p.x<=0. else -1
	var zone:Vector3=jeu.actions.command_ai.constrain(Vector3(cote*9.,0.,clampf(p.z+5.,54.,108.)))
	var groupe:=["jet@Legion","jet@Legion","jet@Legion","jet@Legion"]
	var v=jeu.actions.command_ai.launch_transport(zone,groupe,true,cote,true,true)
	jeu.set_meta("escouade132b",true)
	var e=v.equipe123
	e.depart=9.
	e.prochain=9.
	for i in v.passengers.size():
		var passager=v.passengers[i]
		passager.unit.set_meta("appui132b",true)
		passager.goal=jeu.actions.command_ai.constrain(zone+Vector3(passager.bord*(3.+floorf(i/2.)*1.35),0.,-1.6 if i%2==0 else 1.6))
	return true
