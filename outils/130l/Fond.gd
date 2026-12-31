# Renforts du hangar de la bataille d'origine, hors extraction autonome.
const TOTAL130L:=48
var reserve130l:=TOTAL130L
var prochain130l:=0.
var rang130l:=0

func fond130l(dt:float):
	if reserve130l<=0 or not op.original123i or op.fuite126 or not op.gagne123g or not op.entered:return
	if op.finished or op.frozen or game.enemies_static() or not game.actions.moving or game.pro_hp<=0.:return
	if not zones.has("Hangar") or not op.zone121k(game.walker.position):return
	prochain130l-=dt
	if prochain130l>0.:return
	prochain130l=.45
	var equipe:Array=zones["Hangar"][0]
	var presents:=0
	for u in equipe:
		if op.renforts130k.menace(op,u):presents+=1
	var nombre:=mini(8,reserve130l)
	if presents+nombre>36:return
	# Alterner les deux côtés de la navette et laisser le couloir central libre.
	var places:Array[Vector3]=[]
	for i in 48:
		var n:=(rang130l+i)%48
		var cote:=1. if n%2 else -1.
		var poste:=Vector3(30.+cote*(6.8+2.1*(floori(n/2.)%3)),5.75,-41.+floori(n/6.)*1.95)
		if poste.distance_squared_to(game.walker.position)<25.:continue
		if op.blocked(poste+Vector3.UP*.15,poste+Vector3.UP*1.9):continue
		var libre:=true
		for u in op.units:
			if is_instance_valid(u) and u.health>0. and not u.escaped and poste.distance_squared_to(u.position)<2.25:
				libre=false
				break
		if libre:places.append(poste)
		if places.size()==nombre:break
	if places.is_empty():return
	for poste in places:
		var garde=op.spawn(poste,false)
		garde.set_meta("fond130l",poste)
		equipe.append(garde)
		reserve130l-=1
	rang130l=(rang130l+places.size())%48
	prochain130l=2.2
	op.say("Fond du Temple • +%d soldats • réserve %d"%[places.size(),reserve130l])
