extends "res://examen127/Relief.gd"
var modeles=preload("res://atelier128/Modeles.gd").new()
var zoom=false
var suivi=""
var libre=true

func cadrer():
	if not terrain or size.y<2 or size.x<2:return
	var w=terrain.largeur
	var h=terrain.hauteur
	centre=Vector3(w*.5,.35,h*.5)
	if zoom and jeu:
		centre=sol(jeu.heros.case.x,jeu.heros.case.y)
		w=minf(w,12.)
		h=minf(h,9.)
	var angle=deg_to_rad(azimut*90.+18.)
	var dir=Vector3(sin(angle),1.45,cos(angle)).normalized()
	camera.position=centre+dir*60.
	camera.look_at(centre)
	var largeur=w*absf(cos(angle))+h*absf(sin(angle))
	var hauteur=(w*absf(sin(angle))+h*absf(cos(angle)))*.824+2.6
	camera.size=maxf(hauteur,largeur*size.y/size.x)*1.06
	actualiser()
	marqueurs.queue_redraw()

func actualiser():
	ecran.render_target_update_mode=SubViewport.UPDATE_ALWAYS if libre and modeles.anime else SubViewport.UPDATE_ONCE
	volumes.process_mode=Node.PROCESS_MODE_INHERIT if libre else Node.PROCESS_MODE_DISABLED

func afficher_objet(o):
	if o.type=="dessin":
		super.afficher_objet(o)
		return
	var c=Color(Carte.TEINTES.get(o.couleur,o.couleur))
	var w=float(o.l)
	var h=float(o.h)
	var a=Vector3(o.x+w*.5,0,o.y+h*.5)
	if modeles.placer(volumes,o,a,w,h):return
	if o.has("volume"):
		var v=o.volume
		forme(a+Vector3.UP*(v[2]+v[1]*.5),Vector3(w,v[1],h),c,v[0],deg_to_rad(v[3]))
		return
	super.afficher_objet(o)

func pion128(case_v,c,n,o={},cle=""):
	var a=sol(case_v.x,case_v.y)
	forme(a+Vector3.UP*.07,Vector3(.89,.12,.89),c,"rond")
	if modeles.placer(volumes,o,a+Vector3.UP*.14,.96,.96,cle):
		liste.append([a+Vector3.UP*1.6,n,c])
		return
	forme(a+Vector3.UP*.43,Vector3(.47,.59,.36),c)
	forme(a+Vector3.UP*.88,Vector3(.42,.42,.42),c.lightened(.25),"sphere")
	forme(a+Vector3(0,.87,.17),Vector3(.36,.1,.09),Color("162430"))
	liste.append([a+Vector3.UP*1.27,n,c])

func construire(p,partie):
	var cle_plan=JSON.stringify([p.id,p.version,partie!=null])
	if suivi!=cle_plan:
		suivi=cle_plan
		modeles.positions={}
		if modeles.bib:modeles.bib.liberer()
	modeles.debut()
	terrain=p
	jeu=partie
	lots.clear()
	liste.clear()
	for enfant in volumes.get_children():
		volumes.remove_child(enfant)
		enfant.queue_free()
	var w=p.largeur
	var h=p.hauteur
	forme(Vector3(w*.5,-.21,h*.5),Vector3(w,.38,h),Color("183541"))
	for i in int(w)+1:forme(Vector3(i,-.01,h*.5),Vector3(.023,.016,h),Color("37606a"))
	for i in int(h)+1:forme(Vector3(w*.5,-.01,i),Vector3(w,.016,.023),Color("37606a"))
	for o in p.objets.values():
		if o.type in ["decor","dessin"]:afficher_objet(o)
		if o.type=="regle":forme(sol(o.x,o.y)+Vector3.UP*.075,Vector3(.8,.08,.8),Color("c49bff"),"rond")
	for id in p.ordre:
		var b=p.objets[id]
		if partie and b!=partie.but():continue
		var point=sol(b.x,b.y)
		forme(point+Vector3.UP*.16,Vector3(.79,.12,.79),Color("ffcd69"),"bloc",PI*.25)
		liste.append([point+Vector3.UP*.48,str(p.ordre.find(id)+1),Color("ffdc61")])
	if partie:
		for u in partie.unites:
			if not partie.actif(u):continue
			if u==partie.heros:pion128(u.case,Color("53ffd0"),"Toi")
			else:
				var o=p.objets[u.id]
				var cle=u.id+"#"+str(u.rang)
				if o.has("transport") and u.tour==partie.tour and not modeles.positions.has(cle):
					var nav=p.objets[o.transport]
					modeles.positions[cle]=Vector3(nav.x+nav.l*.5,.34,nav.y+nav.h*.5)
				pion128(u.case,Color("66bfff" if u.camp=="ami" else "ff826c"),str(partie.effectif(u)),p.objets[u.id],u.id+"#"+str(u.rang))
		for tir in partie.tirs:
			var d=tir[1]-tir[0]
			if d!=Vector2i.ZERO:forme((sol(tir[0].x,tir[0].y)+sol(tir[1].x,tir[1].y))*.5+Vector3.UP*.68,Vector3(.048,.05,d.length()),Color("98faff" if tir[2]=="ami" else "ff8765"),"bloc",atan2(d.x,d.y))
	else:
		for o in p.objets.values():
			if o.type=="groupe":
				var points=o.get("formation",[[o.x,o.y]])
				for j in points.size():
					var n=int(o.n)/points.size()+int(j<int(o.n)%points.size())
					pion128(Vector2i(points[j][0],points[j][1]),Color("66bfff" if o.camp=="ami" else "ff826c"),str(n)+("+" if o.tour else ""),o)
		if p.depart:pion128(Vector2i(p.depart[0],p.depart[1]),Color("53ffd0"),"Toi")
	modeles.positions=modeles.suivantes
	for type in lots:
		var lot=MultiMesh.new()
		lot.transform_format=MultiMesh.TRANSFORM_3D
		lot.use_colors=true
		lot.mesh=formes[type]
		lot.instance_count=lots[type].size()
		for i in lot.instance_count:
			lot.set_instance_transform(i,lots[type][i][0])
			lot.set_instance_color(i,lots[type][i][1])
		var groupe=MultiMeshInstance3D.new()
		groupe.multimesh=lot
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.85
		groupe.material_override=mat
		volumes.add_child(groupe)
	cadrer()
