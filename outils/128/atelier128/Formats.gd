extends RefCounted
const Depot=preload("res://atelier128/Depot.gd")
const IMAGES=["png","jpg","jpeg","webp"]
var erreur=""
var origine=""
var lot={}
var liens={}
var manquants=[]
var reserve=0
var echantillon=[]

func refuser(s):
	erreur=s
	return null

func lien(nom,source):
	var relatif=nom.uri_decode()
	if relatif.begins_with("/") or ":" in relatif or "\\" in relatif:return ""
	var parts=[]
	for s in source.get_base_dir().path_join(relatif).split("/",false):
		if s==".":continue
		if s=="..":
			if not parts:return ""
			parts.pop_back()
		else:parts.append(s)
	var cle="/".join(parts)
	if not lot.has(cle):
		manquants.append(nom)
		return ""
	liens[cle]=lot[cle]
	return cle

func octets(n):
	if n.is_empty():return PackedByteArray()
	var p=Depot.chemin(lot[n])
	if not p or not FileAccess.file_exists(p):return PackedByteArray()
	reserve+=FileAccess.get_size(p)*2
	if reserve>Depot.budget():return PackedByteArray()
	return Depot.lire(lot[n])

# Contrôle des dimensions avant d'appeler les décodeurs natifs.
static func dimensions(b):
	if b.size()<24:return Vector2i.ZERO
	if b.slice(0,8).hex_encode()=="89504e470d0a1a0a":
		return Vector2i(b.slice(16,20).hex_encode().hex_to_int(),b.slice(20,24).hex_encode().hex_to_int())
	if b.decode_u16(0)==0xd8ff:
		var i=2
		while i+9<b.size() and b[i]==255:
			if b[i+1] in [192,193,194,195,197,198,199,201,202,203,205,206,207]:
				return Vector2i(b[i+7]*256+b[i+8],b[i+5]*256+b[i+6])
			i+=2+256*b[i+2]+b[i+3]
	if b.size()>=30 and b.slice(8,12).get_string_from_ascii()=="WEBP":
		match b.slice(12,16).get_string_from_ascii():
			"VP8 ":return Vector2i(b.decode_u16(26)&16383,b.decode_u16(28)&16383)
			"VP8L":return Vector2i((b.decode_u32(21)&16383)+1,((b.decode_u32(21)>>14)&16383)+1)
			"VP8X":return Vector2i((b.decode_u32(24)&16777215)+1,(b.decode_u32(27)&16777215)+1)
	return Vector2i.ZERO

func verifier_image(b):
	var d=dimensions(b)
	if d.x<=0 or d.y<=0 or maxi(d.x,d.y)>16384:return false
	reserve+=d.x*d.y*10
	return reserve<=Depot.budget()

func image(b):
	if not verifier_image(b):return refuser("Image invalide ou trop lourde pour la mémoire disponible.")
	var im=Image.new()
	var code=im.load_jpg_from_buffer(b) if b[0]==255 else im.load_png_from_buffer(b) if b[0]==137 else im.load_webp_from_buffer(b)
	if code!=OK:return refuser("Texture illisible.")
	echantillon=[]
	for y in 3:
		for x in 3:
			var c=im.get_pixel(int((x+.5)*im.get_width()/3),int((y+.5)*im.get_height()/3))
			echantillon.append("#"+c.to_html(false))
	return ImageTexture.create_from_image(im)

func gltf(b,glb):
	var doc=JSON.new()
	var bin=PackedByteArray()
	var brut=b
	if glb:
		if b.size()<20 or b.decode_u32(0)!=0x46546c67 or b.decode_u32(4)!=2 or b.decode_u32(8)!=b.size() or b.decode_u32(16)!=0x4e4f534a:return refuser("En-tête GLB 2.0 invalide.")
		var fin=20+b.decode_u32(12)
		if fin>b.size():return refuser("GLB tronqué.")
		brut=b.slice(20,fin)
		if fin<b.size():
			if fin+8>b.size() or b.decode_u32(fin+4)!=0x004e4942 or fin+8+b.decode_u32(fin)!=b.size():return refuser("Bloc binaire invalide.")
			bin=b.slice(fin+8)
	if brut.size()*10>Depot.budget():return refuser("Description glTF trop volumineuse pour le décodeur.")
	if doc.parse(brut.get_string_from_utf8())!=OK or not doc.data is Dictionary:return refuser("JSON glTF invalide.")
	var d=doc.data
	for champ in ["buffers","bufferViews","images","accessors","nodes","animations","extensionsRequired"]:
		if not d.get(champ,[]) is Array:return refuser("Table glTF invalide • "+champ)
	for extension in d.get("extensionsRequired",[]):
		if extension not in GLTFDocument.get_supported_gltf_extensions():return refuser("Extension non prise en charge • "+str(extension))
	# Seules les références du lot sont résolues, puis incorporées en mémoire.
	# Ni URI externe, ni chemin sélectionné ne parvient au chargeur de Godot.
	var blocs=[]
	for k in ["buffers","images"]:
		for item in d.get(k,[]):
			if not item is Dictionary:return refuser("Ressource glTF incorrecte.")
			var donnees=PackedByteArray()
			if item.has("uri"):
				var uri=item.uri
				if not uri is String:return refuser("URI illisible.")
				if uri.begins_with("data:") and ";base64," in uri:
					donnees=Marshalls.base64_to_raw(uri.get_slice(",",1))
				else:
					var chemin=lien(uri,origine)
					if not chemin or (chemin.get_extension().to_lower() not in (IMAGES if k=="images" else ["bin","glbin"])):return refuser("Dépendance absente ou interdite. Importe le dossier complet ou un ZIP.")
					donnees=octets(chemin)
				if donnees.is_empty():return refuser("Dépendance illisible.")
				var mime="application/octet-stream"
				if k=="images":mime="image/png" if donnees[0]==137 else "image/jpeg" if donnees[0]==255 else "image/webp"
				item.uri="data:"+mime+";base64,"+Marshalls.raw_to_base64(donnees)
			elif k=="buffers" and blocs.is_empty() and not bin.is_empty():
				donnees=bin

			elif k=="images" and indice(item.get("bufferView"),d.get("bufferViews",[])):
				var v=d.bufferViews[int(item.bufferView)]
				if not v is Dictionary or not indice(v.get("buffer"),blocs) or typeof(v.get("byteOffset",0)) not in [TYPE_FLOAT,TYPE_INT] or typeof(v.get("byteLength")) not in [TYPE_FLOAT,TYPE_INT]:return refuser("Image glTF invalide.")
				var offset=int(v.get("byteOffset",0))
				var bloc=blocs[int(v.buffer)]
				if offset<0 or v.byteLength<=0 or offset+v.byteLength>bloc.size():return refuser("Image glTF tronquée.")
				donnees=bloc.slice(offset,offset+int(v.byteLength))
			else:return refuser("Données glTF manquantes.")
			if k=="images":
				if not verifier_image(donnees):return refuser("Image intégrée incompatible ou mémoire insuffisante.")
			else:
				if typeof(item.get("byteLength")) not in [TYPE_FLOAT,TYPE_INT] or item.byteLength<1 or item.byteLength>donnees.size():return refuser("Tampon glTF tronqué.")
				blocs.append(donnees)
	for a in d.get("accessors",[]):
		if not a is Dictionary or typeof(a.get("count")) not in [TYPE_FLOAT,TYPE_INT] or a.count<0 or a.count>Depot.budget()/4:return refuser("Taille de géométrie invalide.")
		reserve+=int(a.count)*12
	reserve+=d.get("nodes",[]).size()*4096
	if reserve>Depot.budget():return refuser("Mémoire insuffisante pour les maillages et textures.")
	# Refuser cycles et graphes partagés avant la construction récursive.
	var parents={}
	for i in d.get("nodes",[]).size():
		var node=d.nodes[i]
		if not node is Dictionary or not node.get("children",[]) is Array:return refuser("Nœud glTF invalide.")
		for enfant in node.get("children",[]):
			if not indice(enfant,d.nodes) or parents.has(int(enfant)):return refuser("Hiérarchie glTF invalide.")
			parents[int(enfant)]=i
	for i in parents:
		var j=i
		var profondeur=0
		while parents.has(j):
			profondeur+=1
			if profondeur>256:return refuser("Cycle ou hiérarchie trop profonde pour la pile mobile.")
			j=parents[j]
	var chargeur=GLTFDocument.new()
	var etat=GLTFState.new()
	etat.handle_binary_image=GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	var donnees_json=JSON.stringify(d,"",false,true).to_utf8_buffer()
	var paquet=donnees_json
	if not bin.is_empty():
		while donnees_json.size()%4:donnees_json.append(32)
		paquet=b.slice(0,20)
		paquet.encode_u32(12,donnees_json.size())
		paquet.append_array(donnees_json)
		paquet.append_array(b.slice(b.size()-bin.size()-8))
		paquet.encode_u32(8,paquet.size())
	var code=chargeur.append_from_buffer(paquet,"",etat)
	if code!=OK:return refuser("Import glTF • "+error_string(code))
	var scene=chargeur.generate_scene(etat)
	if scene==null:return refuser("Scène glTF non générée.")
	# Pas de pistes de méthodes, de lecture audio ni de propriétés arbitraires.
	for anim in scene.find_children("*","AnimationPlayer",true,false):
		anim.autoplay=""
		for cle in anim.get_animation_list():
			var piste=anim.get_animation(cle)
			for i in range(piste.get_track_count()-1,-1,-1):
				if piste.track_get_type(i) not in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D,Animation.TYPE_BLEND_SHAPE]:piste.remove_track(i)
	for n in scene.find_children("*","",true,false):
		if n is Camera3D:n.current=false
		if n is Light3D:n.light_energy=0.
		if n is AudioStreamPlayer3D:n.autoplay=false
	return scene

static func indice(v,tab):
	return (v is float or v is int) and v>=0 and v<tab.size() and int(v)==v

func materiaux(n):
	var resultat={}
	var courant
	for ligne in octets(n).get_string_from_utf8().split("\n"):
		var s=ligne.strip_edges()
		if s.begins_with("newmtl "):
			courant=StandardMaterial3D.new()
			resultat[s.substr(7).strip_edges()]=courant
		elif courant and s.begins_with("Kd "):
			var rgb=s.substr(3).split_floats(" ",false)
			if rgb.size()==3:courant.albedo_color=Color(rgb[0],rgb[1],rgb[2])
		elif courant and s.begins_with("map_Kd "):
			var chemin=lien(s.substr(7).strip_edges(),n)
			if chemin and chemin.get_extension().to_lower() in IMAGES:courant.albedo_texture=image(octets(chemin))
	return resultat

func obj(b):
	if b.size()*16>Depot.budget():return refuser("OBJ trop volumineux pour la mémoire disponible. Convertir en GLB.")
	var positions=PackedVector3Array()
	var uv=PackedVector2Array()
	var groupes={}
	var courant=""
	var mats={}
	var sommets=0
	for ligne in b.get_string_from_utf8().split("\n"):
		var s=ligne.get_slice("#",0).replace("\t"," ").strip_edges()
		var a=s.split(" ",false)
		if a.size()<2:continue
		match a[0]:
			"mtllib":
				var chemin=lien(s.substr(7).strip_edges(),origine)
				if chemin and chemin.get_extension().to_lower()=="mtl":mats.merge(materiaux(chemin),true)
			"usemtl":courant=s.substr(7).strip_edges()
			"v":
				if a.size()<4:return refuser("Sommet OBJ incomplet.")
				var v=Vector3(a[1].to_float(),a[2].to_float(),a[3].to_float())
				if not v.is_finite():return refuser("Sommet non fini.")
				positions.append(v)
			"vt":
				if a.size()>=3:uv.append(Vector2(a[1].to_float(),1.-a[2].to_float()))
			"f":
				if a.size()<4:continue
				if not groupes.has(courant):
					var outil=SurfaceTool.new()
					outil.begin(Mesh.PRIMITIVE_TRIANGLES)
					groupes[courant]=outil
				var outil=groupes[courant]
				sommets+=3*(a.size()-3)
				if reserve+sommets*192>Depot.budget():return refuser("Maillage OBJ trop lourd pour la mémoire libre.")
				for j in range(2,a.size()-1):
					for k in [1,j+1,j]:
						var i=a[k].get_slice("/",0).to_int()
						var t=a[k].get_slice("/",1).to_int() if "/" in a[k] else 0
						if i<0:i+=positions.size()+1
						if t<0:t+=uv.size()+1
						if i<1 or i>positions.size() or t<0 or t>uv.size():return refuser("Indice OBJ hors maillage.")
						outil.set_uv(uv[t-1] if t else Vector2.ZERO)
						outil.add_vertex(positions[i-1])
	if not groupes:return refuser("OBJ sans faces.")
	var instance=MeshInstance3D.new()
	var mesh=ArrayMesh.new()
	for nom in groupes:
		var outil=groupes[nom]
		outil.generate_normals()
		outil.index()
		outil.set_material(mats.get(nom,StandardMaterial3D.new()))
		outil.commit(mesh)
	instance.mesh=mesh
	return instance

func lire(n,contenu):
	origine=n
	lot=contenu
	var b=octets(n)
	if b.is_empty():return refuser("Copie indisponible ou mémoire insuffisante.")
	var ext=n.get_extension().to_lower()
	if ext in IMAGES:return image(b)
	if ext in ["glb","gltf"]:return gltf(b,ext=="glb")
	if ext=="obj":return obj(b)
	if ext=="mtl":
		var mats=materiaux(n)
		if not mats.is_empty():return mats.values()[0]
		return refuser("MTL sans matériau lisible.")
	if ext in ["tscn","tres"]:
		var lignes=b.get_string_from_utf8().split("\n")
		var simple=ext=="tres" and lignes[0].begins_with('[gd_resource type="StandardMaterial3D"')
		var dans_ressource=false
		for ligne in lignes:
			if ligne.begins_with("["):dans_ressource=ligne.strip_edges()=="[resource]"
			# Conversion de quatre nombres uniquement, jamais de désérialisation Godot.
			if simple and dans_ressource and ligne.begins_with("albedo_color = Color(") and ligne.ends_with(")"):
				var valeurs=ligne.trim_prefix("albedo_color = Color(").trim_suffix(")").split(",")
				if valeurs.size()==4:
					var rgba=[]
					for valeur in valeurs:
						if not valeur.strip_edges().is_valid_float() or not is_finite(valeur.to_float()):return refuser("Couleur invalide.")
						rgba.append(clampf(valeur.to_float(),0,1))
					var materiau=StandardMaterial3D.new()
					materiau.albedo_color=Color(rgba[0],rgba[1],rgba[2],rgba[3])
					erreur="Couleur de base convertie • les autres propriétés restent isolées."
					return materiau
			if ligne.begins_with("[ext_resource ") and 'path="' in ligne:
				lien(ligne.split('path="',true,1)[1].get_slice('"',0).trim_prefix("res://"),"")
	if ext=="bin":return refuser("Dépendance binaire de glTF.")
	if ext in ["blend","fbx"]:return refuser("Conversion locale en GLB avec Blender, puis réimporter. Voir atelier128/convertir.py.txt dans le projet.")
	return refuser("Ressource Godot isolée. Depuis un projet de confiance, exporter la scène en GLB ou le matériau en texture. Aucun script chargé.")
