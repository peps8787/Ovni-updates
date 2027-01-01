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
	var cam=Camera3D.new()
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
		soleil.light_energy=1.2
	var base=MeshInstance3D.new()
	base.mesh=CylinderMesh.new()
	base.mesh.height=.08
	base.mesh.top_radius=.79
	base.mesh.bottom_radius=.84
	base.mesh.material=StandardMaterial3D.new()
	base.mesh.material.albedo_color=Color("267681")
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
	var droite=VBoxContainer.new()
	droite.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	zone.add_child(droite)
	titre=a.label(droite,21,"ffcb81")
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
	choisir(selection)

func fermer():
	for n in original:
		if is_instance_valid(n):n.show()
	queue_free()

func choisir(nom):
	if is_instance_valid(modele):modele.free()
	selection=nom
	for n in boutons:boutons[n].add_theme_stylebox_override("normal",a.fond("09685e" if n==nom else "1c354c",12))
	var ok=false
	if nom=="Ahsoka":
		modele=preload("res://ahsoka133/Corps.gd").new()
		vue.add_child(modele)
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
	historique=on
	lecteur.scroll_vertical=0
	actualiser()

func tourner():
	yaw+=PI*.5
	if is_instance_valid(modele):modele.rotation.y=yaw

func rejouer():
	temps=0.
	if is_instance_valid(modele):
		modele.temps=0.
		if selection!="Ahsoka":modele.avance=0.

func actualiser():
	pause.text="Suspendre auto" if ecole.actif else "Reprendre auto"
	etat.text=ecole.etat
	var v=ecole.programmes.get(selection,{})
	source=v.get("code",{})
	titre.text=selection+"   •   "+("v%d   •   %s"%[v.version,v.origine] if v else "En préparation")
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
	temps+=dt
	var cycle=fposmod(temps,5.)
	var marche=cycle<2.3
	var t=fposmod(maxf(cycle-2.3,0.),source.tempo*.1 if selection=="Ahsoka" else 1.2)
	var coup=t/(source.coupe*.01) if cycle>=2.3 and cycle<4.2 else -1.
	var phase="Marche" if marche else (("Sabres" if selection=="Ahsoka" else "Tir") if cycle<4.2 else ("Couverture" if selection=="Ahsoka" else "Soin"))
	mesure.text="Aperçu • "+phase
	arc.visible=phase=="Tir" and t<.14
	if selection=="Ahsoka":
		var main=(1+int(maxf(0.,cycle-2.3)/(source.tempo*.1)))%2 if source.main=="alternance" else int(source.main=="droite")
		modele.animer(dt,marche,{"vitesse":1.25+.65*source.vitesse,"cible":true,"geste":coup if coup<=1. else -1.,"main":main,"code":source})
	else:
		modele.animer(dt,marche,P.geste(source,phase))
		arc.rotation.y=yaw
		arc.position=Vector3(-.19,1.24,1.05).rotated(Vector3.UP,yaw)
