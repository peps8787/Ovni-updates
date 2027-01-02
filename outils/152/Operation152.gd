extends RefCounted

static func valide(p,o):
	if not o is Array or o.size()!=14:return false
	if not p.ligne148(o[0],[-18,-33,40,2,120,0,0],[18,-27,300,12,300,2,3]):return false
	for i in 4:
		if not p.ligne148(o[i+1],[-12,[6,-18,-26,-33][i],12,0],[12,[18,-6,-13,-18][i],32,2]):return false
	if not p.ligne148(o[5],[0,15,15,15,15,8,6],[23,29,29,29,29,70,12]):return false
	var n=0
	for i in range(6,14):
		if not p.ligne148(o[i],[0,0,0,0,0,0,0,0,0],[5,5,5,5,5,5,5,5,5]):return false
		for v in o[i]:
			if v>=3:n+=1
	return n>=4 and n<=28

# Les mêmes volumes servent au rendu, au banc et aux collisions de la mission.
static func sol(o,chars,pieces):
	var tons=[["c39462","684642","ffbf53"],["b8d5df","435779","41f0ff"],["51404a","2e2338","ff632d"],["708480","273547","e5ed67"]][o[0][6]]
	var fond=Color(tons[0])
	var mur=Color(tons[1])
	var feu=Color(tons[2])
	var volumes=[]
	var cible=Vector3(o[0][0],0,o[0][1])
	pieces.append([Vector3(0,-.55,-6),Vector3(450,1,450),fond.darkened(.24)])
	for r in 8:
		for c in 9:
			var code=o[6+r][c]
			var p=Vector3(c*8-32,0,r*8-35)
			var teinte=[fond,mur.lightened(.18),fond.lightened(.32),fond,fond,fond][code]
			pieces.append([p-Vector3.UP*.11,Vector3(8,.2,8),teinte])
			if code==1 or code==2:
				for k in [-1,1]:
					pieces.append([p+Vector3(k*3.6,-.005,0),Vector3(.12,.008,7.7),feu])
			if code<3 or c==4 or p.distance_to(cible)<7.:continue
			var dim=[Vector3(4,9,4),Vector3(6,3,3),Vector3(5,4,5)][code-3]
			var box=AABB(p-Vector3(dim.x*.5,.3,dim.z*.5),dim+Vector3.UP*.3)
			var libre=true
			for b in chars:
				if b.grow(.7).intersects(box):libre=false
			if not libre:continue
			volumes.append(box)
			pieces.append([p+Vector3.UP*dim.y*.5,dim,mur])
			for j in (3 if code==3 else 1):
				pieces.append([p+Vector3.UP*(dim.y-.4-j*2),Vector3(dim.x+.04,.29,dim.z+.04),feu])
			pieces.append([p+Vector3.UP*(dim.y-.1),Vector3(dim.x+.08,.2,dim.z+.08),fond])
	for j in 28:
		var v=Vector3.FORWARD.rotated(Vector3.UP,j*TAU/28.)
		pieces.append([cible+v*3.8,Vector3(.58,.04,.58),feu])
	return volumes

static func placer(f,liste,v,pris):
	var cols=v[2]
	var lignes=ceili(float(liste.size())/cols)
	for i in liste.size():
		var s=liste[i]
		var col=i%cols
		var rang=floori(float(i)/cols)
		var x=col-(cols-1)*.5
		var z=rang-(lignes-1)*.5
		if v[3]==1:x+=(rang%2)*.5
		if v[3]==2:z+=(absf(x)-cols*.25)*(.55 if s.allie else -.55)
		var origine=Vector2i(clampi(roundi(v[0]+x*1.6),-35,35),clampi(roundi(v[1]+z*1.65),-36,22))
		var trouve=false
		for rayon in 18:
			for j in maxi(1,rayon*8):
				var t=j*TAU/maxi(1,rayon*8)
				var q=origine+Vector2i(roundi(cos(t)*rayon),roundi(sin(t)*rayon))
				if q in pris or absi(q.x)>36 or q.y< -37 or q.y>23:continue
				var pos=Vector3(q.x,0,q.y)
				if not f.libre(pos,1.05 if s.camp=="Droideka" else .42):continue
				s.pos=pos
				s.initiale=pos
				pris[q]=true
				trouve=true
				break
			if trouve:break
		if not trouve:return false
	return true

static func deployer(f,o):
	var pris={}
	if not placer(f,f.bleus,o[1],pris):return false
	for i in 3:
		var groupe=[]
		for s in f.reserve:
			if s.vague==i+1:groupe.append(s)
		if not placer(f,groupe,o[i+2],pris):return false
	return true

static func apercu(parent,f):
	var lots={}
	for s in f.tous:
		if s.vague<0:continue
		var cle=[s.corps.mesh,s.corps.material_override]
		if not lots.has(cle):lots[cle]=[]
		lots[cle].append(Transform3D(s.base,s.initiale))
	for cle in lots:
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=cle[0]
		m.instance_count=lots[cle].size()
		for i in m.instance_count:m.set_instance_transform(i,lots[cle][i])
		var vue=MultiMeshInstance3D.new()
		vue.multimesh=m
		vue.material_override=cle[1]
		parent.add_child(vue)
