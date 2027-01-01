extends Node3D
# Réutilise les lots de la 145 et son stock de faisceaux. Aucun nœud par projectile.
var jeu
var armee
var front
var fx
var lots=[]
var cordes=[]
var corde
var canon
var fusil
var repere
var prochain=0
var recul=0.
var balise
var fin_tirs=[]

func mat(c:String,lueur=false):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	m.metallic=0. if lueur else .55
	m.roughness=.43
	if lueur:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func tube(parent,p:Vector3,r:float,h:float,m):
	var n=MeshInstance3D.new()
	var forme=CylinderMesh.new()
	forme.top_radius=r
	forme.bottom_radius=r
	forme.height=h
	forme.radial_segments=12
	forme.rings=1
	forme.material=m
	n.mesh=forme
	parent.add_child(n)
	n.position=p
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func arme(cam,paire:bool):
	var root=Node3D.new()
	cam.add_child(root)
	var acier=mat("344b5c")
	var joint=mat("0b1823")
	var bleu=mat("54e4fa",true)
	var laiton=mat("c68a49")
	for signe in ([-1.,1.] if paire else [1.]):
		var pivot=Node3D.new()
		root.add_child(pivot)
		pivot.position=Vector3(signe*(.43 if paire else .21),-.237 if paire else -.18,-.63)
		pivot.rotation.y=signe*.16
		pivot.rotation.x=-1.38
		var rayon=.092 if paire else .049
		for info in [[-.17,1.38,.29,acier],[.0,1.24,.05,laiton],[.035,1.06,.04,joint],[.24,.79,.41,acier],[.39,.84,.022,bleu],[.49,1.,.11,joint],[.55,.91,.016,laiton],[.56,.62,.016,bleu]]:
			tube(pivot,Vector3.UP*info[0],rayon*info[1],info[2],info[3])
		for j in 4:tube(pivot,Vector3.UP*(.08+j*.058),rayon*.89,.021,joint)
	return root

func installer(p,f):
	jeu=p
	armee=p.armee
	fx=p.fx
	front=f
	# Les lots de démonstration restent cachés et ne produisent plus de tirs.
	armee.hide()
	# Les lots fixes ne servent plus pendant le combat.
	for lot in armee.get_children():
		if lot is MultiMeshInstance3D:lot.multimesh.visible_instance_count=0
	for tir in fx.tirs:
		for i in range(2,7):tir[i].hide()
		fin_tirs.append(-10.)
	var index={}
	var champs=[]
	for n in armee.get_children():
		if n is MeshInstance3D:champs.append(n)
	for u in front.tous:
		var n=u.corps
		var cle=[n.mesh,n.material_override]
		if not index.has(cle):
			index[cle]=lots.size()
			lots.append([[],null,null,0.,1.])
		u.lot=index[cle]
		lots[u.lot][0].append(u)
		if u.camp=="Droideka" and not champs.is_empty():
			u.bouclier=champs.pop_front()
			u.bouclier.reparent(self)
	for cle in index:
		var lot=lots[index[cle]]
		var exemple=lot[0][0]
		var loin=cle[0]
		var pres=loin
		if exemple.allie:
			pres=load(loin.resource_path.replace("gardeL","garde"))
			lot[3]=121.
		elif exemple.camp=="Droideka":
			loin=preload("res://iska/modeles/BouclierLoin.res")
			lot[3]=529.
			lot[4]=.717
		lot[2]=regiment(loin,cle[1],lot[0].size())
		if lot[3]>0.:lot[1]=regiment(pres,cle[1],lot[0].size())
	var cable=mat("252f39")
	for i in 30:
		var c=tube(self,Vector3.ZERO,.032,1.,cable)
		c.hide()
		cordes.append(c)
	corde=tube(self,Vector3.ZERO,.045,1.,cable)
	corde.hide()
	canon=arme(p.cam,true)
	fusil=arme(p.cam,false)
	fusil.hide()
	balise=Node3D.new()
	add_child(balise)
	balise.position=f.POSTE
	var anneau=TorusMesh.new()
	anneau.inner_radius=3.88
	anneau.outer_radius=4.
	anneau.rings=48
	anneau.ring_segments=6
	anneau.material=mat("ffc46e",true)
	var marqueur=MeshInstance3D.new()
	balise.add_child(marqueur)
	marqueur.mesh=anneau
	marqueur.position.y=.12
	repere=tube(balise,Vector3.UP*2.,.053,4.,anneau.material)
	actualiser()

func regiment(mesh,m,n):
	var lot=armee.regiment(mesh,m,n)
	var vue=armee.get_child(-1)
	vue.reparent(self)
	return lot

func fil(m,p:Vector3,q:Vector3):
	m.visible=true
	m.position=(p+q)*.5
	var axe=q-p
	if axe.length_squared()<.0001:
		m.hide()
		return
	m.basis=Basis(Quaternion(Vector3.UP,axe.normalized())).scaled_local(Vector3(1.,maxf(.01,axe.length()),1.))

func actualiser():
	for lot in lots:
		var petit=0
		var grand=0
		for u in lot[0]:
			var actif=u.vie>0 and (u.vague==0 or u.descente>0. or (u.vague>0 and u.vague<=front.numero))
			if u.bouclier:
				u.bouclier.visible=actif and u.vie>=3
				if u.bouclier.visible:u.bouclier.position=u.pos+Vector3.UP*.94
			if not actif:continue
			var t=Transform3D(u.base,u.pos)
			if u.pos.distance_squared_to(jeu.cam.position)<lot[3]:
				lot[1].set_instance_transform(grand,t)
				grand+=1
			else:
				if lot[4]!=1.:t.basis=t.basis.scaled(Vector3.ONE*lot[4])
				lot[2].set_instance_transform(petit,t)
				petit+=1
		if lot[1]:lot[1].visible_instance_count=grand
		lot[2].visible_instance_count=petit
	for s in front.soute:
		var c=cordes[s.rang]
		if s.descente>0. and s.vague<0:fil(c,s.depart,s.pos-Vector3.UP*.08)
		else:c.hide()

func projectile(p:Vector3,q:Vector3,camp:int,fort:bool):
	var d=q-p
	if d.length_squared()<.02:return
	var i=prochain
	prochain=(prochain+1)%fx.tirs.size()
	var f=fx.tirs[i]
	f[0]=p
	f[1]=q
	f[9]=fort
	f[10]=clampf(d.length()/(80. if fort else 66.),.085,.76)
	fin_tirs[i]=jeu.temps
	var axe=d.normalized()
	var b=Basis.looking_at(axe,Vector3.UP if absf(axe.y)<.99 else Vector3.RIGHT)
	var r=.108 if fort else .05
	f[2].basis=b*Basis.from_scale(Vector3(r,r,1.7 if fort else .97))
	f[3].basis=b*Basis.from_scale(Vector3(.5*r,1.1*r,1.51 if fort else .88))
	f[2].material_override=fx.traits[camp]
	f[3].material_override=fx.pointes[camp]
	f[4].material_override=fx.flash[camp]
	for j in range(2,7):f[j].hide()

func animer(dt:float):
	var t=jeu.temps
	fx.vagues.set_shader_parameter("heure",t)
	for m in fx.colonnes:m.set_shader_parameter("heure",t)
	for i in fin_tirs.size():
		if fin_tirs[i]<0.:continue
		var f=fx.tirs[i]
		var age=t-fin_tirs[i]
		var impact=age-f[10]
		for k in [2,3,4]:
			f[k].visible=impact<0.
			if f[k].visible:f[k].position=f[0].lerp(f[1],age/f[10])
		f[5].visible=impact>=0 and impact<.19
		if f[5].visible:
			f[5].position=f[1]
			f[5].scale=Vector3.ONE*(1.-impact/.19)*(4. if f[9] else 1.65)
		if impact>=.19:fin_tirs[i]=-1.
	recul=maxf(0.,recul-dt)
	canon.position.z=recul*.45
	fusil.position.z=recul*.35
	repere.position.y=2.+.16*sin(t*3.)
