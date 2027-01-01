extends VBoxContainer
const P=preload("res://auto134/Programme.gd")
const Partition=preload("res://ovni/Partition117.gd")
var ecole
var galerie
var a
var vue=SubViewport.new()
var selection="Ahsoka"
var titre
var etat
var mesure
var texte
var pause
var modele
var boutons={}
var original=[]
var historique=false
var temps=0.
var reserve=0.
var yaw=.26
var source={}
var arc
var lecteur
var camera
var bouton_pose
var bouton_zoom
var portrait=false
var origine=false
var page=""
var etudes=[]
var outils
var recherche
var choix_os=[]
var nom_os=""
var os={}
var os_index=0
var axe=0
var curseur
var cours
var theme_cours="Sourire"

func ouvrir(labo):
	ecole=labo
	galerie=get_parent()
	a=ecole.s.a
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	for n in galerie.get_children():
		if n!=self and n.visible:
			original.append(n)
			n.hide()
	var ligne=HFlowContainer.new()
	add_child(ligne)
	a.bouton(ligne,"‹ Mes compagnons",fermer)
	for nom in P.NOMS:boutons[nom]=a.bouton(ligne,nom,choisir.bind(nom))
	pause=a.bouton(ligne,"",ecole.basculer,"09685e")
	a.bouton(ligne,"STOP",ecole.s.diag.urgence,"a33847")
	for n in ["École","Code","Os"]:
		etudes.append(a.bouton(ligne,n,ouvrir_etude.bind(n),"26516a"))
	etat=a.label(self,18,"81ecce")
	etat.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var zone=HBoxContainer.new()
	zone.size_flags_vertical=Control.SIZE_EXPAND_FILL
	zone.add_theme_constant_override("separation",16)
	add_child(zone)
	var gauche=VBoxContainer.new()
	gauche.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	gauche.size_flags_stretch_ratio=.84
	zone.add_child(gauche)
	var surface=SubViewportContainer.new()
	surface.size_flags_vertical=Control.SIZE_EXPAND_FILL
	gauche.add_child(surface)
	surface.stretch=true
	vue.own_world_3d=true
	surface.add_child(vue)
	vue.msaa_3d=Viewport.MSAA_2X
	surface.gui_input.connect(pivoter)
	var cam=Camera3D.new()
	camera=cam
	vue.add_child(cam)
	cam.fov=39.
	cam.position=Vector3(0,1.35,4.35)
	cam.look_at(Vector3(0,1.12,0))
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color("10283c")
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("e1ecff")
	cam.environment.ambient_light_energy=.79
	for i in 2:
		var soleil=DirectionalLight3D.new()
		vue.add_child(soleil)
		soleil.rotation_degrees=Vector3(-35,-25 if i==0 else 150,0)
		soleil.light_color=Color("ffefdd" if i==0 else "75ffed")
		soleil.light_energy=1.12
	var base=MeshInstance3D.new()
	base.mesh=CylinderMesh.new()
	base.mesh.height=.08
	base.mesh.top_radius=.79
	base.mesh.bottom_radius=.84
	base.mesh.material=StandardMaterial3D.new()
	base.mesh.material.albedo_color=Color("1a3e52")
	base.position.y=-.05
	vue.add_child(base)
	arc=MeshInstance3D.new()
	arc.mesh=BoxMesh.new()
	arc.mesh.size=Vector3(.028,.028,1.05)
	arc.mesh.material=StandardMaterial3D.new()
	arc.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	arc.mesh.material.albedo_color=Color("76fff2")
	arc.hide()
	vue.add_child(arc)
	mesure=a.label(gauche,18,"93dff7")
	mesure.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var onglets=HFlowContainer.new()
	gauche.add_child(onglets)
	a.bouton(onglets,"Rejouer",rejouer)
	a.bouton(onglets,"Tourner",tourner)
	bouton_zoom=a.bouton(onglets,"Portrait",zoomer)
	bouton_pose=a.bouton(onglets,"Pose GLB",basculer_pose)
	var droite=VBoxContainer.new()
	droite.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	zone.add_child(droite)
	titre=a.label(droite,21,"ffcb81")
	cours=HFlowContainer.new()
	droite.add_child(cours)
	for n in ["Sourire","Marche","Sabres","Garde"]:a.bouton(cours,n,lecon.bind(n))
	outils=HFlowContainer.new()
	droite.add_child(outils)
	recherche=LineEdit.new()
	recherche.custom_minimum_size=Vector2(205,54)
	recherche.placeholder_text="Filtrer les os"
	recherche.add_theme_font_size_override("font_size",19)
	outils.add_child(recherche)
	recherche.text_changed.connect(filtrer)
	for i in [-1,1]:
		var b=a.bouton(outils,"‹" if i<0 else "›",avancer_os.bind(i))
		b.custom_minimum_size.x=58
	curseur=a.bouton(outils,"Axe X",changer_axe)
	lecteur=ScrollContainer.new()
	lecteur.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	lecteur.size_flags_vertical=Control.SIZE_EXPAND_FILL
	droite.add_child(lecteur)
	texte=a.label(lecteur,18,"e2f1ff")
	texte.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	texte.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var onglet=HFlowContainer.new()
	droite.add_child(onglet)
	a.bouton(onglet,"Programme",journal.bind(false))
	a.bouton(onglet,"Journal des essais",journal.bind(true))
	vue.size_changed.connect(cadrer)
	choisir(selection)

func fermer():
	for n in original:
		if is_instance_valid(n):n.show()
	queue_free()

func pivoter(event):
	if event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		yaw+=event.relative.x*.012
		if is_instance_valid(modele):modele.rotation.y=yaw
		accept_event()

func cadrer():
	var ah=selection=="Ahsoka"
	bouton_pose.visible=ah
	bouton_zoom.visible=ah
	bouton_pose.text="Animer" if origine else "Pose GLB"
	bouton_zoom.text="En pied" if portrait else "Portrait"
	camera.position=Vector3(0,1.35,4.35)
	var point=Vector3(0,1.12,0)
	if ah:
		point=Vector3(0,1.54 if portrait else .98,0)
		var ratio=float(vue.size.x)/maxf(1.,vue.size.y)
		var recul=maxf(3.65,4.02/maxf(.4,ratio)) if not portrait else 1.13
		camera.position=point+Vector3(0,.085 if portrait else .32,recul)
	camera.look_at(point)

func zoomer():
	portrait=not portrait
	cadrer()

func basculer_pose():
	if page=="Os":
		page=""
		outils.hide()
	if selection!="Ahsoka" or not is_instance_valid(modele):return
	origine=not origine
	modele.pose_originale(origine)
	if origine:
		yaw=0.
		modele.rotation.y=yaw
		mesure.text="Pose du GLB • 1 047 os"
	else:
		temps=0.
		mesure.text="Ahsoka"
	cadrer()

func choisir(nom):
	page=""
	outils.hide()
	cours.hide()
	for b in etudes:b.visible=nom=="Ahsoka"
	if is_instance_valid(modele):modele.free()
	selection=nom
	origine=false
	portrait=false
	arc.hide()
	cadrer()
	cadrer.call_deferred()
	for n in boutons:boutons[n].add_theme_stylebox_override("normal",a.fond("09685e" if n==nom else "1c354c",12))
	var ok=false
	if nom=="Ahsoka":
		modele=preload("res://ahsoka133/Corps.gd").new()
		vue.add_child(modele)
		modele.moteur=ecole.corps.moteur
		ok=modele.monter()
	else:
		modele=preload("res://ovni/Modele117.gd").new()
		vue.add_child(modele)
		ok=modele.monter(nom,Partition.compiler(a.duo117.carnet.etat.versions,nom))
	if not ok:
		modele.free()
		mesure.text="Modèle indisponible"
	else:modele.rotation.y=yaw
	rejouer()
	journal(false)

func journal(on):
	if page=="Os" and origine:basculer_pose()
	page=""
	cours.hide()
	outils.hide()
	historique=on
	lecteur.scroll_vertical=0
	actualiser()

func tourner():
	yaw+=PI*.5
	if is_instance_valid(modele):modele.rotation.y=yaw

func rejouer():
	if origine:basculer_pose()
	temps=0.
	if is_instance_valid(modele):
		modele.temps=0.
		if selection!="Ahsoka":modele.avance=0.
		else:
			modele.phase=0.
			modele.garde=0.
			modele.mouvement=0.

func actualiser():
	pause.text="Suspendre auto" if ecole.actif else "Reprendre auto"
	etat.text=ecole.etat
	var v=ecole.programmes.get(selection,{})
	source=v.get("code",{})
	titre.text=selection+"   •   "+("v%d   •   %s"%[v.version,v.origine] if v else "En préparation")
	if page!="":
		texte_etude()
		return
	if historique:
		var j=ecole.faits.duplicate()
		j.reverse()
		texte.text="Essais des trois compagnons\n\n"+"\n\n".join(j)
		return
	if not source:
		texte.text="Le premier essai démarre automatiquement hors combat quand l’atelier est actif."
		return
	var b=ecole.stats(selection)
	var bilan=ecole.resultats[selection]
	texte.text="Au Temple\n%.1f m parcourus • "%b.metres
	if selection=="Ahsoka":
		texte.text+="%d frappes • %d parades"%[b.frappes,b.parades]
		var duo=ecole.s.g.studio131.mesures132.get("ahsoka",{})
		if duo:texte.text+="\nAlina • %d choix d’assaut avec appui, %d replis évités"%[duo.assauts,duo.replis_evites]
	else:texte.text+="%d tirs • %d soins • +%d PV"%[b.tirs,b.soins,b.pv]
	var type="Programme actif" if ecole.actif and ecole.autorise() else "Programme en pause"
	texte.text+="\n\nSimulation • %d/3 approches réussies\n%.1f m • rappel et secours validés\n\n%s\n%s"%[bilan.approches,bilan.metres,type,P.source(source,selection)]

func _process(dt):
	if not is_visible_in_tree() or not is_instance_valid(ecole):return
	reserve-=dt
	if reserve<=0.:
		reserve=.35
		actualiser()
	if not is_instance_valid(modele) or not source or not ecole.actif or not ecole.autorise() or a.duo117.chaud:return
	if selection=="Ahsoka":
		modele.moteur=ecole.corps.moteur
		if page=="Os":
			if nom_os!="":
				temps+=dt
				modele.poser(nom_os,Quaternion([Vector3.RIGHT,Vector3.UP,Vector3.BACK][axe],.10*sin(temps*2.7)))
			return
		if origine:return
		if page=="École":
			demonstration(dt)
			return
	temps+=dt
	var cycle=fposmod(temps,5.)
	var marche=cycle<2.3
	var t=fposmod(maxf(cycle-2.3,0.),source.tempo*.1 if selection=="Ahsoka" else 1.2)
	var coup=t/(source.coupe*.01) if cycle>=2.3 and cycle<4.2 else -1.
	var phase="Marche" if marche else (("Sabres" if selection=="Ahsoka" else "Tir") if cycle<4.2 else ("Couverture" if selection=="Ahsoka" else "Soin"))
	mesure.text=("GLB original • " if selection=="Ahsoka" else "Aperçu • ")+phase
	arc.visible=phase=="Tir" and t<.14
	if selection=="Ahsoka":
		var main=(1+int(maxf(0.,cycle-2.3)/(source.tempo*.1)))%2 if source.main=="alternance" else int(source.main=="droite")
		modele.animer(dt,marche,{"vitesse":1.25+.65*source.vitesse,"cible":true,"geste":coup if coup<=1. else -1.,"main":main,"code":source})
	else:
		modele.animer(dt,marche,P.geste(source,phase))
		arc.rotation.y=yaw
		arc.position=Vector3(-.19,1.24,1.05).rotated(Vector3.UP,yaw)

func ouvrir_etude(n):
	if selection!="Ahsoka" or not is_instance_valid(modele):return
	if origine:basculer_pose()
	page=n
	historique=false
	lecteur.scroll_vertical=0
	outils.visible=n=="Os"
	cours.visible=n=="École"
	if n=="Os":
		modele.pose_originale(true)
		origine=true
		os=JSON.parse_string(FileAccess.get_file_as_string("res://ahsoka135/Os.json"))
		recherche.text="DEF-hand"
		filtrer(recherche.text)
	elif n=="École":lecon(theme_cours)
	else:portrait=false
	cadrer()
	actualiser()

func lecon(n):
	if origine:basculer_pose()
	theme_cours=n
	portrait=n=="Sourire"
	temps=0.
	yaw=.25
	modele.rotation.y=yaw
	modele.pose_originale(false)
	cadrer()

func filtrer(filtre):
	choix_os.clear()
	for nom in os:
		if filtre.is_empty() or nom.findn(filtre)>=0:choix_os.append(nom)
	os_index=0
	avancer_os(0)

func avancer_os(delta):
	if page!="Os" or not is_instance_valid(modele):return
	modele.rig.reset_bone_poses()
	nom_os=""
	if choix_os:
		os_index=posmod(os_index+delta,choix_os.size())
		nom_os=choix_os[os_index]
	temps=0.
	actualiser()

func changer_axe():
	axe=(axe+1)%3
	curseur.text="Axe "+["X","Y","Z"][axe]

func texte_etude():
	var et=ecole.corps
	titre.text="Alina   /   Ahsoka    •    "+page
	if page=="École":
		var historique_cours="\n\n".join(et.carnet)
		texte.text=et.statut+"\n"+str(et.jours)+" séance(s) • une par jour actif, hors combat\n\n"
		texte.text+="Essais sur le modèle et parcours simulé\nLes lames visent trois hauteurs de chaque côté. Le sourire mesure la levée des os des lèvres. Les distances du parcours concernent un obstacle virtuel.\n\n"+historique_cours
	elif page=="Code":
		texte.text="Alina locale • "+str(et.moteur.lignes.size())+" instructions de mouvement\n"
		if source:texte.text+=P.source(source,"Ahsoka")+"\n\n"
		texte.text+=et.moteur.source()
	else:
		mesure.text="Exploration • "+nom_os
		texte.text="1 047 os du fichier • 213 avec poids directs\n"
		if nom_os=="":
			texte.text+="Aucun os trouvé."
			return
		var id=modele.idx[nom_os]
		var parent=modele.rig.get_bone_parent(id)
		texte.text+="\n%d / %d   •   %s\n"%[os_index+1,choix_os.size(),nom_os]
		texte.text+="Parent • "+(str(modele.rig.get_bone_name(parent)) if parent>=0 else "racine")+"\n"
		texte.text+=("Poids directs sur le maillage" if os[nom_os] else "Sans poids direct • vérifier les enfants et les contraintes Blender")
		texte.text+="\n\nRotation de test ±5,7° dans le laboratoire. Efface le filtre pour parcourir tout le squelette. Essaie lip, hair, hand ou thigh.\n\nAucun changement du fichier source."

func demonstration(dt):
	temps+=dt
	var geste=-1.
	var phase_coup=temps/maxf(.25,source.tempo*.1)
	if theme_cours=="Sabres":
		geste=fposmod(temps,source.tempo*.1)/(source.coupe*.01)
		if geste>1.:geste=-1.
	var sourire=(.5-.5*cos(temps*2.1)) if theme_cours=="Sourire" else 0.
	modele.animer(dt,theme_cours=="Marche",{"code":source,"vitesse":1.25+.65*source.vitesse,"cible":theme_cours in ["Sabres","Garde"],"sourire":sourire,"main":int(phase_coup)%2,"geste":geste})
	mesure.text=theme_cours+" • programme "+str(modele.moteur.cle)
