extends RefCounted
const Generateur=preload("res://ahsoka135/ProgrammeCorps.gd")
const Corps=preload("res://ahsoka133/Corps.gd")
const P=preload("res://auto134/Programme.gd")
const FICHIER="user://ecole_ahsoka_135.json"
var moteur=Generateur.new().ecrire(1)
var carnet=[]
var jours=0
var dernier=""
var statut="En attente d’Alina"
var bloque=false
var banc
var essais=[]
var jour=""
var reference={}

var nombre=0

func charger():
	if not FileAccess.file_exists(FICHIER):return
	bloque=true
	statut="Carnet illisible • original conservé"
	var f=FileAccess.open(FICHIER,FileAccess.READ)
	if not f or f.get_length()>200000:return
	var x=JSON.parse_string(f.get_as_text())
	if not x is Dictionary or x.get("glb")!=Corps.SHA or not x.get("cle") is float or not x.get("jour") is String or not x.get("jours") is float or not x.get("carnet") is Array:return
	for ligne in x.carnet:
		if not ligne is String:return
	carnet=x.carnet.slice(-30)
	dernier=x.jour
	jours=int(x.jours)
	moteur=Generateur.new().ecrire(int(x.cle))
	bloque=false
	statut="Dernière séance • "+dernier

func sauver():
	var f=FileAccess.open(FICHIER+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify({"glb":Corps.SHA,"jour":dernier,"jours":jours,"cle":moteur.cle,"carnet":carnet,"code":moteur.source()}))
	f.flush()
	if f.get_error()!=OK:return false
	f.close()
	var dest=ProjectSettings.globalize_path(FICHIER)
	return DirAccess.rename_absolute(dest+".tmp",dest)==OK

func interrompre():
	if is_instance_valid(banc):banc.queue_free()
	banc=null
	essais.clear()

func avancer(e,date):
	if bloque or date<=dernier or not e.actif or e.verrou:return
	if not e.programmes.has("Ahsoka") or not e.s.diag.verifier68():return
	if not is_instance_valid(banc):
		jour=date
		reference=e.programmes.Ahsoka.code.duplicate(true)
		essais=[]
		nombre=6+mini(6,jours)
		banc=Corps.new()
		banc.name="EtudeAhsoka"
		banc.hide()
		e.add_child(banc)
		if not banc.monter():
			statut="GLB indisponible • séance reportée"
			bloque=true
			interrompre()
			return
	var variante=moteur if essais.is_empty() else Generateur.new().ecrire(e.rng.randi_range(2,2000000000))
	essais.append(mesurer(variante))
	statut="Alina programme le corps • %d/%d"%[essais.size(),nombre]
	if essais.size()<nombre:return
	var vainqueur=essais[0]
	for b in essais:
		if b.ok and (not vainqueur.ok or b.points>vainqueur.points+.01):vainqueur=b
	var change=vainqueur.ok and vainqueur.programme.cle!=moteur.cle
	if change:moteur=vainqueur.programme
	var code=reference.duplicate()
	code.flanc="droite" if vainqueur.cote>0 else "gauche"
	code.approche="laterale" if absf(vainqueur.cote)>.1 else "directe"
	var transfert=[]
	for nom in ["Ahsoka","B2","212"]:
		if not e.programmes.has(nom):continue
		var candidat=e.programmes[nom].code.duplicate()
		for cle in ["approche","flanc","rythme","pas","vitesse"]:candidat[cle]=code[cle]
		var test=P.tester(candidat,nom)
		var valide=vainqueur.ok and test.get("ok",false) and e.evaluer(nom,candidat,"École • déplacement")
		transfert.append(nom+(" ✓" if valide else " ="))
	dernier=jour
	jours+=1
	var compte="%s • %d programmes • %s\nSabres %d/6 • levée des lèvres %.1f mm\nMarche • variation verticale %.1f cm\nDétour • %.2f m • marge %.2f m\nTactique • %s"%[jour,nombre,"nouveau geste" if change else ("geste conservé" if vainqueur.ok else "essai refusé"),vainqueur.touches,vainqueur.levre,vainqueur.ecart*100.,vainqueur.longueur,vainqueur.marge," · ".join(transfert)]
	carnet.push_front(compte)
	carnet=carnet.slice(0,30)
	statut="Séance %d • %s"%[jours,jour]
	e.noter("École d’Ahsoka • "+compte)
	e.sauver()
	if not sauver():statut="Séance en mémoire • écriture impossible"
	interrompre()

func mesurer(candidat):
	banc.moteur=candidat
	banc.pose_originale(false)
	var haut=-INF
	var bas=INF
	var amplitude=0.
	banc.mouvement=1.
	for i in 16:
		banc.phase=TAU*i/16.
		banc.animer(0.,true,{"code":reference})
		haut=maxf(haut,banc.position.y)
		bas=minf(bas,banc.position.y)
		var gauche=banc.rig.get_bone_global_pose(banc.idx["DEF-foot.L"]).origin
		var droite=banc.rig.get_bone_global_pose(banc.idx["DEF-foot.R"]).origin
		amplitude=maxf(amplitude,absf(gauche.z-droite.z)*Corps.ECHELLE)
	banc.mouvement=0.
	banc.phase=0.
	banc.garde=1.
	var touches=0
	var erreur=0.
	for main in 2:
		for h in [-.28,0.,.24]:
			var cible=Vector3(0,1.22+h,1.15+minf(.21,jours*.03))
			var distance=INF
			for i in 5:
				banc.animer(0.,false,{"code":reference,"main":main,"hauteur":h*1.3,"cible":true,"geste":.34+.08*i})
				var seg=banc.segment(main)
				var proche=Geometry3D.get_closest_point_to_segment(cible,seg[0],seg[1])
				distance=minf(distance,cible.distance_to(proche))
			if distance<.48:touches+=1
			erreur+=distance
	banc.garde=0.
	banc.animer(0.,false,{"sourire":1.})
	var levee=0.
	for cote in [".L",".R"]:
		var n="DEF-lip.T"+cote+".001"
		var j=banc.idx[n]
		var delta=banc.rig.get_bone_pose_position(j)-banc.rig.get_bone_rest(j).origin
		levee+=(banc.rig.get_bone_global_rest(banc.rig.get_bone_parent(j)).basis*delta).y*Corps.ECHELLE*500.
	# Couloir 2D • le rayon inclut la capsule de l'acteur.
	var obstacle=Vector2(.23*sin(float(jours)+.9),2.)
	var rayon=.66+minf(.23,jours*.035)
	var marge=-INF
	var longueur=INF
	var cote=0.
	for signe in [1.,-1.]:
		var virage=Vector2(signe*candidat.trajet.contour,2.)
		var d=INF
		for point in [Vector2.ZERO,Vector2(0,4.)]:
			d=minf(d,Geometry2D.get_closest_point_to_segment(obstacle,point,virage).distance_to(obstacle)-rayon)
		if d>marge:
			cote=virage.x
			longueur=2.*virage.length()
			marge=d
	var ecart=haut-bas
	var points=touches*20.-erreur*12.-ecart*32.-absf(levee-4.2)*1.5-longueur-absf(marge-.22)*4.-absf(amplitude-.77)*6.
	return {"ok":touches==6 and marge>.02 and ecart<.18 and amplitude>.4 and levee>2. and levee<6. and is_finite(points),"programme":candidat,"points":points,"touches":touches,"levre":levee,"ecart":ecart,"longueur":longueur,"cote":cote,"marge":marge}
