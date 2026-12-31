extends PanelContainer
const Modeles=preload("res://atelier128/Modeles.gd")
var service
var packs=OptionButton.new()
var nom_pack=LineEdit.new()
var panneau=PanelContainer.new()
var editeur=TextEdit.new()
var nom_code=LineEdit.new()
var ui
var bib
var filtre=OptionButton.new()
var liste=ItemList.new()
var details
var info
var ids=[]
var selection=""
var choix
var zone=SubViewportContainer.new()
var ecran=SubViewport.new()
var support=Node3D.new()
var animations=OptionButton.new()
var apercu
var pivot
var statut=""
var etait_actif=false
var lecteur=Modeles.new()

func initialiser(s):
	service=s
	ui=s.vue
	bib=s.g.bib
	lecteur.bib=bib
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel",ui.style("081522",20))
	var colonne=VBoxContainer.new()
	colonne.add_theme_constant_override("separation",12)
	add_child(colonne)
	var titre=ui.ligne(colonne)
	ui.texte(titre,"Bibliothèque 3D  /  Packs",28,"81e8d0")
	ui.bouton(titre,"Consulter les créations d’Alina",creations)
	ui.bouton(titre,"Exporter le rapport JSON",exporter)
	ui.bouton(titre,"Fermer",fermer)
	var barre=ui.ligne(colonne)
	nom_pack.placeholder_text="Nom du pack • facultatif"
	nom_pack.max_length=80
	nom_pack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	barre.add_child(nom_pack)
	ui.bouton(barre,"Ajouter du code",saisir,true)
	ui.bouton(barre,"Ressources du jeu",jeu)
	var actions=ui.ligne(colonne)
	for a in [["Importer un fichier","fichier"],["Importer un dossier","dossier"],["Importer un ZIP","zip"]]:
		ui.bouton(actions,a[0],choisir.bind(a[1]),true)
	ui.bouton(actions,"Explorer les ressources",explorer)
	apercu=ui.bouton(actions,"Prévisualiser en 3D",previsualiser,true)
	info=ui.texte(colonne,"",18,"ffd78c")
	var corps=ui.ligne(colonne)
	corps.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var gauche=VBoxContainer.new()
	gauche.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	corps.add_child(gauche)
	packs.custom_minimum_size.y=46
	packs.fit_to_longest_item=false
	packs.clip_text=true
	packs.add_theme_font_size_override("font_size",19)
	packs.item_selected.connect(changer_pack)
	gauche.add_child(packs)
	filtre.custom_minimum_size.y=46
	filtre.fit_to_longest_item=false
	filtre.clip_text=true
	filtre.add_theme_font_size_override("font_size",19)
	filtre.item_selected.connect(trier)
	gauche.add_child(filtre)
	liste.size_flags_vertical=Control.SIZE_EXPAND_FILL
	liste.add_theme_font_size_override("font_size",18)
	liste.add_theme_constant_override("v_separation",15)
	liste.item_selected.connect(ouvrir_fiche)
	gauche.add_child(liste)
	var droite=VBoxContainer.new()
	droite.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	droite.size_flags_stretch_ratio=1.8
	corps.add_child(droite)
	zone.size_flags_vertical=Control.SIZE_EXPAND_FILL
	zone.size_flags_stretch_ratio=2.
	zone.stretch=true
	zone.mouse_filter=Control.MOUSE_FILTER_IGNORE
	droite.add_child(zone)
	ecran.own_world_3d=true
	ecran.render_target_update_mode=SubViewport.UPDATE_DISABLED
	zone.add_child(ecran)
	ecran.add_child(support)
	var camera=Camera3D.new()
	ecran.add_child(camera)
	camera.position=Vector3(0,1.52,3.8)
	camera.look_at(Vector3(0,.82,0))
	camera.fov=36
	camera.current=true
	var amb=Environment.new()
	amb.background_mode=Environment.BG_COLOR
	amb.background_color=Color("10263a")
	amb.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color=Color("e5f6ff")
	amb.ambient_light_energy=.75
	camera.environment=amb
	var lumiere=DirectionalLight3D.new()
	lumiere.rotation_degrees=Vector3(-42,-33,0)
	ecran.add_child(lumiere)
	var navigation=ui.ligne(droite)
	pivot=ui.bouton(navigation,"Tourner  ↻",tourner)
	animations.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	animations.fit_to_longest_item=false
	animations.clip_text=true
	animations.item_selected.connect(previsualiser)
	navigation.add_child(animations)
	var scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	droite.add_child(scroll)
	details=ui.texte(scroll,"",18)
	add_child(panneau)
	panneau.add_theme_stylebox_override("panel",ui.style("081522",24))
	var pile=VBoxContainer.new()
	panneau.add_child(pile)
	ui.texte(pile,"Code de référence • lecture locale, aucune exécution",24,"76ecd0")
	ui.texte(pile,"Ne colle aucun secret. Des extraits pourront figurer dans le contexte local et le rapport JSON.")
	nom_code.placeholder_text="Nom du fichier, par exemple mouvement.gd"
	nom_code.custom_minimum_size.y=48
	pile.add_child(nom_code)
	editeur.placeholder_text="Saisis ou colle tes lignes ici…"
	editeur.size_flags_vertical=Control.SIZE_EXPAND_FILL
	editeur.add_theme_font_size_override("font_size",19)
	pile.add_child(editeur)
	var bas=ui.ligne(pile)
	ui.bouton(bas,"Coller",editeur.paste)
	ui.bouton(bas,"Ajouter au pack",ajouter_code,true)
	ui.bouton(bas,"Annuler",panneau.hide)
	panneau.hide()
	fermer()

func saisir():
	if bib.depot:return
	panneau.show()
	editeur.grab_focus()

func ajouter_code():
	if bib.depot or not service.autorise() or not service.diag.verifier68():return
	if not editeur.text.strip_edges():return
	var n=nom_code.text.get_file().strip_edges()
	if not n:n="Extrait.gd"
	if not n.get_extension().to_lower() in bib.CODES+bib.TEXTES:n+=".txt"
	var texte=editeur.text
	if service.a.cle_i:texte=texte.replace(service.a.cle_i,"[code masqué]")
	bib.commencer(n,"code",nom_pack.text if nom_pack.text.strip_edges() else "Mes extraits",texte)
	if bib.depot:
		etait_actif=true
		editeur.clear()
		nom_code.clear()
	panneau.hide()
	info.text=bib.bilan

func jeu():
	importer("OVNI","jeu")

func changer_pack(i):
	nom_pack.text=packs.get_item_text(i) if i else ""
	trier(filtre.selected)

func ouvrir():
	show()
	explorer()
	statut=bib.bilan if bib.bilan else "Les ressources restent sur cet appareil. Pour les textures liées, choisis le dossier complet ou un ZIP."
	info.text=statut

func vider():
	zone.hide()
	pivot.hide()
	animations.hide()
	ecran.render_target_update_mode=SubViewport.UPDATE_DISABLED
	for n in support.get_children():n.free()
	bib.liberer()

func fermer():
	panneau.hide()
	vider()
	if is_instance_valid(choix):choix.queue_free()
	hide()

func creations():
	fermer()
	service.ouvrir()

func exporter():
	var chemin=service.exporter()
	info.text="Exporté • "+chemin if chemin else "Écriture impossible • vérifie le stockage disponible."

func explorer():
	packs.clear()
	packs.add_item("Tous les packs")
	for cle in bib.packs:packs.add_item(cle)
	filtre.clear()
	filtre.add_item("Toutes les catégories (%d)"%bib.fiches.size())
	for c in bib.categories:filtre.add_item(c)
	trier(0)

func trier(i):
	vider()
	liste.clear()
	ids=[]
	apercu.disabled=true
	selection=""
	for f in bib.fiches.values():
		if packs.selected>0 and not bib.packs[packs.get_item_text(packs.selected)].has(f.id):continue
		if i and f.categorie!=bib.categories[i-1]:continue
		liste.add_item(("◇   " if f.type=="isolé" else "◆   ")+f.nom.get_file())
		ids.append(f.id)
	if ids:
		liste.select(0)
		ouvrir_fiche(0)
	else:
		details.text="Cette sélection est vide.\n\nGLB, glTF et OBJ avec leurs dépendances, textures PNG, JPG et WebP. Les projets sont copiés localement. Le code et les documents texte sont consultables sans exécution. Les formats inconnus restent isolés.\n\nBLEND et FBX nécessitent une conversion hors jeu en GLB. Les fichiers Godot restent isolés."

func ouvrir_fiche(i):
	vider()
	selection=ids[i]
	var f=bib.fiches[selection]
	apercu.disabled=f.type not in ["modèle","texture","matériau"]
	animations.clear()
	animations.add_item("Animation automatique")
	animations.add_item("Pose fixe")
	var lignes=[f.nom,"  •  ".join([f.categorie,f.type,str(f.octets)+" octets"])]
	lignes.append("Packs • "+", ".join(bib.noms_packs(f.id)))
	if f.detail:lignes.append(f.detail)
	if f.has("palette"):lignes.append("Couleurs • "+", ".join(f.palette))
	if f.type in ["code","document"]:lignes.append(bib.page(selection,1,1600).get("texte_non_executable",""))
	if f.has("dimensions"):
		lignes.append("Dimensions   %.3f × %.3f × %.3f"%f.dimensions)
		lignes.append("%d sommets   •   %d triangles   •   %d nœuds"%[f.sommets,f.triangles,f.structure.size()])
		lignes.append("%d os   •   %d points d’attache   •   %d collisions source"%[f.os.size(),f.attaches.size(),f.collisions.size()])
		lignes.append("En jeu, le plan définit les collisions par case.")
		for a in f.animations:animations.add_item(a[0])
		if f.animations:lignes.append("Animations   "+", ".join(f.animations.map(func(a):return a[0])))
	if f.has("memoire_estimee"):
		lignes.append("%d matériaux   •   %d textures   •   ≈ %.2f Mio"%[f.materiaux.size(),f.textures.size(),f.memoire_estimee/1048576.])
		lignes.append(f.avis)
	if f.dependances:lignes.append("Fichiers liés   "+", ".join(f.dependances.keys()))
	if f.absentes:lignes.append("À fournir   "+", ".join(f.absentes))
	for k in bib.usages.get(f.id,{}):lignes.append(k+"   •   "+bib.usages[f.id][k][1])
	details.text="\n\n".join(lignes)
	details.get_parent().scroll_vertical=0

func choisir(mode):
	if bib.depot or not service.autorise() or not service.diag.verifier68():return
	if is_instance_valid(choix):choix.queue_free()
	choix=FileDialog.new()
	choix.access=FileDialog.ACCESS_FILESYSTEM
	choix.use_native_dialog=true
	choix.file_mode=FileDialog.FILE_MODE_OPEN_DIR if mode=="dossier" else FileDialog.FILE_MODE_OPEN_FILE
	if mode=="zip":choix.add_filter("*.zip","Archive ZIP","application/zip")
	choix.title="Importer dans la bibliothèque 3D"
	choix.dir_selected.connect(importer.bind(mode))
	choix.file_selected.connect(importer.bind(mode))
	add_child(choix)
	choix.popup_file_dialog()

func importer(chemin,mode):
	if not visible or not service.autorise() or not service.diag.verifier68():return
	if service.a.surchauffe() or service.g.erreur:
		info.text=service.g.erreur if service.g.erreur else "Pause thermique. Réessaie après refroidissement."
		return
	vider()
	bib.commencer(chemin,mode,nom_pack.text)
	info.text=bib.bilan
	etait_actif=bib.depot!=null

func tourner():
	support.rotation.y+=PI*.25
	ecran.render_target_update_mode=SubViewport.UPDATE_ALWAYS if lecteur.anime else SubViewport.UPDATE_ONCE

func previsualiser(_i=0):
	if not selection or apercu.disabled or not service.autorise() or not service.diag.verifier68():return
	if service.a.surchauffe():
		info.text="Pause thermique."
		return
	vider()
	var f=bib.fiches[selection]
	var obj={"nom":f.nom}
	obj["modele" if f.type=="modèle" else "matiere"]=selection
	obj.animation="auto" if animations.selected<1 else "fixe" if animations.selected==1 else animations.get_item_text(animations.selected)
	lecteur.debut()
	if not lecteur.placer(support,obj,Vector3.ZERO,1.7,1.7,"",true):
		info.text=" • ".join(lecteur.messages)
		return
	zone.show()
	pivot.show()
	animations.visible=animations.item_count>2
	ecran.render_target_update_mode=SubViewport.UPDATE_ALWAYS if lecteur.anime else SubViewport.UPDATE_ONCE
	info.text=f.nom.get_file()+"    •    "+f.categorie

func actualiser(chaud):
	if not visible:return
	if chaud and zone.visible:
		vider()
		info.text="Prévisualisation arrêtée • pause thermique."
	if bib.depot:
		etait_actif=true
		info.text="Import en pause • température ou sonde." if chaud else bib.bilan
	elif etait_actif:
		etait_actif=false
		info.text=bib.bilan
		explorer()
