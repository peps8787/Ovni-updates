extends Node
# Le rendu suit la scène, sans modifier la construction des plans ou la simulation.
const DOSSIER = "res://iska/nacre153/"
const RIVE = preload("res://iska/nacre153/Rivage.gdshader")
const FORET = preload("res://iska/nacre153/Lisiere.gdshader")
const LOTS = preload("res://iska/nacre153/Secteurs.gdshader")
const CIEL = preload("res://iska/nacre153/Horizon.gdshader")
var cartes := {}
var rivage: ShaderMaterial
var plage: Node3D
var empreinte: ImageTexture
var vide: ImageTexture

func _ready():
	plage = get_parent()
	for cle in ["sable","relief","fibre","ciel","canop"]:
		var img = Image.new()
		if img.load_jpg_from_buffer(FileAccess.get_file_as_bytes(DOSSIER+cle+".dat")) != OK:
			push_warning("Iska : texture absente, rendu de base conservé.")
			return
		img.generate_mipmaps()
		cartes[cle] = ImageTexture.create_from_image(img)
	var monde:WorldEnvironment = plage.get_node("Atmosphere")
	var env := monde.environment.duplicate() as Environment
	monde.environment = env
	# Réutiliser le ciel de Plage, une seconde Sky fuit sur le rendu OpenGL 4.4.1.
	env.sky.sky_material = mat(CIEL,["ciel"])
	env.ambient_light_color = Color(.81,.885,.99)
	env.ambient_light_energy = .245
	env.fog_light_color = Color(.535,.615,.674)
	env.fog_density = .00335
	env.fog_sky_affect = .06
	env.fog_sun_scatter = .025
	var soleil:DirectionalLight3D = plage.get_node("Soleil")
	soleil.rotation = Vector3(-.531,-1.82,0.)
	soleil.light_color = Color(1.,.919,.805)
	soleil.light_energy = .645
	soleil.shadow_opacity = .91
	soleil.shadow_normal_bias = .53
	soleil.shadow_bias=.041
	soleil.directional_shadow_max_distance=76.
	env.adjustment_enabled=true
	env.adjustment_contrast=1.235
	env.adjustment_saturation=.835
	var sol:MeshInstance3D = plage.get_node("Littoral/Sable")
	sol.mesh = sol.mesh.duplicate()
	rivage = mat(RIVE,["sable","relief","canop"])
	sol.mesh.material = rivage
	if foret():
		plage.get_node("Littoral/Iska").hide()
		plage.get_node("Littoral/Nacre").hide()
	var blindage=mat(preload("res://iska/nacre153/Blindage.gdshader"),["fibre","sable"])
	for vehicule in ["Marcheur","Blindé"]:
		plage.get_node("Vehicules/"+vehicule).material_override=blindage
	var revetements={}
	for groupe in plage.get_node("Republique").get_children():
		for soldat in groupe.get_children():
			var base=soldat.material_override
			if not base is ShaderMaterial:continue
			if not revetements.has(base):
				var effet=base.duplicate()
				effet.set_shader_parameter("armor_wear",.73)
				var teinte=base.get_shader_parameter("enamel")
				if teinte is Color:effet.set_shader_parameter("enamel",teinte.darkened(.29))
				revetements[base]=effet
			soldat.material_override=revetements[base]
	installer_ombres()
	plage.ready.connect(cadrage,CONNECT_ONE_SHOT)
	contact(null)
	vide=empreinte
	plage.child_entered_tree.connect(nouveau)
	plage.child_exiting_tree.connect(retirer)

func mat(shader:Shader, noms:Array) -> ShaderMaterial:
	var m = ShaderMaterial.new()
	m.shader = shader
	for cle in noms: m.set_shader_parameter(cle,cartes[cle])
	return m

func nouveau(noeud:Node):
	if noeud.name != "AbrisAlina" or not noeud is MultiMeshInstance3D: return
	var lot:MultiMesh = noeud.multimesh
	if lot == null or not lot.mesh is BoxMesh: return
	contact(lot)
	var surface = mat(LOTS,["sable","relief","fibre"])
	surface.set_shader_parameter("appui",empreinte)
	noeud.material_override = surface

func retirer(noeud:Node):
	if noeud.name == "AbrisAlina" and is_inside_tree() and is_instance_valid(rivage):
		rivage.set_shader_parameter("appui",vide)
		empreinte=vide

# Carte d'occlusion des pieds des abris, seulement à la création du lot.
# Un texel = 18,75 cm. Les dalles, le balisage et les objets hauts sont exclus.
func contact(lot:MultiMesh):
	var masque = Image.create(512,512,false,Image.FORMAT_R8)
	if lot:
		for i in lot.instance_count:
			var t = lot.get_instance_transform(i)
			var taille = t.basis.get_scale()
			if taille.y < .35 or taille.x > 7. or t.origin.y - taille.y*.5 > .22: continue
			var centre = (Vector2(t.origin.x,t.origin.z)+Vector2(48,54))*(512./96.)
			var cotes = Vector2(taille.x,taille.z)*(512./96.)
			var r = Rect2i(Vector2i(centre-cotes*.5),Vector2i(cotes.ceil())).grow(1)
			masque.fill_rect(r.intersection(Rect2i(0,0,512,512)),Color.WHITE)
	masque.generate_mipmaps()
	empreinte = ImageTexture.create_from_image(masque)
	rivage.set_shader_parameter("appui",empreinte)

var ombres:MultiMesh

var dernier_lot := -1
var ancien_tick := -1

func foret():
	var feuille = Image.new()
	if feuille.load_png_from_buffer(FileAccess.get_file_as_bytes(DOSSIER+"feuilles.dat")) != OK: return false
	feuille.generate_mipmaps()
	cartes["feuilles"]=ImageTexture.create_from_image(feuille)
	var feuilles=mat(preload("res://iska/nacre153/Feuilles.gdshader"),["feuilles"])
	var source=FileAccess.open(DOSSIER+"foret.dat",FileAccess.READ)
	if not source:return false
	var arbre := Node3D.new()
	arbre.name="Mangrove"
	var fond := Node3D.new()
	fond.name="Canopée"
	for i in 7:
		var n=source.get_32()
		var taille=source.get_32()
		var data=source.get_buffer(taille).decompress(n*36,FileAccess.COMPRESSION_DEFLATE).to_float32_array()
		if data.size()!=9*n:
			fond.free()
			arbre.free()
			return false
		var v=PackedVector3Array()
		var normal=PackedVector3Array()
		var uv=PackedVector2Array()
		var couleurs=PackedColorArray()
		var idx=PackedInt32Array()
		v.resize(n)
		normal.resize(n)
		uv.resize(n)
		couleurs.resize(n)
		for j in n:
			var a=j*9
			v[j]=Vector3(data[a],data[a+1],data[a+2])
			normal[j]=Vector3(data[a+3],data[a+4],data[a+5])
			uv[j]=Vector2(data[a+6],data[a+7])
			couleurs[j]=Color(data[a+8],0,0,1)
			if j%4==0:idx.append_array(PackedInt32Array([j,j+2,j+1,j,j+3,j+2]))
		var arr=[]
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX]=v
		arr[Mesh.ARRAY_NORMAL]=normal
		arr[Mesh.ARRAY_TEX_UV]=uv
		arr[Mesh.ARRAY_COLOR]=couleurs
		arr[Mesh.ARRAY_INDEX]=idx
		var m=MeshInstance3D.new()
		m.mesh=ArrayMesh.new()
		m.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
		if i in [1,3,5]:
			m.material_override=feuilles
		else:
			m.material_override=mat(FORET,["fibre","canop"])
			m.material_override.set_shader_parameter("nature",i)
		if i>=4:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i in [4,5]:fond.add_child(m)
		else:arbre.add_child(m)
	plage.get_node("Littoral").add_child(arbre)
	add_child(fond)
	return true

func _exit_tree():
	if plage.child_exiting_tree.is_connected(retirer):plage.child_exiting_tree.disconnect(retirer)
	cartes.clear()

func cadrage():
	if plage.index!=0 or plage.bataille or plage.en_plan:return
	var oeil=Vector3(-44.3,3.55,22.9)
	plage.centre=Vector3(-26.6,3.55,-18.)
	var diff=oeil-plage.centre
	plage.distance=diff.length()
	plage.elevation=asin(diff.normalized().y)
	plage.lacet=atan2(diff.x,diff.z)
	plage.cam.fov=38.
	plage.placer()

func installer_ombres():
	ombres=MultiMesh.new()
	ombres.transform_format=MultiMesh.TRANSFORM_3D
	ombres.mesh=PlaneMesh.new()
	ombres.mesh.size=Vector2(1.34,1.)
	ombres.instance_count=560
	ombres.visible_instance_count=0
	var op=MultiMeshInstance3D.new()
	op.multimesh=ombres
	op.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	op.material_override=mat(preload("res://iska/nacre153/Contact.gdshader"),[])
	add_child(op)

func sol(i,pos,taille):
	if i>=ombres.instance_count or pos.y>.49:return i
	ombres.set_instance_transform(i,Transform3D(Basis.from_scale(taille),Vector3(pos.x,.016,pos.z)))
	return i+1

func _process(_dt):
	if not ombres or not is_instance_valid(plage) or not plage.is_node_ready():return
	var combat=plage.bataille
	var t=combat.front.tick if combat else -1
	var id=plage.relief148.get_instance_id() if is_instance_valid(plage.relief148) else 0
	if ancien_tick==t and dernier_lot==id:return
	dernier_lot=id
	ancien_tick=t
	var nombre=0
	if combat or plage.get("carte152"):
		var front=combat.front if combat else plage.get("carte152")
		for u in front.tous:
			if combat:
				if u.vie<=0 or u.vague<0 or u.vague>front.numero:continue
			elif u.vague<0:continue
			nombre=sol(nombre,u.pos,Vector3.ONE)
	else:
		for groupe in [plage.armee.troupes,plage.armee.droides]:
			for soldat in groupe:nombre=sol(nombre,soldat.global_position,Vector3.ONE)
	for veh in plage.armee.lourds:nombre=sol(nombre,veh.global_position,Vector3(4.,1.,7.))
	ombres.visible_instance_count=nombre
