extends RefCounted
const Depot=preload("res://atelier128/Depot.gd")
var bib
var charge=0
var anime=false
var positions={}
var suivantes={}
var messages=[]

func debut():
	messages=[]
	charge=0
	anime=false
	suivantes={}

func erreur(s):
	if not s in messages:messages.append(s)

static func vec(a):
	return Vector3(a[0],a[1],a[2])

static func matiere(source):
	if source is Material:return source
	if source is Texture2D:
		var mat=StandardMaterial3D.new()
		mat.albedo_texture=source
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		return mat
	return null

static func animation(n,nom,mouvement):
	var l=n.get_animation_list()
	if nom=="fixe" or not l.size():return ""
	if nom!="auto":return nom if n.has_animation(nom) else ""
	var mots=["walk","run","marche","course","vol"] if mouvement else ["idle","repos","attente"]
	for v in l:
		for mot in mots:
			if mot in v.to_lower():return v
	for v in l:
		if v!="RESET":return v
	return ""

func placer(parent,o,at,largeur,profondeur,cle="",apercu=false):
	if not bib or (not o.has("modele") and not o.has("matiere")):return false
	var ref=o.get("modele","")
	var f=bib.fiches.get(ref,{})
	var mat_id=o.get("matiere","")
	var cout=0
	for id in [ref,mat_id]:
		if not id:continue
		if not bib.fiches.has(id):
			erreur("Ressource absente • "+id)
			return false
		var fiche=bib.fiches[id]
		cout+=int(fiche.get("memoire_estimee",0))+int(fiche.get("structure",[]).size())*4096
	if charge+cout>Depot.budget():
		erreur("Affichage simplifié • budget mémoire atteint pour "+o.get("nom",ref))
		return false
	charge+=cout
	var model=bib.charger(ref) if ref else null
	var mat=matiere(bib.charger(mat_id)) if mat_id else null
	if (ref and not model is Node3D) or (mat_id and mat==null):
		erreur("Ressource indisponible • "+o.get("nom",ref))
		return false
	var racine=Node3D.new()
	racine.position=at
	parent.add_child(racine)
	var deplace=cle and positions.has(cle) and positions[cle]!=at
	if cle:
		suivantes[cle]=at
		if deplace:
			racine.position=positions[cle]
			racine.create_tween().set_trans(Tween.TRANS_SINE).tween_property(racine,"position",at,.28)
			anime=true
	if model:
		var pivot=Node3D.new()
		racine.add_child(pivot)
		pivot.rotation.y=deg_to_rad(o.get("angle",0))
		var taille=vec(f.dimensions)
		var centre=vec(f.origine)+taille*Vector3(.5,0,.5)
		var enveloppe=Transform3D(pivot.basis,Vector3.ZERO)*AABB(Vector3.ZERO,taille)
		var rapport=minf(largeur/maxf(.001,enveloppe.size.x),profondeur/maxf(.001,enveloppe.size.z))
		rapport=minf(rapport,(1.8 if apercu else maxf(1.45,maxf(largeur,profondeur)*1.6))/maxf(.001,taille.y))
		pivot.scale=Vector3.ONE*rapport
		var support=Node3D.new()
		pivot.add_child(support)
		support.position=-centre
		var clone=model.duplicate(0)
		support.add_child(clone)
		if mat:
			for mesh in [clone]+Array(clone.find_children("*","MeshInstance3D",true,false)):
				if mesh is MeshInstance3D:mesh.material_override=mat
		for lecteur in clone.find_children("*","AnimationPlayer",true,false):
			var nom=animation(lecteur,o.get("animation","auto"),deplace)
			if not nom:
				if not o.get("animation","auto") in ["auto","fixe"]:erreur("Animation absente • "+str(o.animation))
				continue
			lecteur.play(nom)
			lecteur.queue(nom)
			lecteur.animation_finished.connect(relancer.bind(lecteur))
			anime=true
	else:
		var m=MeshInstance3D.new()
		m.mesh=SphereMesh.new() if apercu else BoxMesh.new()
		m.material_override=mat
		var h=1.5 if apercu else (1. if o.get("forme") in ["mur","table","maison","meuble","tour","colonne","arbre","dome","lit","siege","coffre","console"] else .05)
		m.scale=Vector3(largeur,h,profondeur)
		m.position.y=h*.5
		racine.add_child(m)
	return true

static func relancer(nom,lecteur):
	if is_instance_valid(lecteur) and not lecteur.is_playing():lecteur.play(nom)
