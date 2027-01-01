extends Control
# Les zones de commande servent au dessin et aux entrées tactiles.
const MER=Color("071b29ee")
const CLAIR=Color("f1faf9")
const MENTHE=Color("67edce")
const OR=Color("ffcd76")
const GRIS=Color("acbfcb")
const ROUGE=Color("ff896b")
var m
var axe:=Vector2.ZERO
var feu=false
var stick=-1
var doigt_feu=-1
var regard=-1
var origine:Vector2
var precedent:Vector2
var glisse=false
var police=FontVariation.new()
var carte=StyleBoxFlat.new()

func installer(mission):
	m=mission
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	police.base_font=ThemeDB.fallback_font
	police.variation_embolden=.45
	carte.set_corner_radius_all(12)

func centre():
	return Vector2(158,size.y-158)

func boite(n):
	match n:
		"pause":return Rect2(size.x-263,26,124,62)
		"menu":return Rect2(size.x-129,26,106,62)
		"tir":return Rect2(size.x-214,size.y-146,182,114)
		"viser":return Rect2(size.x-394,size.y-118,164,86)
		"altitude":return Rect2(size.x-214,size.y-382,182,64)
		"vue":return Rect2(size.x-214,size.y-306,182,64)
		"rappel":return Rect2(size.x-214,size.y-230,182,68)
		"rejouer":return Rect2(size*.5+Vector2(-259,86),Vector2(250,68))
		"sortir":return Rect2(size*.5+Vector2(9,86),Vector2(250,68))
	return Rect2()

func relacher():
	stick=-1
	regard=-1
	doigt_feu=-1
	axe=Vector2.ZERO
	feu=false

func quitter():
	relacher()
	get_tree().change_scene_to_file.call_deferred("res://ui/MainMenu.tscn")

func pression(i,p:Vector2):
	if m.fin:
		if boite("rejouer").has_point(p):get_tree().reload_current_scene.call_deferred()
		elif boite("sortir").has_point(p):quitter()
		return
	if boite("menu").has_point(p):
		quitter()
	elif boite("pause").has_point(p):
		m.suspendre()
	elif not m.plage.pause:
		if p.distance_to(centre())<132. and stick<0:
			stick=i
			axe=((p-centre())/84.).limit_length()
		elif boite("tir").has_point(p):
			doigt_feu=i
			feu=true
			m.tirer()
		elif boite("viser").has_point(p):m.guider()
		elif m.mode==m.Mode.VOL and boite("rappel").has_point(p):m.descendre()
		elif m.mode==m.Mode.VOL and boite("altitude").has_point(p):
			m.altitude=8.5 if m.altitude>10. else 12.5
		elif m.mode==m.Mode.VOL and boite("vue").has_point(p):
			m.dehors=not m.dehors
			m.positionner()
		elif regard<0:
			regard=i
			origine=p
			precedent=p
			glisse=false

func mouvement(i,p:Vector2):
	if i==stick:axe=((p-centre())/84.).limit_length()
	elif i==regard:
		if p.distance_to(origine)>9.:glisse=true
		if glisse:m.orienter(p-precedent)
		precedent=p

func lever(i,p,annule=false):
	if i==stick:
		stick=-1
		axe=Vector2.ZERO
	if i==doigt_feu:
		doigt_feu=-1
		feu=false
	if i==regard:
		regard=-1
		if not glisse and not annule:m.toucher_ecran(p)

func commande(e):
	if e.device==InputEvent.DEVICE_ID_EMULATION:return
	if e is InputEventScreenTouch:
		if e.pressed:pression(e.index,e.position)
		else:lever(e.index,e.position,e.canceled)
	elif e is InputEventScreenDrag:mouvement(e.index,e.position)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:pression(100,e.position)
		else:lever(100,e.position)
	elif e is InputEventMouseMotion:mouvement(100,e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:quitter()
			KEY_P:m.suspendre()
			KEY_R:m.descendre()
			KEY_C:m.guider()
			KEY_V:
				m.dehors=not m.dehors
				m.positionner()
		return
	else:return
	get_viewport().set_input_as_handled()

func _notification(quoi):
	if quoi==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(m):
		relacher()
		if not m.plage.pause and not m.fin:m.suspendre()

func fond(rect,c):
	carte.bg_color=c
	draw_style_box(carte,rect)

func txt(p,s,taille=20,c=CLAIR,largeur=-1.):
	draw_string(police,p,s,HORIZONTAL_ALIGNMENT_CENTER if largeur>0 else HORIZONTAL_ALIGNMENT_LEFT,largeur,taille,c)

func bouton(n,s,c=MER):
	var b=boite(n)
	fond(b,c)
	txt(b.position+Vector2(0,b.size.y*.5+7),s,22,CLAIR,b.size.x)

func objectif():
	if m.front.chars!=[0,0]:return "Neutralise les AAT   %d / 2"%m.front.chars.count(0)
	if not m.pret():return "Protège le débarquement   •   %d / 350"%m.front.morts
	if m.mode==m.Mode.VOL:return "Descends en rappel près du cercle"
	if m.capture>0.:return "Tiens le poste   •   %.1f s"%(4.-m.capture)
	return "Rejoins l’avant-poste   •   %d m"%ceili(m.distance_poste())

func bilan(c):
	draw_rect(Rect2(Vector2.ZERO,size),Color("03111baf"))
	fond(Rect2(c-Vector2(330,200),Vector2(660,400)),MER)
	var gagne=m.issue=="Victoire"
	txt(c+Vector2(-330,-145),"ISKA    /    PLAGE DE NACRE",18,MENTHE,660)
	txt(c+Vector2(-330,-87),"Avant-poste sécurisé" if gagne else m.issue,35,MENTHE if gagne else OR,660)
	txt(c+Vector2(-330,-35),"%d droïdes neutralisés    •    %d AAT    •    %d s"%[m.front.morts,m.front.chars.count(0),ceili(m.front.horloge)],21,CLAIR,660)
	txt(c+Vector2(-330,2),"%d alliés perdus    •    %d renforts débarqués"%[m.front.pertes,m.front.poses],21,CLAIR,660)
	txt(c+Vector2(-330,40),"Tes tirs    %d touches sur %d    •    %d éliminations"%[m.touches,m.tirs,m.victimes],19,GRIS,660)
	bouton("rejouer","Retour à la plage",Color("146453"))
	bouton("sortir","Menu du jeu",Color("244356"))

func radar():
	var c=Vector2(122,232)
	draw_circle(c,89,Color("051823ce"))
	draw_arc(c,88,0,TAU,48,Color("79bbceab"),1.8,true)
	draw_arc(c,45,0,TAU,32,Color("79bbce55"),1.,true)
	draw_line(c+Vector2(-78,0),c+Vector2(78,0),Color("79bbce55"))
	draw_line(c+Vector2(0,-78),c+Vector2(0,78),Color("79bbce55"))
	for cle in reperes:
		draw_circle(c+cle[0].rotated(m.lacet).limit_length(82.),cle[1],cle[2])
	draw_colored_polygon(PackedVector2Array([c+Vector2(0,-9),c+Vector2(7,7),c+Vector2(0,4),c+Vector2(-7,7)]),CLAIR)

var reperes=[]
func point_radar(p,r,c):
	var delta=p-m.position_pilote
	reperes.append([Vector2(delta.x,delta.z)*1.42,r,c])

func situer():
	reperes.clear()
	for i in range(0,m.front.bleus.size(),5):point_radar(m.front.bleus[i].pos,2.,MENTHE)
	for i in range(0,m.front.rouges.size(),3 if m.front.rouges.size()>40 else 1):
		point_radar(m.front.rouges[i].pos,2. if m.front.rouges.size()>12 else 3.8,ROUGE)
	for i in 2:
		if m.front.chars[i]>0:point_radar(m.centre(i),4.8,OR)
	point_radar(m.front.POSTE,4.5,Color("61b8ff"))

func _draw():
	if not m:return
	var c=size*.5
	if m.fin:
		bilan(c)
		return
	var f=m.front
	if m.coup>0.:draw_rect(Rect2(Vector2.ZERO,size),Color(1.,.18,.06,m.coup*.56))
	fond(Rect2(22,22,255,100),MER)
	txt(Vector2(40,54),["TABA 01","RAPPEL","AU SOL"][m.mode],21,MENTHE)
	txt(Vector2(185,54),"%d PV"%ceili(m.vie),18,CLAIR)
	draw_rect(Rect2(40,66,215,7),Color("3a5164"))
	draw_rect(Rect2(40,66,215*m.vie/100.,7),MENTHE if m.vie>29. else ROUGE)
	txt(Vector2(40,101),"%d alliés   •   %d hostiles"%[f.bleus.size(),f.rouges.size()],18)
	fond(Rect2(c.x-260,22,520,86),MER)
	var reste=ceili(m.Duree-f.horloge)
	txt(Vector2(c.x-260,53),"VAGUE   %d / 3       •       %d:%02d"%[f.numero,floori(reste/60.),reste%60],17,OR,520)
	txt(Vector2(c.x-260,87),objectif(),23,CLAIR,520)
	radar()
	bouton("menu","Menu")
	bouton("pause","Reprise" if m.plage.pause else "Pause")
	if m.plage.pause:
		fond(Rect2(c-Vector2(317,105),Vector2(634,210)),MER)
		txt(c+Vector2(-300,-51),"Bataille en pause",28,OR,600)
		txt(c+Vector2(-300,-6),"Glisse pour orienter la vue. Touche une cible pour tirer.",20,CLAIR,600)
		txt(c+Vector2(-300,29),"Cibler recentre la vue. Maintiens Tir pour enchaîner.",20,CLAIR,600)
		txt(c+Vector2(-300,66),"Au sol, rejoins le cercle après la dernière vague.",20,CLAIR,600)
		return
	if m.duree_message>0.:
		fond(Rect2(c.x-280,121,560,46),MER)
		txt(Vector2(c.x-280,151),m.message,19,MENTHE,560)
	for i in 2:
		if f.chars[i]<=0 or m.cam.is_position_behind(m.centre(i)):continue
		var point=m.cam.unproject_position(m.centre(i))-Vector2(0,51)
		if point.y<185. or point.y>size.y-50.:continue
		fond(Rect2(point-Vector2(53,21),Vector2(106,38)),MER)
		txt(point+Vector2(-53,2),"AAT 0%d"%(i+1),17,OR,106)
		draw_rect(Rect2(point+Vector2(-41,8),Vector2(82.*f.chars[i]/12.,4)),ROUGE)
	if m.pret():
		var cap=m.front.POSTE-m.position_pilote
		var angle=wrapf(m.lacet-atan2(-cap.x,-cap.z),-PI,PI)
		var d=Vector2(sin(angle),-cos(angle))
		var fl=c+d*94.
		draw_colored_polygon(PackedVector2Array([fl+d*18.,fl-d*7.+d.orthogonal()*11.,fl-d*7.-d.orthogonal()*11.]),OR)
		if m.capture>0.:draw_arc(c,64,-PI/2,-PI/2+TAU*m.capture/4.,48,MENTHE,6,true)
	var reticule=c
	if m.dehors and m.mode==m.Mode.VOL:reticule=m.cam.unproject_position(m.position_pilote-m.regard().z*26.)
	draw_arc(reticule,20,0.,TAU,32,Color("001320"),4,true)
	draw_arc(reticule,20,0.,TAU,32,OR if m.temoin>0 else CLAIR,2,true)
	for d in [Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT]:draw_line(reticule+d*10,reticule+d*28,CLAIR,2,true)
	draw_circle(reticule,2.4,MENTHE)
	if m.mode==m.Mode.DESCENTE:return
	draw_circle(centre(),112,Color("061a298f"))
	draw_arc(centre(),110,0.,TAU,64,Color("d4fcff96"),3,true)
	draw_circle(centre()+axe*77,38,Color("89eed9cf"))
	bouton("tir","TIR" if m.mode==m.Mode.SOL else "CANON",Color("ac523a") if feu else Color("096653"))
	bouton("viser","Cibler")
	if m.mode==m.Mode.VOL:
		bouton("rappel","Rappel",Color("8a5227"))
		bouton("vue","Vue canon" if m.dehors else "Vue externe")
		bouton("altitude","Vol bas" if m.altitude>10. else "Prendre hauteur")
