extends RefCounted
const Libre=preload("res://auto134/PartitionLibre.gd")
# Axe, appuis, membre gauche, membre droit. Ordre de Libre.PISTES.
const ZONES=[[0,1,2],[3,4,5],[6,7,8,9],[10,11,12,13]]
const MIROIR=[0,1,2,4,3,5,10,11,12,13,6,7,8,9]
const INVERSION=[-1,-1,-1,1,1,-1,-1,1,1,-1,-1,1,1,-1]
const N=9
const MAX_ARCHIVES=48

# Échantillons centrés, sans le tempo ni le saut. Déplacer toute une courbe
# d'un cran ou l'amplifier ne crée pas une nouvelle trajectoire.
static func signature(p):
	var pistes=[]
	for k in Libre.PISTES:
		var valeurs=PackedFloat32Array()
		var moyenne=0.
		for i in N:
			var x=Libre.valeur(p[k],float(i)/(N-1))
			valeurs.append(x)
			moyenne+=x/N
		var energie=0.
		for i in N:
			valeurs[i]-=moyenne
			energie+=valeurs[i]*valeurs[i]
		var amplitude=sqrt(energie/N)
		if amplitude>.01:
			for i in N:valeurs[i]/=amplitude
		pistes.append(valeurs)
	return pistes

static func semblable(a,b,miroir,inverse):
	# Il faut au moins trois trajectoires qui divergent, réparties sur deux
	# zones. Une modification confinée à un bras reste une variante.
	var zones=0
	var differences=0
	for zone in ZONES:
		var avant=differences
		for k in zone:
			var x=a[k]
			var y=b[MIROIR[k] if miroir else k]
			var signe=INVERSION[k] if miroir else 1
			var somme=0.
			for i in N:
				var d=x[i]-signe*y[N-1-i if inverse else i]
				somme+=d*d
			if somme>.4*N:differences+=1
		if differences>avant:zones+=1
		if zones>=2 and differences>=3:return false
	return true

static func variante(a,b):
	for miroir in [false,true]:
		for inverse in [false,true]:
			if semblable(a,b,miroir,inverse):return true
	return false

static func verifier(e,p):
	var courbes={}
	var actives=0
	for zone in ZONES:
		var mobile=false
		for i in zone:
			var piste=p[Libre.PISTES[i]]
			if piste==piste.left(1).repeat(piste.length()):continue
			mobile=true
			courbes[piste]=courbes.get(piste,0)+1
			if courbes[piste]>=6:return "même courbe sur six articulations ou plus"
		if mobile:actives+=1
	if actives<2 or courbes.size()<4:return "trop peu de courbes indépendantes"
	var forme=signature(p)
	for g in e.gestes:
		if g.poses.has("rythme") and variante(forme,signature(g.poses)):
			return "variante du geste %d"%g.id
	for ancien in e.archives_libres:
		if variante(forme,signature(ancien)):return "variante d’un geste archivé"
	return ""
