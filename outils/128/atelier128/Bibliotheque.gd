extends RefCounted
const Depot=preload("res://atelier128/Depot.gd")
const Formats=preload("res://atelier128/Formats.gd")
const CLASSES={"Personnages":["person","humain","character","alina"],"Soldats":["sold","troop","garde","commandant","officier"],"Droïdes":["droid","droï","robot"],"Créatures":["dragon","creature","créature"],"Bâtiments":["maison","building","tower","temple"],"Salles":["room","salle","hall"],"Meubles":["table","chair","meuble","siège"],"Décorations":["deco","déco"],"Véhicules":["vehic","véhic","tank","car_"],"Navettes":["navette","shuttle"],"Vaisseaux":["ship","vaisseau"],"Armes":["gun","arme","sabre"],"Accessoires":["gant","glove","accessoir"],"Animations":[],"Textures":[],"Matériaux":[],"Environnements":["environ","landscape","terrain"],"Ressources diverses":[]}
const CODES=["gd","gdshader","py","js","ts","cs","c","cpp","h","rs","java","swift","kt","lua","sh","glsl","html","css","php","sql","go","rb"]
const TEXTES=["txt","md","json","csv","xml","yaml","yml","toml","cfg","ini","log","svg","tsv","jsonl","godot"]
var packs={}
var membres={}
var fiches={}
var usages={}
var categories=CLASSES.keys()+["Code source","Documents et données","Fichiers isolés"]
var depot
var lot={}
var bilan=""
var analyses=[]
var nouveaux=[]
var doubles=0
var cache={}
var incidents=[]

static func categorie(nom,fiche):
	var ext=nom.get_extension().to_lower()
	if ext in CODES:return "Code source"
	if ext in TEXTES:return "Documents et données"
	if ext not in Depot.FORMATS:return "Fichiers isolés"
	if ext in Formats.IMAGES:return "Textures"
	if ext=="mtl" or (ext=="tres" and fiche.get("materiaux")):return "Matériaux"
	for cat in CLASSES:
		for mot in CLASSES[cat]:
			if mot in nom.to_lower():return cat
	if fiche.get("os"):return "Personnages"
	if fiche.get("animations"):return "Animations"
	var rep=nom.get_base_dir().get_file().strip_edges()
	return rep.capitalize() if rep else "Ressources diverses"

static func xyz(v):
	return [v.x,v.y,v.z]

static func analyser(obj):
	var a={"sommets":0,"triangles":0,"structure":[],"os":[],"animations":[],"materiaux":[],"textures":[],"collisions":[],"attaches":[],"memoire_estimee":0}
	var boite
	var textures={}
	var materiaux={}
	if obj is Texture2D:textures[obj]=true
	if obj is Material:materiaux[obj]=true
	var file=[[obj,Transform3D.IDENTITY,-1]] if obj is Node else []
	while file:
		var s=file.pop_back()
		var n=s[0]
		var pose=s[1]
		var index=a.structure.size()
		if n is Node3D:pose=pose*n.transform
		a.structure.append({"nom":str(n.name),"type":n.get_class(),"parent":s[2],"position":xyz(pose.origin),"echelle":xyz(pose.basis.get_scale()),"orientation_rad":xyz(pose.basis.get_euler()) if absf(pose.basis.determinant())>.000001 else []})
		for enfant in n.get_children():file.append([enfant,pose,index])
		if n is CollisionShape3D or n is CollisionObject3D:a.collisions.append(index)
		if n is BoneAttachment3D or "socket" in str(n.name).to_lower() or "attach" in str(n.name).to_lower():a.attaches.append(index)
		if n is Skeleton3D:
			for i in n.get_bone_count():
				a.os.append([index,n.get_bone_name(i),n.get_bone_parent(i),xyz(n.get_bone_rest(i).origin)])
		if n is AnimationPlayer:
			for nom in n.get_animation_list():
				var animation=n.get_animation(nom)
				a.animations.append([str(nom),animation.length,animation.get_track_count()])
		if not n is MeshInstance3D or not n.mesh:continue
		var b=pose*n.get_aabb()
		boite=b if boite==null else boite.merge(b)
		for i in n.mesh.get_surface_count():
			var mesh=n.mesh
			var compte=mesh.surface_get_array_len(i)
			var indices=maxi(0,mesh.surface_get_array_index_len(i))
			a.sommets+=compte
			var taille=indices if indices else compte
			if mesh.surface_get_primitive_type(i)==Mesh.PRIMITIVE_TRIANGLES:a.triangles+=int(taille/3)
			elif mesh.surface_get_primitive_type(i)==Mesh.PRIMITIVE_TRIANGLE_STRIP:a.triangles+=maxi(0,taille-2)
			a.memoire_estimee+=compte*64+indices*4
			var mat=n.get_active_material(i)
			if mat:materiaux[mat]=true
	for mat in materiaux:
		var m={"nom":mat.resource_name,"type":mat.get_class()}
		if mat is BaseMaterial3D:
			m.couleur=mat.albedo_color.to_html()
			for i in BaseMaterial3D.TEXTURE_MAX:
				var t=mat.get_texture(i)
				if t:textures[t]=true
		a.materiaux.append(m)
	for t in textures:
		a.textures.append([t.resource_name,t.get_width(),t.get_height()])
		a.memoire_estimee+=t.get_width()*t.get_height()*4
	if boite!=null and boite.position.is_finite() and boite.size.is_finite() and boite.size.length()>.00001:
		a.origine=xyz(boite.position)
		a.dimensions=xyz(boite.size)
	a.budget_import=Depot.budget()
	a.avis="Charge élevée • vérifier les FPS en essai" if a.memoire_estimee>a.budget_import/4 else "Compatible avec le budget estimé • FPS à mesurer"
	return a

func commencer(chemin,mode,pack="",code=""):
	if depot:return
	depot=Depot.new()
	lot={}
	membres={}
	analyses=[]
	nouveaux=[]
	doubles=0
	bilan=depot.preparer(chemin,mode,pack,code)
	if bilan:depot=null
	else:bilan="Copie locale • %d fichiers"%depot.total

# Une copie ou une analyse par pas. Une transaction du journal publie le lot.
func avancer(g):
	if not depot:return
	if depot.attente:
		var n=depot.attente.pop_front()
		var sha=depot.copier(n)
		if not sha:
			bilan="Copie incomplète • "+n.get_file()
			depot=null
			return
		lot[n]=sha
		analyses.append(n)
		bilan="Copie %d / %d • "%[lot.size(),depot.total]+n.get_file()
		return
	if analyses:
		var n=analyses.pop_front()
		bilan="Analyse %d / %d • "%[depot.total-analyses.size(),depot.total]+n.get_file()
		var lecteur=Formats.new()
		var t=Time.get_ticks_msec()
		var ext=n.get_extension().to_lower()
		var format_texte=ext in CODES or ext in TEXTES
		var obj=lecteur.lire(n,lot) if ext in Depot.FORMATS else null
		if format_texte:lecteur.erreur="Référence pour Alina • lecture locale, aucune exécution."
		elif not ext in Depot.FORMATS:lecteur.erreur="Format inconnu conservé à part. Il faut un lecteur ou une conversion pour l’utiliser."
		var a=analyser(obj) if obj else {}
		if obj is Texture2D:a.palette=lecteur.echantillon
		var type="code" if ext in CODES else "document" if ext in TEXTES else "modèle" if a.has("dimensions") else "texture" if obj is Texture2D else "matériau" if obj is Material else "isolé"
		if obj is Node:obj.free()
		var id=(lot[n]+":"+ext+JSON.stringify(lecteur.liens)).sha256_text().left(16)
		membres[n]=id
		var ancien=fiches.get(id)
		for autre in nouveaux:
			if autre.id==id:ancien=autre
		if ancien and (ancien.type!="isolé" or type=="isolé"):
			doubles+=1
			return
		a.merge({"id":id,"nom":n,"sha256":lot[n],"type":type,"octets":FileAccess.get_size(Depot.chemin(lot[n])),"categorie":categorie(n,a),"dependances":lecteur.liens,"absentes":lecteur.manquants,"analyse_ms":Time.get_ticks_msec()-t,"detail":lecteur.erreur if lecteur.erreur or type!="isolé" else "Aucun volume exploitable."})
		nouveaux.append(a)
		return
	var ev={"type":"import","pack":depot.pack,"membres":membres,"fiches":nouveaux,"doublons":doubles,"ignores":depot.ignores}
	bilan="%d fiches • %d doublons • %d fichiers ignorés"%[nouveaux.size(),doubles,depot.ignores.size()] if g.noter(ev) else g.erreur
	depot=null
	lot={}
	nouveaux=[]

func ranger(ev):
	if ev.type=="import":
		if not packs.has(ev.pack):packs[ev.pack]={}
		for nom in ev.membres:
			var id=ev.membres[nom]
			if not packs[ev.pack].has(id):packs[ev.pack][id]=[]
			if not nom in packs[ev.pack][id]:packs[ev.pack][id].append(nom)
	for a in ev.get("fiches",[]):
		fiches[a.id]=a
		if not a.categorie in categories:categories.append(a.categorie)
	if not ev.has("plan"):return
	var p=ev.plan
	for id in p.get("classements",{}):
		if not fiches.has(id):continue
		var cat=p.classements[id]
		fiches[id]=fiches[id].duplicate()
		fiches[id].categorie=cat
		if not cat in categories:categories.append(cat)
	for cle in p.objets:
		var o=p.objets[cle]
		for id in [o.get("modele",""),o.get("matiere","")]:
			if not id:continue
			if not usages.has(id):usages[id]={}
			usages[id][p.id+"/"+cle]=[p.version,o.nom,p.note]

func charger(id):
	if cache.has(id):return cache[id]
	if not fiches.has(id) or fiches[id].type not in ["modèle","texture","matériau"]:return null
	var f=fiches[id]
	var sources=f.dependances.duplicate()
	sources[f.nom]=f.sha256
	var lecteur=Formats.new()
	var resultat=lecteur.lire(f.nom,sources)
	if resultat==null:
		incidents.append("Chargement de "+f.nom+" • "+lecteur.erreur)
		return null
	cache[id]=resultat
	return resultat

func liberer():
	for obj in cache.values():
		if obj is Node:obj.free()
	cache.clear()

func noms_packs(id):
	return packs.keys().filter(func(k):return packs[k].has(id))

func page(id,numero,taille=420):
	if not fiches.has(id):return {}
	var f=fiches[id]
	var r={"reference":id,"page":numero,"packs":noms_packs(id).slice(0,3)}
	if f.type in ["code","document"]:
		var p=Depot.chemin(f.sha256)
		if not p or not FileAccess.file_exists(p) or FileAccess.get_size(p)>Depot.budget()/8:return {"detail":"Référence indisponible ou trop lourde."}
		var fichier=FileAccess.open(p,FileAccess.READ)
		if not fichier:return {}
		var texte=""
		var ligne=1
		while fichier.get_position()<fichier.get_length() and ligne<numero:
			fichier.get_line()
			ligne+=1
		while fichier.get_position()<fichier.get_length() and texte.length()<taille:
			var s=fichier.get_line()
			var sensible=false
			for indice in ["password","authorization","api_key","api-key","passwd","token","secret","private key","mot de passe","x-alina","bearer "]:
				if indice in s.to_lower():sensible=true
			texte+=("%d "%ligne)+("[masqué]" if sensible else s.left(taille))+"\n"
			ligne+=1
		r.texte_non_executable=texte.left(taille)
		if fichier.get_position()<fichier.get_length():r.suite_ligne=ligne
	else:
		r.animations=f.get("animations",[]).slice(numero-1,numero+4)
		r.noeuds=f.get("structure",[]).slice(numero-1,numero+2)
		r.attaches=f.get("attaches",[]).slice(0,5)
		r.memoire=f.get("memoire_estimee",0)
		r.detail=f.detail
	return r

func extrait(tour,n):
	var result=[]
	# Alterner les familles pour rendre visibles aussi les modèles d'un pack
	# qui contient des dizaines de textures. Chaque famille tourne à son rythme.
	var familles={}
	var ids=fiches.keys()
	ids.reverse()
	for id in ids:
		var famille=fiches[id].type
		if not familles.has(famille):familles[famille]=[]
		familles[famille].append(id)
	var types=[]
	for type in ["modèle","texture","code","document","matériau","isolé"]:
		if familles.has(type):types.append(type)
	var vus={}
	for i in mini(n,ids.size()):
		var index=(tour*n+i)%types.size()
		while familles[types[index]].is_empty():index=(index+1)%types.size()
		var refs=familles[types[index]]
		var debut=int(tour*n/types.size())
		var choisi=(debut+vus.get(index,0))%refs.size()
		var f=fiches[refs.pop_at(choisi)]
		vus[index]=vus.get(index,0)+1
		var petit=[f.id,f.nom.get_file().left(40),f.categorie,f.type,noms_packs(f.id).slice(0,1)]
		if f.type=="modèle":
			petit.append_array([f.dimensions.map(func(x):return snappedf(x,.01)),f.triangles,f.os.size(),f.animations.slice(0,4).map(func(a):return a[0])])
		if f.has("palette"):petit.append([f.textures[0].slice(1),f.palette])
		if f.type in ["code","document"]:petit.append(page(f.id,1,128).get("texte_non_executable",""))
		if usages.has(f.id):petit.append(usages[f.id].values().back()[1])
		result.append(petit)
	return result
