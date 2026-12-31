extends Control
const Marche=preload("res://libre130/Marche.gd")
const Terrain=preload("res://libre130/Terrain.gd")
const Modeles=preload("res://atelier128/Modeles.gd")
var vue
var ecran=SubViewport.new()
var terrain=Terrain.new()
var camera=Camera3D.new()
var jeu
var pilote
var corps={}
var trajets={}
var immobilite={}
var dernier={}
var viseur
var indicateur
var etat
var conseils
var moteur
var actions
var selection
var balise=MeshInstance3D.new()
var curseur=Vector2.ZERO
var origine=Vector2.ZERO
var gauche=-1
var droite=-1
var vue_x=0.
var vue_y=-.12
var feu=false
var saut=false
var pouvoir=""
var temps=0.
var temps_essai=0.
var distance=0.
var points=[]
var derniere_case
var passage=false
var incidents=[]
var touches={}
var session=""

var termine=false
var controle=0.
var fps_min=INF
var detail=""

func panneau(parent,texte,taille=18):
	var l=Label.new()
	l.text=texte
	l.add_theme_font_size_override("font_size",taille)
	l.add_theme_color_override("font_color",Color("eefaff"))
	l.add_theme_color_override("font_outline_color",Color("091524"))
	l.add_theme_constant_override("outline_size",5)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func bouton(parent,titre,action,principal=false):
	var b=Button.new()
	b.text=titre
	b.custom_minimum_size=Vector2(90,56)
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_stylebox_override("normal",vue.style("087460" if principal else "16334b",10))
	b.pressed.connect(action)
	b.focus_mode=Control.FOCUS_NONE
	parent.add_child(b)
	return b

func lancer(v):
	vue=v
	jeu=Marche.new(v.version)
	jeu.monde=self
	session=Crypto.new().generate_random_bytes(8).hex_encode()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var fond=SubViewportContainer.new()
	fond.stretch=true
	fond.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ecran.own_world_3d=true
	ecran.gui_disable_input=true
	fond.add_child(ecran)
	ecran.add_child(terrain)
	terrain.creer(jeu.p,v.g.bib)
	ecran.add_child(camera)
	camera.near=.04
	camera.far=maxf(180,terrain.taille.length())
	camera.fov=73
	camera.current=true
	balise.mesh=CylinderMesh.new()
	balise.mesh.height=1.7
	balise.mesh.top_radius=.025
	balise.mesh.bottom_radius=.28
	balise.material_override=matiere(Color("ffbe49"))
	terrain.add_child(balise)
	synchroniser()
	pilote=corps.joueur
	if jeu.but().has("x"):
		var dir=terrain.point(jeu.but().x,jeu.but().y)-pilote.position
		vue_x=atan2(-dir.x,-dir.z)
	cadrer()
	var haut=HBoxContainer.new()
	add_child(haut)
	haut.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	haut.offset_left=16
	haut.offset_right=-16
	haut.offset_top=10
	var titres=VBoxContainer.new()
	entete(titres,haut)
	bouton(haut,"Retour",fermer)
	viseur=panneau(self,"＋",29)
	viseur.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	indicateur=panneau(self,"",17)
	indicateur.set_anchors_preset(Control.PRESET_CENTER)
	indicateur.position=size*.5+Vector2(-80,36)
	actions=HBoxContainer.new()
	add_child(actions)
	actions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	actions.grow_vertical=Control.GROW_DIRECTION_BEGIN
	actions.offset_right=-20
	actions.offset_bottom=-20
	if jeu.pouvoirs:
		selection=OptionButton.new()
		selection.fit_to_longest_item=false
		selection.custom_minimum_size.x=145
		actions.add_child(selection)
		for o in jeu.pouvoirs:selection.add_item(o.nom)
		bouton(actions,"Activer",utiliser)
	bouton(actions,"Saut",bond)
	bouton(actions,"Tirer",tirer,true)
	conseils=panneau(self,"Glisse à gauche pour marcher  ·  à droite pour regarder",16)
	conseils.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	conseils.position.y-=100
	ecrire("debut3d",{"depart":xyz(pilote.position),"triangles_collision":terrain.triangles,"visite":jeu.visite,"copie_temple":terrain.temple,"avertissements":terrain.anomalies+terrain.modeles.messages})
	actualiser()

func entete(titres,haut):
	titres.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	titres.mouse_filter=Control.MOUSE_FILTER_IGNORE
	haut.add_child(titres)
	etat=panneau(titres,"",20)
	moteur=panneau(titres,"",17)
	for l in [etat,moteur]:
		l.clip_text=true
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _draw():
	var a=origine if gauche>=0 else Vector2(114,size.y-122)
	draw_circle(a,72,Color(.02,.13,.19,.52))
	draw_arc(a,72,0,TAU,48,Color(.45,.91,.89,.75),2,true)
	draw_circle(a+curseur*51,24,Color(.49,.97,.86,.86))

func _gui_input(e):
	var idx=0
	var debut=false
	var fin=false
	var glisse=false
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		idx=e.index+1
		glisse=e is InputEventScreenDrag
	elif e is InputEventMouseButton or e is InputEventMouseMotion:
		if e.device==InputEvent.DEVICE_ID_EMULATION:return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:return
		glisse=e is InputEventMouseMotion
	else:return
	if not glisse:
		debut=e.pressed
		fin=not debut
	if debut:
		if e.position.x<size.x*.45:
			gauche=idx
			origine=e.position
		else:droite=idx
	if fin:
		if idx==gauche:
			gauche=-1
			curseur=Vector2.ZERO
		if idx==droite:droite=-1
	if glisse:
		if idx==gauche:curseur=((e.position-origine)/68.).limit_length()
		if idx==droite:
			vue_x-=e.relative.x*.006
			vue_y=clampf(vue_y-e.relative.y*.005,-1.35,1.35)
	queue_redraw()
	accept_event()

func bond():saut=true
func tirer():feu=true
func utiliser():
	var r=jeu.pouvoirs[selection.selected]
	if jeu.disponible(r):pouvoir=r.nom
	else:conseils.text="Pouvoir en recharge ou déjà utilisé"

func matiere(c):
	var m=StandardMaterial3D.new()
	m.albedo_color=c
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func creer(u):
	var cle=jeu.index(u)
	var b=CharacterBody3D.new()
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=.24
	col.shape.height=1.46
	col.position.y=.74
	b.add_child(col)
	b.collision_layer=2
	b.collision_mask=3
	b.floor_snap_length=.25
	b.position=terrain.point(u.case.x,u.case.y)+Vector3.UP*.1
	b.set_meta("objet",cle)
	terrain.add_child(b)
	corps[cle]=b
	if u==jeu.heros:return
	b.set_meta("groupe",u.id)
	var o=jeu.p.objets[u.id]
	var sc=1.
	if o.has("espace"):
		var a=o.espace
		b.position=Vector3(a[0],a[1]+.1,a[2])+Vector3(u.case.x-o.x,0,u.case.y-o.y)*terrain.pas
		b.rotation.y=deg_to_rad(a[3])
		sc=a[4]
	var teinte=Color("49d6ff" if u.camp=="ami" else "ff725e")
	if not terrain.modeles.placer(b,o,Vector3.ZERO,sc,sc,cle):
		var m=MeshInstance3D.new()
		m.mesh=CapsuleMesh.new()
		m.scale=Vector3(.51,.73,.51)
		m.position.y=.74
		m.material_override=matiere(teinte)
		b.add_child(m)
	elif o.get("animation","auto") not in ["fixe","auto"] and not b.find_children("*","AnimationPlayer",true,false):
		signaler(cle,"Animation demandée sans lecteur.")
	for n in b.find_children("*","CollisionObject3D",true,false):
		n.collision_mask=0
		n.collision_layer=0
	var nom=Label3D.new()
	nom.text=u.nom+" × "+str(jeu.effectif(u))
	nom.modulate=teinte
	nom.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	nom.position.y=1.81
	nom.font_size=38
	b.add_child(nom)

func synchroniser():
	for u in jeu.unites:
		var cle=jeu.index(u)
		if jeu.actif(u) and not corps.has(cle):creer(u)
		elif not jeu.actif(u) and corps.has(cle) and u!=jeu.heros:
			corps[cle].queue_free()
			corps.erase(cle)
	balise.visible=jeu.but().has("x")
	if balise.visible:balise.position=terrain.point(jeu.but().x,jeu.but().y)+Vector3.UP*.85

func ligne(u,v):
	var a=corps.get(jeu.index(u))
	var b=corps.get(jeu.index(v))
	if not a or not b:return false
	if a.position.distance_to(b.position)>u.profil[1]*maxf(terrain.pas.x,terrain.pas.z):return false
	var q=PhysicsRayQueryParameters3D.create(a.position+Vector3.UP,b.position+Vector3.UP,1)
	q.hit_back_faces=true
	return terrain.get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func cible():
	var resultat
	var angle=.90
	for u in jeu.unites:
		if not jeu.actif(u) or u.camp!="ennemi" or not corps.has(jeu.index(u)):continue
		var d=corps[jeu.index(u)].position+Vector3.UP-camera.position
		var alignement=-camera.basis.z.dot(d.normalized())
		if alignement>angle and ligne(jeu.heros,u):
			angle=alignement
			resultat=u
	return resultat

func rayon(u,v):
	var a=corps[jeu.index(u)].position+Vector3.UP
	var b=corps[jeu.index(v)].position+Vector3.UP
	if a.distance_to(b)<.001:return
	var m=MeshInstance3D.new()
	m.mesh=BoxMesh.new()
	m.mesh.size=Vector3(.035,.035,a.distance_to(b))
	m.position=a.lerp(b,.5)
	m.material_override=matiere(Color("67ffe8" if u.camp=="ami" else "ff8551"))
	terrain.add_child(m)
	m.look_at(b,Vector3.RIGHT if is_zero_approx(Vector2(a.x-b.x,a.z-b.z).length()) else Vector3.UP)
	m.create_tween().tween_callback(m.queue_free).set_delay(.16)

func signaler(cle,raison):
	var id=cle+" "+raison
	if touches.has(id):
		touches[id].occurrences+=1
		return
	var ev={"acteur":cle,"incident":raison,"tour":jeu.tour,"occurrences":1,"xyz":xyz(corps[cle].position) if corps.has(cle) else []}
	touches[id]=ev
	incidents.append(ev)

func cadrer():
	camera.position=pilote.position+Vector3.UP*1.29
	camera.rotation=Vector3(vue_y,vue_x,0)

func _exit_tree():
	if jeu:jeu.monde=null

func diriger(cle,b,dt):
	var d=Vector3.ZERO
	if cle=="joueur":
		var v=(curseur+Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
		d=Vector3(v.x,0,v.y).rotated(Vector3.UP,vue_x)*3.9
		if saut and b.is_on_floor():b.velocity.y=5.8
		saut=false
	elif trajets.has(cle):
		var trajet=trajets[cle]
		while trajet.size() and b.position.distance_to(trajet[0])<.43:trajet.pop_front()
		if trajet.size():
			d=trajet[0]-b.position
			d.y=0
			d=d.normalized()*2.2
			b.rotation.y=atan2(d.x,d.z)
	b.velocity.x=d.x
	b.velocity.z=d.z
	b.velocity.y=maxf(-18.,b.velocity.y-15.*dt)
	var avant=b.position
	b.move_and_slide()
	b.position.x=clampf(b.position.x,.24,terrain.taille.x-.24)
	b.position.z=clampf(b.position.z,.24,terrain.taille.z-.24)
	var pas=Vector2(b.position.x-avant.x,b.position.z-avant.z).length()
	if cle=="joueur":
		distance+=pas
		if pas>.002:jeu.marche=true
		var cell=terrain.case_sol(b.position)
		if cell!=derniere_case:
			derniere_case=cell
			jeu.traversees.append(cell)
			if jeu.but().get("mode")=="atteindre" and cell==Vector2i(jeu.but().x,jeu.but().y):passage=true
	elif dernier.get(cle)!=bool(pas>.002):
		dernier[cle]=pas>.002
		var nom=jeu.p.objets[b.get_meta("groupe")].get("animation","auto")
		for lecteur in b.find_children("*","AnimationPlayer",true,false):
			var anim=Modeles.animation(lecteur,nom,dernier[cle])
			if anim:lecteur.play(anim,.14)
	if d.length()>.3 and pas<dt*.1:
		immobilite[cle]=immobilite.get(cle,0.)+dt
		if immobilite[cle]>.55:
			var choc=b.get_last_slide_collision()
			var id=choc.get_collider().get_meta("objet","décor") if choc and choc.get_collider() else "bord"
			signaler(cle,"Déplacement bloqué • "+str(id))
	else:immobilite[cle]=0.

func chemins():
	trajets.clear()
	for cle in jeu.destinations:
		if not corps.has(cle):continue
		var dest=jeu.destinations[cle]
		var point=terrain.point(dest.x,dest.y)
		var b=corps[cle]
		var carte=terrain.region.get_navigation_map()
		if not terrain.pret or NavigationServer3D.map_get_iteration_id(carte)==0:
			if terrain.source==null:signaler(cle,"Navigation indisponible")
			continue
		var chemin=NavigationServer3D.map_get_path(carte,b.position,point,true)
		if not chemin.size() or chemin[-1].distance_to(point)>1.2:signaler(cle,"Cible de navigation inaccessible")
		if chemin.size():trajets[cle]=Array(chemin)

func xyz(v):
	return [snappedf(v.x,.001),snappedf(v.y,.001),snappedf(v.z,.001)]

func ecrire(type,extra):
	var ev={"type":type,"carte":jeu.p.id,"version":jeu.p.version,"session":session,"tour":jeu.tour,"pv":jeu.heros.pv,"fin":jeu.fin,"fps":Engine.get_frames_per_second()}
	ev.merge(extra)
	return vue.g.noter(ev)

func tour():
	var avant={}
	for u in jeu.unites:
		var cle=jeu.index(u)
		if corps.has(cle):
			u.case=terrain.case_sol(corps[cle].position)
			avant[cle]=u.case
	var tir=cible() if feu else null
	if feu and not tir:detail="Aucune cible visible à portée"
	else:detail=""
	if feu and not tir:signaler("joueur","Tir sans cible visible à portée")
	if not jeu.pas_libre(tir,pouvoir):
		detail="Action refusée • "+jeu.info
		signaler("joueur",detail)
	else:
		synchroniser()
		for u in jeu.unites:
			var cle=jeu.index(u)
			if not corps.has(cle):continue
			var b=corps[cle]
			if avant.has(cle) and avant[cle]!=u.case:
				var delta=terrain.point(u.case.x,u.case.y)-b.position
				delta.y=0
				if b.test_move(b.global_transform,delta):
					signaler(cle,"Déplacement spécial obstrué")
					u.case=avant[cle]
				else:b.position+=delta
			for l in b.find_children("*","AnimationPlayer",true,false):
				if not l.is_playing() and l.get_animation_list().size() and u!=jeu.heros and jeu.p.objets[u.id].get("animation","auto")!="fixe":signaler(cle,"Lecture d’animation interrompue")
		for id in jeu.p.objets:
			var o=jeu.p.objets[id]
			if o.type=="decor" and o.forme=="dalle" and vue.version.objets[id].forme!="dalle":terrain.ouvrir(id)
		chemins()
		var positions={}
		for cle in corps:positions[cle]=xyz(corps[cle].position)
		var ev={"activations":jeu.declenchements.duplicate(),"positions_3d":positions,"trajet":points,"distance_m":distance,"orientation": [vue_x,vue_y],"action":jeu.journal.back(),"demande_tir":feu,"cible":jeu.index(tir) if tir else "","incidents":incidents,"rendu":terrain.modeles.messages.duplicate(),"fps_min":fps_min if is_finite(fps_min) else null,"navigation":terrain.pret,"secondes":temps_essai}
		if jeu.fin:ev.retour=jeu.fin
		if not ecrire("tour3d",ev):
			termine=true
			etat.text=vue.g.erreur
			return
		jeu.journal.clear()
		points=[]
		touches={}
		incidents=[]
	jeu.traversees.clear()
	passage=false
	jeu.marche=false
	feu=false
	pouvoir=""
	actualiser()

func actualiser():
	etat.text=jeu.objectif()
	moteur.text="PV %d   ·   Bouclier %d   ·   Tour %d   ·   %d FPS   ·   %.1f m"%[jeu.heros.pv,jeu.bouclier,jeu.tour,Engine.get_frames_per_second(),distance]
	if detail:moteur.text+="   ·   "+detail
	elif jeu.declenchements:moteur.text+="   ·   "+", ".join(jeu.declenchements)
	if jeu.fin:
		terrain.process_mode=Node.PROCESS_MODE_DISABLED
		actions.hide()
		conseils.show()
		conseils.text=jeu.fin+"   ·   Retour pour commenter ou rejouer"
		viseur.hide()
		indicateur.hide()

func _physics_process(dt):
	if not vue:return
	var s=vue.service
	if not s.autorise() or vue.g.erreur:
		fermer()
		return
	controle-=dt
	if controle<=0:
		controle=.4
		if not s.diag.verifier68():
			fermer()
			return
	if termine or jeu.fin:return
	var pause=s.suspendu or s.a.surchauffe()
	terrain.process_mode=Node.PROCESS_MODE_DISABLED if pause else Node.PROCESS_MODE_INHERIT
	if pause:
		etat.text="Pause thermique ou veille"
		return
	temps+=dt
	temps_essai+=dt
	if temps_essai>5:conseils.hide()
	if Engine.get_frames_per_second()>0:fps_min=minf(fps_min,Engine.get_frames_per_second())
	for cle in corps:diriger(cle,corps[cle],dt)
	cadrer()
	if temps>.2*points.size():points.append(xyz(pilote.position))
	if temps>=1. or (passage and temps>.12):
		temps=0.
		tour()
	if jeu.fin:return
	if balise.visible:
		var d=balise.position-pilote.position
		var a=wrapf(atan2(-d.x,-d.z)-vue_x,-PI,PI)
		indicateur.text=("← " if a>.18 else "→ " if a<-.18 else "↑ ")+"Objectif  %.1f m"%d.length()
	var ennemi=cible()
	viseur.text="◎" if ennemi else "＋"
	viseur.modulate=Color("ff856d") if ennemi else Color.WHITE

func fermer():
	if not vue:return
	ecrire("sortie3d",{"retour":jeu.fin if jeu.fin else "Essai libre interrompu","incidents":incidents,"position":xyz(pilote.position),"trajet":points,"secondes":temps_essai})
	jeu.monde=null
	terrain.modeles.bib.liberer()
	var parent=vue
	vue=null
	parent.immersion=null
	get_parent().remove_child(self)
	queue_free()
	if parent.visible and parent.service.autorise():parent.rafraichir()
