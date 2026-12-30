extends "res://origine119/play/HallGuard.gd"
var chemin:Array[Vector2i]=[]
var pas:=0
var prochain:=0.
var flanc:=0.
var immobilise:=0.
# Le joueur, Alina et les pouvoirs excluent déjà les unités en déploiement.
var attend:bool:
	get:return deploying
	set(valeur):deploying=valeur

func reaction_ground(z:float)->float:
	if op==null:return 0.
	return op.gallery.floor_y(Vector3(position.x,position.y,z),position.y)

func prendre_poste(p:Vector3):
	chemin=op.trajets.chemin(position,p)
	pas=0
	prochain=op.elapsed+.83+float(index%9)*.053

func marcher(dt:float):
	if op.elapsed>=prochain:
		prendre_poste(op.ralliement(self))
	while pas<chemin.size():
		var but:Vector3=op.trajets.point(chemin[pas])
		var v:Vector3=(but-position).slide(Vector3.UP)
		if v.length_squared()<.13:
			pas+=1
			continue
		var vitesse:=6.7 if allied else 3.65+float(index%5)*.23
		var deplacement:=v.limit_length(vitesse*dt)
		var nouveau:Vector3=op.limit_room(position+deplacement,position)
		if nouveau.distance_squared_to(position)<.000001 or op.blocked(centre(),centre()+deplacement.normalized()*.34):
			immobilise+=dt
			if immobilise>.45:
				prochain=0.
				immobilise=0.
			return false
		immobilise=0.
		position=nouveau
		rotation.y=atan2(v.x,v.z)
		return true
	return false

func tick(dt:float):
	if health<=0. or escaped or suspended or ragdoll:return
	if not op.game.actions.moving or op.game.enemies_static():
		walking=false
		return
	if story_survival():
		# Le général 1 conserve son seuil de reddition V188.
		escaped=true
		hide()
		if is_instance_valid(proxy):proxy.collision_layer=0
		return
	if attend and not allied:
		walking=false
		# Étaler les mises à jour visuelles de la garnison au repos.
		if op.elapsed>=prochain:
			op.game.actions.update_lod(self,dt)
			prochain=op.elapsed+.35+float(index%9)*.01
		return
	var avance:bool=stagger<=0. and marcher(dt)
	# Le garde d'origine gère la cadence, le couvert et les dégâts, sans second pas.
	set_meta("ordre93",position)
	super.tick(dt)
	walking=avance
