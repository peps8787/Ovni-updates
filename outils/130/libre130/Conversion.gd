extends RefCounted
# Analyse littérale. Ni ResourceLoader, ni str_to_var, ni exécution de script.
static func valeurs(s,prefixe,n):
	if not s.begins_with(prefixe+"(") or not s.ends_with(")"):return []
	var a=s.trim_prefix(prefixe+"(").trim_suffix(")").split(",")
	if a.size()!=n:return []
	var out=[]
	for v in a:
		if not v.strip_edges().is_valid_float() or not is_finite(v.to_float()) or absf(v.to_float())>10000:return []
		out.append(v.to_float())
	return out

static func attribut(s,k):
	var debut=k+'="'
	return s.split(debut,true,1)[1].get_slice('"',0) if debut in s else ""

static func pose(v):
	if v.size()!=12:return Transform3D.IDENTITY
	var t=Transform3D(Vector3(v[0],v[1],v[2]),Vector3(v[3],v[4],v[5]),Vector3(v[6],v[7],v[8]),Vector3(v[9],v[10],v[11]))
	return t if absf(t.basis.determinant())>.0001 else Transform3D.IDENTITY

static func scene(lignes,budget):
	var ressources={}
	var noeuds=[]
	var entree={}
	for ligne in lignes:
		if ligne.begins_with("["):
			entree={}
			if ligne.begins_with("[sub_resource "):
				entree.type=attribut(ligne,"type")
				ressources[attribut(ligne,"id")]=entree
			elif ligne.begins_with("[node "):
				entree={"type":attribut(ligne,"type"),"nom":attribut(ligne,"name"),"parent":attribut(ligne,"parent")}
				noeuds.append(entree)
			if (noeuds.size()+ressources.size())*131072>budget:return null
		elif entree and " = " in ligne:
			var a=ligne.split(" = ",true,1)
			if a[0] in ["size","position","albedo_color","transform","mesh","radius","height","material","material_override"]:entree[a[0]]=a[1]
	var root=Node3D.new()
	var poses={".":Transform3D.IDENTITY}
	for n in noeuds:
		var t=pose(valeurs(n.get("transform",""),"Transform3D",12))
		var pos=valeurs(n.get("position",""),"Vector3",3)
		if pos:t.origin=Vector3(pos[0],pos[1],pos[2])
		t=poses.get(n.parent,Transform3D.IDENTITY)*t
		if not t.is_finite() or t.origin.length()>10000 or t.basis.get_scale().length()>10000:continue
		poses["." if not n.parent else n.nom if n.parent=="." else n.parent+"/"+n.nom]=t
		if n.type!="MeshInstance3D":continue
		var m=ressources.get(n.get("mesh","").get_slice('"',1),{})
		var mesh
		match m.get("type"):
			"BoxMesh":
				mesh=BoxMesh.new()
				var d=valeurs(m.get("size",""),"Vector3",3)
				if d and d.min()>0:mesh.size=Vector3(d[0],d[1],d[2])
			"SphereMesh","CylinderMesh","CapsuleMesh":
				mesh=SphereMesh.new() if m.type=="SphereMesh" else CylinderMesh.new() if m.type=="CylinderMesh" else CapsuleMesh.new()
				for k in ["radius","height"]:
					if not m.get(k,"").is_valid_float():continue
					var x=m[k].to_float()
					if x>0 and x<=10000:
						if k=="radius" and mesh is CylinderMesh:
							mesh.top_radius=x
							mesh.bottom_radius=x
						else:mesh.set(k,x)
			_:continue
		var mat=ressources.get(n.get("material_override",m.get("material","")).get_slice('"',1),{})
		var c=valeurs(mat.get("albedo_color",""),"Color",4)
		if c:
			mesh.material=StandardMaterial3D.new()
			mesh.material.albedo_color=Color(c[0],c[1],c[2],c[3])
		var obj=MeshInstance3D.new()
		obj.mesh=mesh
		obj.transform=t
		root.add_child(obj)
	if root.get_child_count():return root
	root.free()
	return null

static func image(im):
	var total=0.
	var carre=0.
	var bords=0.
	var alpha=0
	var zones=[]
	var precedent=[]
	for y in 24:
		var ligne=[]
		for x in 24:
			var c=im.get_pixel(int((x+.5)*im.get_width()/24),int((y+.5)*im.get_height()/24))
			var v=c.get_luminance()
			total+=v
			carre+=v*v
			if c.a<.95:alpha+=1
			if x:bords+=absf(ligne[-1]-v)
			if y:bords+=absf(precedent[x]-v)
			ligne.append(v)
		precedent=ligne
		if y%4==2:
			var rang=""
			for x in range(2,24,4):rang+=str(roundi(ligne[x]*9))
			zones.append(rang)
	return {"lumiere":snappedf(total/576.,.001),"contraste":snappedf(sqrt(maxf(0.,carre/576.-pow(total/576.,2))),.001),"contours":snappedf(bords/1104.,.001),"transparence":snappedf(alpha/576.,.001),"grille_luminance_0_9":zones}
