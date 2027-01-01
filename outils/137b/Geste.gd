extends RefCounted
# Les trois poses sont des données. Aucune chaîne reçue ne devient un script.
const ETAPES=["elan","contact","retour"]
const CANAUX=["bras_g","bras_d","arc_g","arc_d","pivot","genoux"]
const MAX_GESTES=12

static func lire(x):
	if not x is Dictionary or x.size()!=ETAPES.size():return {}
	var resultat={}
	for t in ETAPES:
		var pose=x.get(t)
		if not pose is Dictionary or pose.size()!=CANAUX.size():return {}
		resultat[t]={}
		for k in CANAUX:
			var a=pose.get(k)
			if not (a is float or a is int) or not is_finite(a) or floor(a)!=a:return {}
			if a<(-2 if k!="genoux" else 0) or a>2:return {}
			resultat[t][k]=int(a)
	return resultat

static func demande(gestes,retour):
	var props={}
	for k in CANAUX:props[k]={"enum":[0,1,2] if k=="genoux" else [-2,-1,0,1,2]}
	var pose={"type":"object","properties":props,"required":CANAUX,"additionalProperties":false}
	var champs={}
	for t in ETAPES:champs[t]=pose
	var schema={"type":"object","properties":champs,"required":ETAPES,"additionalProperties":false}
	var texte="Tu es Alina, chorégraphe de combat. Programme une nouvelle attaque à deux sabres pour Ahsoka en trois poses différentes. Elan, contact, retour. À chaque pose, écris les hauteurs des deux bras et l’ouverture de chaque arc, le pivot du buste et la flexion des genoux. De -2 à 2, zéro neutre. Genoux de 0 à 2. Explore une trajectoire ample, asymétrique et fluide. La main qui frappe visera automatiquement au contact. La garde initiale et finale est ajoutée par le moteur. JSON uniquement."
	if gestes:
		var g=gestes.back()
		texte+=" Dernière séquence à dépasser "+JSON.stringify(g.poses)+". Départs en combat %d, impacts mesurés %d."%[g.departs,g.impacts]
	if retour:texte+=" Dernier test "+retour.left(165)
	return {"model":"local","stream":false,"max_tokens":230,"messages":[{"role":"user","content":texte}],"response_format":{"type":"json_object","schema":schema}}

# Interpolation cubique entre repos, trois poses et retour au repos.
static func interpoler(poses,f):
	var phase=clampf(f,0.,1.)*4.
	var i=mini(floori(phase),3)
	var a={} if i==0 else poses[ETAPES[i-1]]
	var b={} if i==3 else poses[ETAPES[i]]
	var t=smoothstep(0.,1.,phase-i)
	var p={}
	for k in CANAUX:p[k]=lerpf(a.get(k,0.),b.get(k,0.),t)
	return p

static func appliquer(v,poses,f,main):
	var p=interpoler(poses,f)
	v.buste.y+=.19*p.pivot
	v.tete.y-=.11*p.pivot
	v.buste.x+=.048*p.genoux
	for i in 2:
		var s=".L" if i==0 else ".R"
		var signe=1. if i==0 else -1.
		var h=p.bras_g if i==0 else p.bras_d
		var arc=p.arc_g if i==0 else p.arc_d
		v["DEF-thigh"+s].x-=.115*p.genoux
		v["DEF-shin"+s].x+=.23*p.genoux
		v["haut"+s]+=Vector3(signe*.145*arc,.36*h,.13*absf(h))
		v["avant"+s]+=Vector3(signe*.105*arc,.41*h,0.)
		v["lame"+s]+=Vector3(signe*.28*arc,.65*h,.14*absf(arc))
		if i==main:
			# Libérer le guidage du bras actif à l'impact, préserver l'autre bras.
			var libre=smoothstep(.03,.25,absf(f-.5))
			v["attaque"+s]+=Vector3(.32*arc*signe,.44*h,0.)*libre
			v["coupe"+s]+=Vector3(.42*arc*signe,.62*h,0.)*libre
			v["pointe"+s]+=Vector3(.57*arc*signe,.79*h,0.)*libre

static func source(g):
	var texte="Geste %d • %s • %d départs au Temple • %d impacts"%[g.id,g.modele,g.departs,g.impacts]
	for i in 3:
		var p=g.poses[ETAPES[i]]
		texte+="\n%s • bras G/D %d/%d • arcs %d/%d • pivot %d • flexion %d"%[["Élan","Contact","Retour"][i],p.bras_g,p.bras_d,p.arc_g,p.arc_d,p.pivot,p.genoux]
	return texte
