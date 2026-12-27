extends Node

const DOSSIER := "user://AtelierChronos"
const LIMITE := 180000
var d
var analyse
var entree
var reference:Image
var derniere:Image
var dernier:Dictionary={}
var fichier:=""
var premier_fichier:=""
var plan:Dictionary={}
var actif:=false
var debut:int
var index:int
var total:int
var provisoire:=""
var cible:=""
var film
var decor
var vue:SubViewport
var vignette:TextureRect
var bande:HBoxContainer
var photo:TextureRect
var legende:Label
var retirer:Button
var dialogue:FileDialog
var panneau_ouvert:=false
var texture:ImageTexture
var en_attente:=""
var generation:=0
var lire:Button
var ecran:TextureRect
var lecture:FileAccess
var debut_lecture:int
var lu:int
var positions:=PackedInt32Array()
var clip:=""
var tactile_initial:=false

func installer(hote) -> bool:
	d=hote
	analyse=d.script70("res://ovni/Plan78.gd")
	entree=d.script70("res://ovni/Reference78.gd")
	if not analyse or not entree:return false
	var pile:VBoxContainer=d.salon69.get_child(0)
	bande=HBoxContainer.new()
	bande.add_theme_constant_override("separation",16)
	pile.add_child(bande)
	pile.move_child(bande,d.outils70.get_index())
	bande.hide()
	vignette=_cadre(Vector2(293,165))
	photo=_cadre(Vector2(140,165))
	photo.hide()
	var colonne:=VBoxContainer.new()
	colonne.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	colonne.alignment=BoxContainer.ALIGNMENT_CENTER
	colonne.add_theme_constant_override("separation",10)
	bande.add_child(colonne)
	legende=d.label62(colonne,20)
	legende.modulate=Color("89edd6")
	var boutons:=HFlowContainer.new()
	colonne.add_child(boutons)
	for choix in [["Image","Crée une image de montagnes au coucher du soleil"],["Vidéo 5 s","Génère une vidéo de 5 secondes"],["Personnage","Modélise une reine violette"],["Caméra","Crée une cinématique de 6 secondes"]]:
		var b:Button=d.bouton69(boutons,choix[0],_exemple.bind(choix[1]))
		b.custom_minimum_size.x=96
		b.add_theme_font_size_override("font_size",18)
	lire=d.bouton69(boutons,"Voir",apercu,"096b61")
	lire.custom_minimum_size.x=96
	lire.hide()
	var plein:PanelContainer=d.fenetre()
	var pile_ecran:=VBoxContainer.new()
	plein.add_child(pile_ecran)
	var barre:=HBoxContainer.new()
	pile_ecran.add_child(barre)
	d.bouton69(barre,"Retour",_ecran_fermer)
	d.bouton69(barre,"Revoir",apercu,"096b61")
	d.bouton69(barre,"STOP",d.urgence,"983f45")
	ecran=TextureRect.new()
	ecran.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	ecran.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ecran.size_flags_vertical=Control.SIZE_EXPAND_FILL
	pile_ecran.add_child(ecran)
	set_process(false)
	retirer=d.bouton69(boutons,"Retirer image",_retirer,"784048")
	retirer.hide()
	d.bouton69(boutons,"Réduire",_reduire)
	legende.text="Studio local • Choisis une idée, adapte le texte puis appuie sur Envoyer."
	return true

func _cadre(dim:Vector2) -> TextureRect:
	var rect:=TextureRect.new()
	rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size=dim
	bande.add_child(rect)
	return rect

func _reduire():
	if actif:return
	panneau_ouvert=false
	bande.hide()

func _ouvrir():
	panneau_ouvert=true
	bande.show()
	d.saisie69.release_focus()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()

func clavier(ouvert:bool):
	bande.visible=d.mode70 and panneau_ouvert and not ouvert

func _exemple(texte:String):
	if actif:return
	if d.prive79 and texte.begins_with("Modélise"):texte="Modélise une adulte en bustier noir"
	if d.prive79 and texte.begins_with("Crée une cinématique"):texte="Filme cette impératrice en robe rouge pendant 5 secondes"
	if texte.begins_with("Crée une image") and reference:texte="Prends exemple sur cette image et crée une illustration style BD"
	if texte.begins_with("Génère une vidéo"):
		if reference:texte+=" avec cette image"
		elif derniere:texte+=" avec la dernière image"
		elif dernier.get("role","")!="":texte+=" de ce personnage"
		else:texte+=" de montagnes sous la neige"
	d.saisie69.text=texte
	d.saisie69.grab_focus()
	d.saisie69.caret_column=texte.length()

func _autorise() -> bool:
	return d.mode70 and d.salon69.visible and d.ouvert60() and d.verifier68()

func choisir():
	if actif or is_instance_valid(d.demande70) or not _autorise():return
	_dialogue(false)

func _dialogue(sortie:bool):
	if is_instance_valid(dialogue):return
	# Le jeu émule le tactile dans son propre viewport, pas dans les fenêtres.
	tactile_initial=Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch=true
	dialogue=FileDialog.new()
	dialogue.access=FileDialog.ACCESS_FILESYSTEM
	dialogue.use_native_dialog=false
	dialogue.file_mode=FileDialog.FILE_MODE_OPEN_DIR if sortie else FileDialog.FILE_MODE_OPEN_FILE
	dialogue.title="Copier la création dans un dossier" if sortie else "Joindre une image locale • PNG ou JPEG"
	dialogue.process_mode=Node.PROCESS_MODE_ALWAYS
	dialogue.add_theme_font_size_override("font_size",22)
	dialogue.canceled.connect(_fermer_dialogue)
	add_child(dialogue)
	if sortie:
		dialogue.dir_selected.connect(_copier)
	else:
		dialogue.filters=PackedStringArray(["*.png,*.jpg,*.jpeg ; Images PNG et JPEG"])
		dialogue.file_selected.connect(joindre)
	var dossier:=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS if sortie else OS.SYSTEM_DIR_PICTURES)
	if DirAccess.dir_exists_absolute(dossier):dialogue.current_dir=dossier
	dialogue.popup_centered_ratio(.88)

func _fermer_dialogue():
	if is_instance_valid(dialogue):
		Input.emulate_mouse_from_touch=tactile_initial
		dialogue.hide()
		dialogue.queue_free()
	dialogue=null

func joindre(chemin:String):
	_fermer_dialogue()
	if actif or not _autorise():return
	var image:Image=entree.lire(chemin)
	if not image:
		d.statut69.text="Lecture refusée • choisis un PNG ou JPEG accessible, de 12 Mio et 16 mégapixels maximum."
		return
	reference=image
	photo.texture=ImageTexture.create_from_image(image)
	photo.show()
	retirer.show()
	legende.text="Référence jointe • %d × %d • conservée pour tes demandes jusqu’au retrait."%[image.get_width(),image.get_height()]
	d.statut69.text="Image locale • aucune transmission. Essaie « Anime cette image 5 secondes »."
	if en_attente!="" and d.saisie69.text.is_empty():d.saisie69.text=en_attente
	en_attente=""
	_ouvrir()

func _retirer():
	if actif:return
	reference=null
	photo.texture=null
	photo.hide()
	retirer.hide()
	legende.text="Aucune référence jointe. Pour réutiliser un résultat, indique « la dernière image »."

func exporter() -> bool:
	if actif:return true
	if fichier=="":return false
	_dialogue(true)
	return true

func _copier(dossier:String):
	_fermer_dialogue()
	if not _autorise() or not _local(fichier) or not dossier.is_absolute_path():return
	if premier_fichier!="" and premier_fichier!=fichier:
		if not _copie_unitaire(dossier,premier_fichier):return
		premier_fichier=""
	_copie_unitaire(dossier,fichier)

func _copie_unitaire(dossier:String, original:String) -> bool:
	if not _local(original):return false
	var destination:=dossier.path_join(original.get_file())
	var dir:=DirAccess.open(dossier)
	if not dir or dir.is_link(original.get_file()) or FileAccess.file_exists(destination):
		d.statut69.text="Dossier inaccessible ou nom déjà pris. L’original reste dans AtelierChronos."
		return false
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(original),destination)!=OK:
		d.statut69.text="Copie impossible. L’original reste dans AtelierChronos."
		return false
	d.statut69.text="Copie enregistrée • "+destination
	return true

func traiter(q:String) -> bool:
	var t:String=d.esprit69.simple(q.left(1600))
	if t in ["studio","aide studio","aide creation","que peux tu creer"]:
		_ouvrir()
		d.ajouter70(q,analyse.AIDE)
		return true
	if t in ["retire l image","retirer image","retire la photo"]:
		_retirer()
		return true
	if d.prive79 and analyse.contient(t,["sexy","hot","coquine","lingerie","bustier","sensuelle"]) and not analyse.contient(t,["modelise","modeliser","modele 3d","image","photo","film","video","filme","anime","portrait","dessine","personnage","femme","reine","imperatrice","variante","la meme","ajoute","rends la"]):return false
	var p:Dictionary=analyse.preparer(t,q,reference!=null,derniere!=null,dernier)
	if p.is_empty():
		if "cinematique" in t or "travelling" in t:fichier=""
		return false
	if p.has("message"):
		d.ajouter70(q,p.message)
		if p.has("manque"):
			en_attente=q
			d.saisie69.text=q
		return true
	if p.role=="Muse" and not d.prive79:
		d.ajouter70(q,"Ouvre Sexy 18+ dans le dialogue puis renvoie ta demande pour le studio Couture.")
		return true
	premier_fichier=""
	return _lancer(q,p,t)

func _lancer(q:String, p:Dictionary, t:String) -> bool:
	var tache:Dictionary={}
	if p.atelier:
		var file=d.studio77
		if is_instance_valid(file) and not file.jobs.is_empty():
			tache=file.jobs[file.index].duplicate()
		if tache.get("step",0)!=4 or tache.kind=="code" or p.type=="modele":
			d.ajouter70(q,"Sélectionne une scène terminée dans Atelier, puis utilise Image / vidéo.")
			return true
		p.role=""
		p.taille_scene=0.0 if tache.kind=="personnage" else float(tache.size)
		if not analyse.contient(t,["cette image","cette photo","image jointe","derniere image"]):p.source=""
	en_attente=""
	d.arreter_amorce72()
	var ref:Image=reference if p.source=="jointe" else derniere if p.source=="derniere" else null
	var couleur:=Color("2e99b1")
	if ref:couleur=entree.palette(ref)
	if p.couleur!="":couleur=Color(p.couleur)
	p.couleur= couleur.to_html(false) if p.role!="" else p.couleur
	var taille:=_taille(p,ref)
	var nature:String={"modele":"Personnage 3D","image":"Illustration PNG","video":"Vidéo AVI • %d s"%p.duree}[p.type]
	if p.atelier:nature+=" • atelier • "+tache.kind
	if p.role=="Muse":nature+=" • adulte stylisée • "+p.tenue
	elif p.role!="":nature+=" • "+p.role+" mécanique"
	if ref:nature+=" • "+("palette de la référence" if p.type=="modele" or p.style=="palette" else ("dernier PNG" if p.source=="derniere" else "image jointe")+" • "+p.style)
	elif p.type!="modele" and not p.atelier:nature+=" • décor procédural"
	if p.type!="modele":nature+=" • %d × %d"%[taille.x,taille.y]
	_ecran_fermer()
	lire.hide()
	clip=""
	positions.clear()
	if p.has("suite"):nature="1/2 • "+nature+" puis vidéo de %d s"%p.suite.duree
	elif premier_fichier!="":nature="2/2 • "+nature
	plan=p
	actif=true
	debut=Time.get_ticks_msec()
	index=0
	total=p.duree*24 if p.type=="video" else 1
	d.ajouter70(q,nature+"\nPréparation du rendu local…")
	legende.text=nature
	_ouvrir()
	d.envoi70.show()
	d.pause_bouton70.hide()
	d.moteur70.disabled=true
	d.coller70.disabled=true
	d.bouton75.disabled=true
	d.envoyer69.disabled=true
	texture=null
	vignette.texture=null
	if not _chemins():
		_erreur("Stockage privé indisponible.")
		return true
	var objet:Node3D
	if p.atelier:
		objet=d.studio77.build(tache)
		if not objet:
			_erreur("Scène indisponible.")
			return true
	elif p.role!="":
		var constructeur=d.script70("res://ovni/Couture79.gd" if p.role=="Muse" else "res://ovni/Personnage78.gd")
		if not constructeur:return true
		objet=constructeur.creer(p,couleur)
	if p.type=="modele":
		var scene:=PackedScene.new()
		if scene.pack(objet)!=OK or ResourceSaver.save(scene,provisoire)!=OK:
			objet.free()
			_erreur("Écriture de la scène impossible.")
			return true
		d.atelier70.reset()
		d.atelier70.scene=scene
		d.atelier70.format=p.role
	if DisplayServer.get_name()=="headless":
		if objet:objet.free()
		if p.type=="modele":_terminer()
		else:_erreur("Le rendu nécessite un écran Godot actif.")
		return true
	vue=SubViewport.new()
	vue.size=taille
	vue.own_world_3d=true
	vue.render_target_update_mode=SubViewport.UPDATE_DISABLED
	vue.disable_3d=true
	add_child(vue)
	decor=d.script70("res://ovni/Decor78.gd")
	if not decor:
		if objet:objet.free()
		return true
	decor.installer(vue,p,ref,couleur,objet)
	if p.type=="video":
		film=d.script70("res://ovni/Avi78.gd")
		if not film or not film.ouvrir(provisoire,taille,p.duree):
			_erreur("Impossible de démarrer la vidéo.")
			return true
	_suivante()
	return true

func _taille(p:Dictionary, ref:Image) -> Vector2i:
	var grand:=768 if p.type=="video" else 1280
	if p.type=="modele":grand=640
	var ratio:=16./9.
	if p.cadre=="auto" and ref and p.type!="modele":ratio=clampf(ref.get_size().aspect(),.4,2.5)
	elif p.cadre=="vertical":ratio=9./16.
	elif p.cadre=="carre":ratio=1.
	return Vector2i(grand,2*roundi(grand/ratio/2.)) if ratio>1. else Vector2i(2*roundi(grand*ratio/2.),grand)

func _chemins() -> bool:
	var parent:=DirAccess.open("user://")
	if not parent or parent.is_link("AtelierChronos"):return false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))!=OK:return false
	var id:="Chronos_%d_%d"%[Time.get_ticks_usec(),randi()]
	var ext:String={"modele":".tscn","image":".png","video":".avi"}[plan.type]
	var rep:=DirAccess.open(DOSSIER)
	if not rep:return false
	for nom in [id+ext,"."+id+".part"+ext]:
		if rep.is_link(nom) or rep.file_exists(nom):return false
	cible=DOSSIER.path_join(id+ext)
	provisoire=DOSSIER.path_join("."+id+".part"+ext)
	return true

func _suivante():
	decor.poser(plan,index/24.,float(index)/maxi(1,total-1))
	vue.render_target_update_mode=SubViewport.UPDATE_ONCE
	RenderingServer.frame_post_draw.connect(_capturer.bind(generation),CONNECT_ONE_SHOT)

func _capturer(ticket:int):
	if ticket!=generation or not actif:return
	if not _autorise():
		annuler()
		return
	if Time.get_ticks_msec()-debut>LIMITE:
		_erreur("Rendu trop long. Essaie une durée plus courte.")
		return
	var im:=vue.get_texture().get_image()
	if not im or im.is_empty() or im.get_size()!=vue.size:
		_erreur("Image de rendu indisponible.")
		return
	if film and not film.ajouter(im):
		_erreur("Écriture interrompue • stockage ou plafond de 64 Mio.")
		return
	index+=1
	if index==1 or index%4==0 or index==total:
		if not texture:
			texture=ImageTexture.create_from_image(im)
			vignette.texture=texture
		else:texture.update(im)
		d.statut69.text="Studio • rendu %d / %d • %d %%"%[index,total,roundi(100.*index/total)]
	if index<total:
		_suivante()
		return
	if film and not film.terminer():
		_erreur("La vidéo est incomplète.")
		return
	if plan.type=="image" and im.save_png(provisoire)!=OK:
		_erreur("Impossible de sauvegarder le PNG.")
		return
	_terminer(im)

func _terminer(image:Image=null):
	if not _autorise():
		annuler()
		return
	var f:=FileAccess.open(provisoire,FileAccess.READ)
	if not f or f.get_length()<32:
		_erreur("Fichier incomplet.")
		return
	f.close()
	if FileAccess.file_exists(cible) or DirAccess.rename_absolute(ProjectSettings.globalize_path(provisoire),ProjectSettings.globalize_path(cible))!=OK:
		_erreur("Enregistrement final impossible.")
		return
	fichier=cible
	provisoire=""
	var suite:Dictionary=plan.get("suite",{})
	plan.erase("suite")
	dernier=plan.duplicate()
	if plan.type=="image":derniere=image
	var bilan:="Création enregistrée dans "+fichier+". Appuie sur Exporter pour en faire une copie."
	if texture:
		lire.text="Lire" if film else "Voir"
		lire.show()
	if film:
		clip=fichier
		positions=film.index.duplicate()
		for i in total:positions[2*i]+=film.debut_movi+8
		bilan="Vidéo muette • %d images à 24 i/s. "%total+bilan
	if plan.type=="modele":bilan="Scène avec collision et animation Veille. "+bilan
	if not suite.is_empty():
		_fin("Première étape enregistrée • "+fichier)
		if _autorise():
			premier_fichier=fichier
			if dernier.type=="modele":suite.couleur=dernier.couleur
			_lancer("Suite de la demande • vidéo",suite,"")
		return
	if premier_fichier!="":bilan+=" Les deux fichiers sont prêts à exporter."
	_fin(bilan)

func _fin(message:String):
	generation+=1
	actif=false
	if film:film.fermer()
	film=null
	if provisoire!="" and FileAccess.file_exists(provisoire):DirAccess.remove_absolute(ProjectSettings.globalize_path(provisoire))
	provisoire=""
	if is_instance_valid(vue):vue.queue_free()
	vue=null
	decor=null
	d.envoi70.hide()
	d.pause_bouton70.show()
	d.moteur70.disabled=false
	d.coller70.disabled=false
	d.bouton75.disabled=false
	d.envoyer69.disabled=false
	if not d.messages69.is_empty():
		d.messages69[-1]=legende.text+"\n"+message
		d.afficher69()
	d.statut69.text=message

func _erreur(message:String):
	if actif:
		texture=null
		vignette.texture=null
		_fin(message)

func annuler():
	_erreur("Création interrompue. Aucun nouveau fichier conservé.")

func fermer():
	_ecran_fermer()
	annuler()
	_fermer_dialogue()
	_reduire()

func effacer():
	fermer()
	positions.clear()
	clip=""
	lire.hide()
	_retirer()
	vignette.texture=null
	texture=null
	derniere=null
	dernier.clear()
	premier_fichier=""
	plan.clear()
	en_attente=""
	fichier=""

# Lecture du dernier AVI avec les positions établies par notre propre encodeur.
# On ne demande jamais à Godot de charger une ressource fournie par le modèle.
func apercu():
	if actif or not texture or not _autorise():return
	_ecran_fermer()
	if not positions.is_empty():
		if not _local(clip):return
		lecture=FileAccess.open(clip,FileAccess.READ)
		if not lecture:
			d.statut69.text="Vidéo indisponible."
			return
		debut_lecture=Time.get_ticks_msec()
		lu=-1
		set_process(true)
	ecran.texture=texture
	ecran.get_parent().show()

func _ecran_fermer():
	set_process(false)
	if lecture:lecture.close()
	lecture=null
	if is_instance_valid(ecran):
		ecran.texture=null
		ecran.get_parent().hide()

func _process(_delta):
	if not lecture:return
	var i:=floori((Time.get_ticks_msec()-debut_lecture)*.024)
	if i==lu:return
	if i*2>=positions.size():
		lecture.close()
		lecture=null
		set_process(false)
		return
	if not _autorise():return
	lu=i
	lecture.seek(positions[i*2])
	var octets:=lecture.get_buffer(positions[i*2+1])
	var im:=Image.new()
	if entree.dimensions(octets)!=Vector2i(texture.get_size()) or im.load_jpg_from_buffer(octets)!=OK:
		_ecran_fermer()
		d.statut69.text="Image vidéo illisible."
		return
	im.convert(texture.get_format())
	texture.update(im)

func _local(chemin:String) -> bool:
	var parent:=DirAccess.open("user://")
	var dossier:=DirAccess.open(DOSSIER)
	return chemin.get_base_dir()==DOSSIER and parent!=null and not parent.is_link("AtelierChronos") and dossier!=null and not dossier.is_link(chemin.get_file()) and dossier.file_exists(chemin.get_file())
