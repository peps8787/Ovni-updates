extends RefCounted

# Les scènes exportées ne contiennent que des ressources créées ici.
var proposition:=""
var scene:PackedScene
var format:=""
var note:=""

func reset():
	scene=null
	proposition=""
	format=""
	note=""

func piece(parent:Node3D,nom:String,geo:PrimitiveMesh,p:Vector3,c:Color)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.name=nom
	m.position=p
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=c
	mat.roughness=.38
	mat.metallic=.55
	geo.material=mat
	m.mesh=geo
	parent.add_child(m)
	m.owner=parent
	return m

func boite(dim:Vector3)->BoxMesh:
	var geo:=BoxMesh.new()
	geo.size=dim
	return geo

func preparer(q:String)->String:
	reset()
	var root:Node3D
	var couleur:=Color("34c8cf")
	for terme in {"rouge":"d94039","orange":"ff791c","bleu":"3480e3","or":"efaf39","dore":"efaf39","vert":"50bc76","violet":"a276ed","blanc":"edf1f8","noir":"212f48"}:
		if (" "+q+" ").contains(" "+terme+" "):couleur=Color({"rouge":"d94039","orange":"ff791c","bleu":"3480e3","or":"efaf39","dore":"efaf39","vert":"50bc76","violet":"a276ed","blanc":"edf1f8","noir":"212f48"}[terme])
	if "cinematique" in q or "travelling" in q:
		root=Node3D.new()
		format="Travelling"
		var duree:=6.
		for mot in q.split(" "):
			if mot.is_valid_int():duree=clampf(float(mot),1.,60.)
		var cam:=Camera3D.new()
		cam.name="Camera"
		cam.position=Vector3(0,2,7)
		root.add_child(cam)
		cam.owner=root
		var anim:=Animation.new()
		anim.length=duree
		var t:=anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(t,"Camera")
		var f:=anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(f,"Camera:fov")
		var sens:=-1. if "gauche" in q else 1.
		for i in 3:
			var instant:=duree*.5*i
			anim.position_track_insert_key(t,instant,Vector3((i-1)*sens*1.3,2.4-.45*i,7.-2.*i))
			anim.track_insert_key(f,instant,65.-9.*i)
		var lib:=AnimationLibrary.new()
		lib.add_animation("Approche",anim)
		var player:=AnimationPlayer.new()
		player.name="AnimationPlayer"
		root.add_child(player)
		player.owner=root
		player.add_animation_library("",lib)
		player.autoplay="Approche"
		note="Travelling de %.1f s en trois étapes avec zoom progressif. Place le sujet à l’origine du plan. Lance Approche dans AnimationPlayer."%duree
	else:
		root=CharacterBody3D.new()
		format="Eclaireur"
		var nuit:=Color("243249")
		var acier:=Color("d9e4ea")
		var collision:=CollisionShape3D.new()
		var forme:=CapsuleShape3D.new()
		forme.radius=.36
		forme.height=1.86
		collision.shape=forme
		collision.position.y=.93
		root.add_child(collision)
		collision.owner=root
		var tete:=SphereMesh.new()
		tete.radius=.21
		tete.height=.42
		piece(root,"Casque",tete,Vector3(0,1.66,0),acier)
		piece(root,"Visiere",boite(Vector3(.34,.1,.09)),Vector3(0,1.67,-.16),nuit)
		piece(root,"Plastron",boite(Vector3(.52,.63,.36)),Vector3(0,1.15,0),couleur)
		piece(root,"Batterie",boite(Vector3(.4,.45,.2)),Vector3(0,1.23,.22),nuit)
		for s in [-1,1]:
			var cote:="Gauche" if s<0 else "Droit"
			piece(root,"Bras"+cote,boite(Vector3(.16,.63,.2)),Vector3(s*.36,1.1,0),nuit)
			piece(root,"Epaule"+cote,boite(Vector3(.21,.21,.3)),Vector3(s*.36,1.36,0),couleur)
			piece(root,"Jambe"+cote,boite(Vector3(.21,.77,.24)),Vector3(s*.14,.48,0),acier)
			piece(root,"Pied"+cote,boite(Vector3(.23,.16,.34)),Vector3(s*.14,.08,-.05),nuit)
		note="Éclaireur mécanique • armure #"+couleur.to_html(false)+", 12 éléments et une capsule. Prototype sans IA ni squelette, à ouvrir dans une scène de test."
	root.name=format
	scene=PackedScene.new()
	var resultat:=scene.pack(root)
	root.free()
	if resultat!=OK:
		reset()
		return "Impossible de préparer la scène."
	return note+" Appuie sur Exporter pour la conserver."

func code(s:String):
	reset()
	format="Proposition"
	proposition=s

func sauver()->String:
	if not scene and proposition.is_empty():return "Prépare une scène ou demande du code avant d’exporter."
	var dossier:="user://AtelierChronos"
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))!=OK:return "Dossier inaccessible."
	var chemin:=dossier+"/"+format+"_"+str(Time.get_ticks_usec())+"_"+str(randi())+(".tscn" if scene else ".txt")
	if FileAccess.file_exists(chemin):return "Nom déjà pris. Réessaie."
	if scene:
		if ResourceSaver.save(scene,chemin)!=OK:return "Impossible d’enregistrer la scène."
	else:
		var fichier:=FileAccess.open(chemin,FileAccess.WRITE)
		if not fichier:return "Impossible d’écrire le brouillon."
		fichier.store_string(proposition)
		fichier.flush()
		if fichier.get_error()!=OK:return "Écriture incomplète."
		fichier.close()
	return ProjectSettings.globalize_path(chemin)
