extends RefCounted
const Corps=preload("res://ahsoka133/Corps.gd")
const Geste=preload("res://auto134/Geste.gd")

# Essai sur le squelette utilisé au Temple. Même moteur, même horloge figée,
# aucun effet de combat. Conserver les protections de tir et de mêlée en partie.
static func pose(b,code,poses,main,t,h=0.):
	b.animer(0.,false,{"code":code,"cible":true,"geste":t,"main":main,"hauteur":h,"poses":poses})

static func tester(e,poses):
	if poses.elan==poses.contact and poses.contact==poses.retour:return "trois poses identiques"
	for g in e.gestes:
		if g.poses==poses:return "séquence déjà apprise"
	var b=Corps.new()
	b.hide()
	e.add_child(b)
	var motif="modèle 3D indisponible"
	if b.monter():
		b.moteur=e.corps.moteur
		b.garde=1.
		motif=mesurer(b,e.code("Ahsoka"),poses,e.gestes)
	b.queue_free()
	return motif

static func mesurer(b,code,poses,gestes):
	var trace=[]
	var original=[]
	for main in 2:
		for t in [.25,.5,.75]:
			pose(b,code,{},main,t)
			for i in 2:original.append(b.segment(i)[1])
			pose(b,code,poses,main,t)
			for i in 2:
				var lame=b.segment(i)
				if not lame[1].is_finite() or lame[1].y<.04:return "pointe hors limites"
				trace.append(lame[1])
		for h in [-.28,0.,.24]:
			var cible=Vector3(0,1.22+h,1.15)
			var ecart=INF
			for t in [.42,.5,.58]:
				pose(b,code,poses,main,t,h*1.3)
				var lame=b.segment(main)
				var proche=Geometry3D.get_closest_point_to_segment(cible,lame[0],lame[1])
				ecart=minf(ecart,cible.distance_to(proche))
			if ecart>=.48:return "cible manquée • main %s • hauteur %.2f m"%["G" if main==0 else "D",cible.y]
	if ecart_moyen(trace,original)<.16:return "écart moyen des pointes inférieur à 16 cm"
	for g in gestes:
		var autre=[]
		for main in 2:
			for t in [.25,.5,.75]:
				pose(b,code,g.poses,main,t)
				for i in 2:autre.append(b.segment(i)[1])
		if ecart_moyen(trace,autre)<.16:return "trop proche du geste %d"%g.id
	return ""

static func ecart_moyen(a,b):
	var somme=0.
	for i in a.size():somme+=a[i].distance_to(b[i])
	return somme/a.size()
