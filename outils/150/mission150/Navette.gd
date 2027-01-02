extends RefCounted

# Le pilote reste au sol. La caméra et la coque dirigent le même appareil.
var axe:=Vector2.ZERO
var position:=Vector3.ZERO
var vitesse:=Vector3.ZERO
var altitude:=15.
var reserve:=12
var message:=""
var delai:=0.
var prete:=0.
var viseur:Node3D
var sol:=Vector3.ZERO
var possible:=false

func ouvrir(op,a):
	var p:Vector3=op.game.walker.position
	p.z=clampf(p.z,44.,111.)
	position=op.game.actions.command_ai.constrain(p)
	position.y+=altitude
	a.vise=Vector2(0,-.84)
	vitesse=Vector3.ZERO
	axe=Vector2.ZERO
	if not is_instance_valid(viseur):
		viseur=Node3D.new()
		op.add_child(viseur)
		for i in 8:
			var n=MeshInstance3D.new()
			n.mesh=BoxMesh.new()
			n.mesh.size=Vector3(.34,.05,.11)
			var mat=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=Color("50ffdb")
			n.material_override=mat
			n.position=Vector3.FORWARD.rotated(Vector3.UP,i*TAU/8.)*1.6
			n.rotation.y=i*TAU/8.
			viseur.add_child(n)
	message="Pilote à gauche • vise à droite • dépose dans le cercle"
	delai=5.

func fermer():
	if is_instance_valid(viseur):viseur.hide()
	axe=Vector2.ZERO
	possible=false

func avancer(op,a,dt):
	delai=maxf(0.,delai-dt)
	prete=maxf(0.,prete-dt)
	var direction=axe
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z):direction.y-=1.
	if Input.is_key_pressed(KEY_S):direction.y+=1.
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q):direction.x-=1.
	if Input.is_key_pressed(KEY_D):direction.x+=1.
	var cap=Vector3(direction.x,0,direction.y).limit_length().rotated(Vector3.UP,a.vise.x)
	vitesse=vitesse.move_toward(cap*18.,dt*34.)
	var p=position+vitesse*minf(dt,.12)
	p.z=clampf(p.z,42.,113.)
	p=op.game.actions.command_ai.constrain(p)
	p.y=move_toward(position.y,p.y+altitude,dt*22.)
	position=p
	a.coque.position=p
	a.coque.rotation=Vector3(0,a.vise.x+PI*.5,-axe.x*.085)
	a.vue.position=p+Vector3(0,.35,-3.4).rotated(Vector3.UP,a.vise.x)
	a.vue.rotation=Vector3(clampf(a.vise.y,-1.48,.3),a.vise.x,0)
	var origine:Vector3=a.vue.global_position
	var rayon:Vector3= -a.vue.global_basis.z
	possible=false
	if rayon.y< -.18:
		# Même sol étagé que les soldats. Chercher le premier passage sous le sol.
		var bas=0.
		var haut=54.
		for i in 12:
			var milieu=(bas+haut)*.5
			var q:Vector3=origine+rayon*milieu
			if q.y>op.game.actions.command_ai.constrain(q).y:bas=milieu
			else:haut=milieu
		var but:Vector3=origine+rayon*haut
		sol=op.game.actions.command_ai.constrain(but)
		possible=sol.distance_to(but)<.55 and sol.z>=40. and sol.z<=112. and not op.blocked(origine,sol+Vector3.UP*.35)
	viseur.visible=possible and reserve>0
	if viseur.visible:
		viseur.position=sol+Vector3.UP*.15
		for n in viseur.get_children():
			var ici:Vector3=op.game.actions.command_ai.constrain(n.global_position)
			n.position.y=ici.y-sol.y

func ordre(op,a,id):
	if not a.pilote or op.frozen or op.finished or op.entered:return
	if id=="Monter150" or id=="Descendre150":
		altitude=clampf(altitude+(3. if id=="Monter150" else -3.),9.,30.)
		return
	if id!="Deposer150":return
	delai=2.5
	if reserve<=0:
		message="Soute vide"
		return
	if prete>0.:
		message="Déploiement en cours"
		return
	if not op.game.actions.moving or op.game.enemies_static() or not op.game.battle_deployed:
		message="Engage le combat avant la dépose"
		return
	if not possible or op.blocked(a.vue.global_position,sol+Vector3.UP*.35):
		message="Vise une zone dégagée du parvis"
		return
	var positions=[]
	for i in 24:
		var but=sol+Vector3.FORWARD.rotated(Vector3.UP,i*2.39996)*(1.25+.085*i)
		var q:Vector3=op.game.actions.command_ai.constrain(but)
		if q.z<39. or absf(q.x-but.x)>.1 or absf(q.y-sol.y)>1.4:continue
		if op.blocked(a.vue.global_position,q+Vector3.UP) or op.blocked(sol+Vector3.UP,q+Vector3.UP):continue
		var libre=q.distance_to(op.game.walker.position)>1.
		for u in op.game.guards+op.units:
			if is_instance_valid(u) and not u.escaped and u.health>0. and q.distance_squared_to(u.position)<1.21:
				libre=false
				break
		for voisin in positions:
			if q.distance_squared_to(voisin)<1.8:libre=false
		if libre:positions.append(q)
		if positions.size()==4:break
	if positions.size()<4:
		message="Zone occupée • vise un peu plus loin"
		return
	var roles=["commando","soldat","heavy","medic"]
	for i in 4:
		var u=op.game.spawn_unit(true,roles[i],positions[i])
		u.set_meta("depose150",true)
		if i==3:u.set_meta("secours188",true)
		if op.has_method("trace"):op.trace(a.vue.global_position,positions[i]+Vector3.UP,Color("64eac6"))
	reserve-=4
	prete=3.
	message="Quatre alliés déposés • %d en soute"%reserve

func dessiner(h,w,y):
	var centre=Vector2(157,y-159)
	h.draw_circle(centre,99,Color("0c2338ad"))
	h.draw_arc(centre,98,0,TAU,48,Color("82ddea"),3.)
	h.draw_circle(centre+axe*63.,34,Color("52e1ceb0"))
	h.button("Monter150","+ 3 m",31,y-341,116,60)
	h.button("Descendre150","− 3 m",166,y-341,116,60)
	h.button("Deposer150","Déposer 4   •   %d"%reserve,w*.5-122,y-158,244,72,possible and reserve>=4 and prete<=0.)
	var t=message if delai>0 else "Altitude %d m   •   "%altitude+("Soute vide" if reserve<=0 else ("Dépose possible" if possible else "Vise le parvis"))
	h.caption(t,Vector2(w*.5-310,94),620,20,Color("93fff2"))
