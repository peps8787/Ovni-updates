extends Node3D
const Front=preload("res://iska/Front146.gd")
const Duree=300.
enum Mode {VOL, DESCENTE, SOL}
var front=Front.new()
var decor=preload("res://iska/Scene146.gd").new()
var hud=preload("res://iska/Viseur146.gd").new()
var plage
var cam
var armee
var mode=Mode.VOL
var dehors=false
var position_pilote=Vector3(-4,12.5,14)
var debut:Vector3
var arrivee:Vector3
var rappel=0.
var lacet=0.
var inclinaison=-.32
var vie=100.
var capture=0.
var delai=0.
var accu=0.
var coup=0.
var message=""
var duree_message=0.
var issue=""
var fin=false
var altitude=12.5
var tirs=0
var touches=0
var victimes=0
var libre_vol=0.
var escorte:Transform3D
var depart_navette:Vector3
var temoin=0.

func installer(p):
	plage=p
	cam=p.cam
	armee=p.armee
	front.reunir(armee)
	escorte=armee.air[1].transform
	escorte.origin.x=17.
	depart_navette=armee.air[2].position
	add_child(decor)
	cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	cam.fov=65.
	cam.near=.055
	decor.installer(p,front)
	p.interface.get_parent().add_child(hud)
	hud.installer(self)
	hud.situer()
	positionner()
	annoncer("Pilote le TABA 01  •  Touche une cible ou maintiens Tir",5.)

func annoncer(texte:String,duree=2.4):
	message=texte
	duree_message=duree

func suspendre():
	if fin:return
	plage.pause=not plage.pause
	hud.relacher()
	hud.queue_redraw()

func finir(raison:String):
	if fin:return
	fin=true
	issue=raison
	hud.relacher()
	hud.queue_redraw()

func pret():
	return front.reserve.is_empty() and front.rouges.is_empty() and front.chars==[0,0]

func regard():
	return Basis(Vector3.UP,lacet)*Basis(Vector3.RIGHT,inclinaison)

func positionner():
	var v=armee.air[0]
	var t=front.horloge
	var air=mode==Mode.VOL
	if air:
		v.position=position_pilote
		v.rotation=Vector3(.026*sin(t*1.6),lacet,-hud.axe.x*.08)
	elif mode==Mode.DESCENTE:
		v.position=debut
	else:
		libre_vol=maxf(0.,t-maxf(rappel+3.,front.debut_appui+10.))
		v.position=debut+Vector3(-19.,12.,16.)*libre_vol*.46
	v.visible=(not air or dehors) and libre_vol<6.
	var a=armee.air[1]
	var sortie=maxf(0.,t-front.debut_appui-10.) if front.debut_appui>=0. else 0.
	a.position=escorte.origin+Vector3(0,.27*sin(t),-minf(t,3.)*2.)+Vector3(8,4,5)*sortie
	a.visible=sortie<7.
	var n=armee.air[2]
	var retour=maxf(0.,t-front.navette-9.) if front.navette>=0. else 0.
	n.position=depart_navette+Vector3(0,.11*sin(t*2.),retour*6.)
	n.visible=retour<6.
	cam.position=position_pilote
	cam.basis=regard()
	if air and dehors:
		cam.position+=cam.basis.z*18.+cam.basis.y*6.
		cam.look_at(position_pilote-cam.basis.z*25.)
	decor.canon.visible=air and not dehors
	decor.fusil.visible=mode==Mode.SOL
	if mode==Mode.DESCENTE:
		decor.fil(decor.corde,debut+Vector3(.6,-.3,0.),position_pilote+Vector3(.6,-.66,0.))

func descendre():
	if mode!=Mode.VOL or plage.pause or fin:return
	var sol=position_pilote
	sol.y=0.
	if not front.libre(sol,.8) or not front.degage(position_pilote,sol):
		annoncer("Sol occupé  •  Décale la canonnière")
		return
	debut=position_pilote
	arrivee=sol+Vector3.UP*1.65
	rappel=front.horloge
	mode=Mode.DESCENTE
	dehors=false
	hud.relacher()
	annoncer("Descente en rappel",2.)
	positionner()

func orienter(d:Vector2):
	lacet-=d.x*.0042
	inclinaison=clampf(inclinaison-d.y*.0036,-1.34,.66)
	positionner()

func deplacer(dt):
	if mode==Mode.DESCENTE:
		var ratio=clampf((front.horloge-rappel)/3.,0.,1.)
		position_pilote=debut.lerp(arrivee,smoothstep(0.,1.,ratio))
		if ratio>=1.:
			mode=Mode.SOL
			decor.corde.hide()
			inclinaison=-.05
			annoncer("Au sol  •  Rejoins le cercle de l’avant-poste")
		return
	var vitesse=hud.axe
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_UP):vitesse.y-=1.
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):vitesse.y+=1.
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_LEFT):vitesse.x-=1.
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):vitesse.x+=1.
	var pas=Vector3(vitesse.x,0.,vitesse.y).limit_length(1.).rotated(Vector3.UP,lacet)
	if mode==Mode.VOL:
		var suivant=position_pilote+pas*dt*9.
		suivant.y=move_toward(position_pilote.y,altitude,dt*4.)
		suivant.x=clampf(suivant.x,-34.,34.)
		suivant.z=clampf(suivant.z,-34.,22.)
		var libre=true
		for i in [armee.air[1],armee.air[2]]:
			if not i.visible:continue
			var d=i.position.distance_to(suivant)
			if d<14. and d<i.position.distance_to(position_pilote):libre=false
		if libre:
			if front.libre(suivant,2.1):position_pilote=suivant
			else:
				suivant.y=position_pilote.y
				if front.libre(suivant,2.1):position_pilote=suivant
				elif altitude>position_pilote.y:position_pilote.y=move_toward(position_pilote.y,altitude,dt*4.)
	else:
		var pieds=position_pilote-Vector3.UP*1.65
		position_pilote=front.marcher(pieds,pas*dt*5.7)+Vector3.UP*1.65

func centre(cible):
	if cible is int:return armee.lourds[cible].position+Vector3.UP*2.1
	return cible.pos+Vector3.UP*(.88 if cible.camp=="Droideka" else 1.19)

func accessible(point:Vector3,cible):
	return front.degage(position_pilote,point,front.chars_debut+cible if cible is int else -1)

func chercher(ray:Vector3,large=false):
	var resultat=null
	var score=-3.
	for i in range(-2,front.rouges.size()):
		var cible
		var char_aat=i<0
		if char_aat:
			cible=i+2
			if front.chars[cible]<=0:continue
		else:cible=front.rouges[i]
		var point=centre(cible)
		var ecart=point-position_pilote
		var d=ecart.length()
		var angle=ray.dot(ecart.normalized())
		var seuil=.934 if char_aat else .975
		if not large and angle<seuil:continue
		if absf(ecart.normalized().y)>.997:continue
		var calcul=angle-minf(.055,d*.00072)+(.092 if char_aat else 0.)
		if large and char_aat:calcul+=2.2
		if calcul<=score or not accessible(point,cible):continue
		resultat=cible
		score=calcul
	return resultat

func cibler(cible):
	var d=centre(cible)-position_pilote
	lacet=atan2(-d.x,-d.z)
	inclinaison=clampf(asin(d.normalized().y),-1.42,.9)
	positionner()

func guider():
	if fin or plage.pause or mode==Mode.DESCENTE:return
	var c=chercher(-regard().z,true)
	if c!=null:
		cibler(c)
	else:
		var d=Front.POSTE-position_pilote
		lacet=atan2(-d.x,-d.z)
		inclinaison=-.36 if mode==Mode.VOL else -.09
		annoncer("En direction du poste" if pret() else "Ligne bloquée  •  Change de position")

func toucher_ecran(point:Vector2):
	if fin or plage.pause or mode==Mode.DESCENTE:return
	var rayon=cam.project_ray_normal(point)
	if dehors:
		var orig=cam.project_ray_origin(point)
		var distance=clampf((1.-orig.y)/minf(-.01,rayon.y),1.,96.)
		rayon=(orig+rayon*distance-position_pilote).normalized()
	var cible=chercher(rayon)
	if cible!=null:cibler(cible)
	else:
		lacet=atan2(-rayon.x,-rayon.z)
		inclinaison=clampf(asin(rayon.y),-1.42,.9)
		positionner()
	tirer()

func tirer():
	if fin or plage.pause or delai>0. or mode==Mode.DESCENTE:return
	var vol=mode==Mode.VOL
	delai=.29 if vol else .158
	var axe=-regard().z
	var cible=chercher(axe)
	var q=position_pilote+axe*65.
	var avant=front.morts
	if cible!=null:
		touches+=1
		q=centre(cible)
		if cible is int:
			front.chars[cible]=maxi(0,front.chars[cible]-(2 if vol else 1))
			if front.chars[cible]==0:
				armee.lourds[cible].rotation.z=.34
				armee.base_chars[cible].y=-1.
				annoncer("AAT %02d neutralisé"%(cible+1))
		else:
			front.toucher(cible,4 if vol else 2)
			if vol:
				for i in range(front.rouges.size()-1,-1,-1):
					var proche=front.rouges[i]
					if proche!=cible and proche.pos.distance_squared_to(q)<6. and accessible(centre(proche),proche):
						front.toucher(proche,1)
		victimes+=front.morts-avant
	elif axe.y<-.01:q=position_pilote+axe*minf(65.,-position_pilote.y/axe.y)
	for bloc in front.obstacles:
		var collision=bloc.intersects_segment(position_pilote,q)
		if collision!=null:q=collision
	decor.projectile(position_pilote+regard()*Vector3((-.37 if tirs%2==0 else .37) if vol else .2,-.18,-.78),q,0,vol)
	decor.recul=.13
	tirs+=1
	if cible!=null:temoin=.16

func subir(p:Vector3,degats):
	decor.projectile(p,position_pilote,1,degats>6)
	vie=maxf(0.,vie-degats)
	coup=.25
	if vie<=0.:finir("TABA abattu" if mode==Mode.VOL else "Soldat à terre")

func tactique():
	var precedent=front.numero
	front.avancer(armee)
	if precedent!=front.numero:annoncer("Vague %d  •  Renforts adverses"%front.numero)
	for s in front.salves:decor.projectile(s[0],s[1],s[2],s[3])
	front.salves.clear()
	if front.tick%40==0 and mode!=Mode.DESCENTE:
		for i in 2:
			if front.chars[i]>0 and accessible(centre(i),i):
				subir(centre(i),7)
				break
	if front.tick%20==10 and not front.rouges.is_empty() and mode==Mode.SOL:
		for i in mini(9,front.rouges.size()):
			var c=front.rouges[front.rng.randi_range(0,front.rouges.size()-1)]
			if c.pos.distance_squared_to(position_pilote)<225. and accessible(centre(c),c):
				subir(centre(c),3)
				break
	if front.tick%20==0 and front.horloge>=8. and coup<=0 and vie>0 and front.chars==[0,0]:
		vie=minf(100.,vie+1.)
	if pret() and mode==Mode.SOL and distance_poste()<=4.:
		capture=minf(4.,capture+Front.PAS)
		if capture>=3.999:finir("Victoire")
	else:capture=0.
	if front.horloge>=Duree:finir("Temps écoulé")
	decor.actualiser()
	hud.situer()

func distance_poste():
	return Vector2(position_pilote.x,position_pilote.z-Front.POSTE.z).length()

func avancer(dt):
	if fin or plage.pause:return
	dt=minf(dt,.25)
	plage.temps+=dt
	deplacer(dt)
	armee.ecran.set_shader_parameter("heure",plage.temps)
	for i in 3:
		armee.lourds[i].position.y=armee.base_chars[i].y+.045*sin(plage.temps*2.2+i*2.44)
	positionner()
	delai=maxf(0.,delai-dt)
	coup=maxf(0.,coup-dt)
	temoin=maxf(0.,temoin-dt)
	duree_message=maxf(0.,duree_message-dt)
	if hud.feu or Input.is_key_pressed(KEY_SPACE):tirer()
	accu+=dt
	while accu>=Front.PAS and not fin:
		accu-=Front.PAS
		tactique()
	decor.animer(dt)
	hud.queue_redraw()
