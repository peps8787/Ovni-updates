extends RefCounted
const Libre=preload("res://auto134/PartitionLibre.gd")
const Corps=preload("res://ahsoka133/Corps.gd")

# Comparer la chorégraphie dans son propre espace de poses, à temps normalisé.
# Une accélération ou une courbe constante réécrite avec plus de clés ne suffit pas.
static func trace(p):
	var resultat=[]
	for i in 17:
		var t=i/16.
		var v=Libre.articuler(p,t)
		var orientation=(Libre.valeur(p.orientation,t)-4.)*PI*.25
		resultat.append(Vector3(sin(orientation),0.,cos(orientation)))
		for k in v:
			if k!="bassin":resultat.append(v[k])
	return resultat

static func ecart(a,b):
	var somme=0.
	for i in a.size():somme+=a[i].distance_squared_to(b[i])
	return sqrt(somme/a.size())

static func tester(e,p):
	var forme=trace(p)
	var fixe=[]
	for i in 17:fixe.append_array(forme.slice(0,forme.size()/17))
	if not p.saut and ecart(forme,fixe)<.095:return {"motif":"mouvement trop faible"}
	for g in e.gestes:
		if not g.poses.has("rythme"):continue
		if ecart(forme,trace(g.poses))<.13:return {"motif":"trop proche du geste %d"%g.id}
	var h=Libre.horloge(p)
	if h.duree>3.9:return {"motif":"rotations trop rapides pour ce rythme"}
	var b=Corps.new()
	b.hide()
	e.add_child(b)
	var resultat={"motif":"modèle 3D indisponible"}
	if b.monter():
		b.moteur=e.corps.moteur
		b.garde=1.
		resultat=mesurer(b,p,h)
	b.queue_free()
	return resultat

static func mesurer(b,p,h):
	var cible=Vector3(0,1.05,1.10)
	var ecart_min=INF
	var n=maxi(28,ceili(24.*h.duree))
	for i in n+1:
		var f=float(i)/n
		b.animer(0.,false,{"cible":true,"geste":f,"poses":p,"horloge":h})
		for main in 2:
			var lame=b.segment(main)
			for bout in lame:
				if not bout.is_finite() or bout.y<.025:return {"motif":"lame hors limites"}
			if minf(f,1.-f)*h.duree<Libre.BORD:continue
			var proche=Geometry3D.get_closest_point_to_segment(cible,lame[0],lame[1])
			ecart_min=minf(ecart_min,cible.distance_to(proche))
	return {"motif":"","contact":ecart_min<.40}
