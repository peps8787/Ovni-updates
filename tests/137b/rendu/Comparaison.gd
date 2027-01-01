extends SceneTree
const Corps=preload("res://ahsoka133/Corps.gd")
var base="/workspace/scratch/visual/"
var rendu=CanvasLayer.new()
func _initialize():run.call_deferred()

func titre(n,taille,x,y,largeur,couleur):
	var label=Label.new()
	label.position=Vector2(x,y)
	label.size=Vector2(largeur,taille+12)
	label.add_theme_font_size_override("font_size",taille)
	label.add_theme_color_override("font_color",Color(couleur))
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.text=n
	rendu.add_child(label)
	return label

func run():
	await process_frame
	var poses=JSON.parse_string(FileAccess.get_file_as_string(base+"mouvement.json"))[0].poses
	var code={"vitesse":5,"elan":115,"main":"alternance","coupe":54,"rythme":90,"genou":54,"pas":38}
	var fond=ColorRect.new()
	fond.color=Color("091728")
	fond.size=Vector2(1800,1020)
	rendu.layer=400
	root.add_child(rendu)
	rendu.add_child(fond)
	var acteurs=[]
	var cameras=[]
	for j in 2:
		var v=SubViewport.new()
		v.size=Vector2i(640,610)
		v.own_world_3d=true
		v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(v)
		var surface=TextureRect.new()
		surface.position=Vector2(27+j*708,86)
		surface.size=Vector2(678,646)
		surface.texture=v.get_texture()
		rendu.add_child(surface)
		var cam=Camera3D.new()
		v.add_child(cam)
		cam.fov=39.
		cam.environment=Environment.new()
		cam.environment.background_mode=Environment.BG_COLOR
		cam.environment.background_color=Color("10283c")
		cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		cam.environment.ambient_light_color=Color("e1ecff")
		cam.environment.ambient_light_energy=.79
		cameras.append(cam)
		for i in 2:
			var soleil=DirectionalLight3D.new()
			v.add_child(soleil)
			soleil.rotation_degrees=Vector3(-35,-25 if i==0 else 150,0)
			soleil.light_color=Color("ffefdd" if i==0 else "75ffed")
			soleil.light_energy=1.12
		var socle=MeshInstance3D.new()
		socle.mesh=CylinderMesh.new()
		socle.mesh.height=.08
		socle.mesh.top_radius=.79
		socle.mesh.bottom_radius=.84
		socle.position.y=-.05
		socle.material_override=StandardMaterial3D.new()
		socle.material_override.albedo_color=Color("1a3e52")
		v.add_child(socle)
		var b=Corps.new()
		v.add_child(b)
		assert(b.monter())
		b.garde=1.
		acteurs.append(b)
		titre(["Frappe de départ","Geste appris avec Qwen"][j],32,20+j*708,22,688,["e2f1ff","80efd3"][j])
	var pied=titre("",24,0,752,1440,"ffca85")
	for k in 192:
		var t=k%96
		var main=int(k/96)
		var f=clampf((t-11.)/72.,0.,1.)
		var angle=.28 if not main else -.52
		for i in 2:
			cameras[i].position=Vector3(0,1.30,4.27).rotated(Vector3.UP,angle)
			cameras[i].look_at(Vector3(0,1.08,0))
			acteurs[i].animer(.54/72.,false,{"code":code,"geste":f,"main":main,"cible":true,"poses":poses if i==1 else {}})
		var phase="Garde" if t<11 or t>=84 else ("Élan" if f<.38 else ("Contact" if f<.62 else "Retour"))
		pied.text="Ahsoka    /    "+("Main gauche" if main==0 else "Main droite")+"    •    "+phase+"    •    Ralenti"
		await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.save_png(base+"final/%03d.png"%k)
	print("FILM_OK")
	quit()
