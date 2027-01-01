extends RefCounted
# Les chiffres sont des valeurs absolues. Aucune pose, arme active ou date de
# contact n'est fournie par le jeu. Seul l'encodage tient dans les 230 jetons
# du relais 117. Les pistes n'ont pas besoin du même nombre de clés.
const PISTES=["orientation","buste","tete","genouG","genouD","pas",
	"brasG","hautG","coudeG","lameG","brasD","hautD","coudeD","lameD"]
const BORD=.22

static func demande(gestes,retour):
	# Aucune piste, valeur de départ ni réponse précédente n'est envoyée.
	var props={"idee":{"type":"string","pattern":"^[a-zA-Z ]{3,20}$"},
		"saut":{"enum":[0,1,2,3,4]},"rythme":{"type":"string","pattern":"^[1-8]{2,6}$"}}
	for k in PISTES:props[k]={"type":"string","pattern":"^[0-8]{2,6}$"}
	var schema={"type":"object","properties":props,"required":props.keys(),"additionalProperties":false}
	var texte="""You are Alina, choreographer for Ahsoka with two blades. Invent a distinctive move on a blank timeline. Name your idea, then compose independent tracks to perform it. Each digit sets one absolute joint position. Each track spans the whole move. Vary lengths (2 to 6 digits). Make different shapes, reversals, holds. Never count in order or reuse curves. 4 neutral, 0 minimum, 8 maximum.
orientation: 4 facing the target, 2 left, 6 right. buste: torso twist. tete: head turn. genouG and genouD: knee bend. pas: stride.
G left and D right. bras: horizontal sweep. haut: elevation. coude: elbow bend. lame: blade angle. Stagger left and right.
saut: 0 grounded or 1 to 4 choose timing of jump. rythme: intervals from 1 fast to 8 slow. Compact JSON only.
"""
	var libres=0
	var attaques=0
	var impacts=0
	for g in gestes:
		if not g.poses.has("rythme"):continue
		libres+=1
		if g.contact:attaques+=1
		impacts+=g.impacts
	texte+="Repertoire: %d originals, %d reach, %d hits. "%[libres,attaques,impacts]
	if attaques*3>libres*2:
		texte+="Explore expressive movement, balance, footwork and changes of direction. Contact is optional."
	else:
		texte+="Aim either blade through a frontal target at any instant (facing, arm sweep and elevation near 4)."
	if retour.begins_with("refusé"):
		texte+=" Last attempt rejected. Change the dynamics in multiple body regions."
	return {"duree143":true,"pistes_vierges":true,"model":"local","stream":false,"max_tokens":230,
		"messages":[{"role":"user","content":texte}],"response_format":{"type":"json_object","schema":schema}}

# Un titre libre et court identifie l'idée dans le carnet, sans influencer le banc.
static func titre_valide(nom):
	if not nom is String or nom.length()>20 or nom.strip_edges().length()<3:return false
	for i in nom.length():
		var c=nom.unicode_at(i)
		if c!=32 and not (c>=65 and c<=90) and not (c>=97 and c<=122):return false
	return true

static func lire(x):
	if not x is Dictionary or x.size()!=PISTES.size()+2+int(x.has("duree")):return {}
	var saut=x.get("saut")
	if not (saut is float or saut is int) or not is_finite(saut) or saut<0 or saut>4 or floor(saut)!=saut:return {}
	var p={"saut":int(saut)}
	if x.has("duree"):
		var secondes=x.duree
		if not (secondes is int or secondes is float) or not is_finite(secondes) or secondes<=0.:return {}
		p.duree=float(secondes)
	for k in PISTES+["rythme"]:
		var chaine=x.get(k)
		if not chaine is String or chaine.length()<2 or chaine.length()>6:return {}
		for i in chaine.length():
			var n=chaine.unicode_at(i)-48
			if n>8 or n<(1 if k=="rythme" else 0):return {}
		p[k]=chaine
	return p

# Au Temple, conserver la vitesse si deux intervalles vont dans le même sens.
# Une tenue ou un demi-tour impose une tangente nulle. Aucune clé dépassée.
static func pente(a,b):
	return 2.*a*b/(a+b) if a*b>0. else 0.

static func valeur(piste,t,duel=false):
	var x=clampf(t,0.,1.)*(piste.length()-1)
	var i=mini(floori(x),piste.length()-2)
	var a=piste.unicode_at(i)-48
	var b=piste.unicode_at(i+1)-48
	var u=x-i
	var y=lerpf(a,b,smoothstep(0.,1.,u))
	if not duel or a==b:return y
	var m=pente(a+48-piste.unicode_at(i-1),b-a) if i>0 else 0.
	var n=pente(b-a,piste.unicode_at(i+2)-48-b) if i+2<piste.length() else 0.
	return y+u*(1.-u)*((1.-u)*m-u*n)

# Calculer un temps minimal en fonction des écarts angulaires. Dilater tous
# les intervalles ensemble pour préserver le rythme donné par le modèle.
static func horloge(p):
	var intervalles=[]
	var court=INF
	var total=0.
	for c in p.rythme:
		var s=.095+.028*int(c)
		intervalles.append(s)
		court=minf(court,s)
		total+=s
	var limite=.38
	for k in PISTES:
		var ch=p[k]
		var ecart=0
		for i in range(1,ch.length()):
			ecart=maxi(ecart,absi(ch.unicode_at(i)-ch.unicode_at(i-1)))
		var vitesse=.085 if k=="orientation" else .019
		limite=maxf(limite,ecart*(ch.length()-1)*vitesse)
	var minimum=limite/(court*intervalles.size())
	if p.has("duree"):
		# La consigne inclut les transitions. Les écarts angulaires imposent
		# seulement une durée minimale. Les anciens gestes gardent leur horloge.
		var corps=maxf(total*minimum,p.duree-2.*BORD)
		for i in intervalles.size():intervalles[i]=(intervalles[i]/total)*corps
		return {"dt":intervalles,"duree":corps+2.*BORD}
	var facteur=maxf(1.,minimum)
	for i in intervalles.size():intervalles[i]*=facteur
	return {"dt":intervalles,"duree":total*facteur+2.*BORD}

static func instant(h,f):
	var temps=clampf(f,0.,1.)*h.duree
	var poids=smoothstep(0.,BORD,minf(temps,h.duree-temps))
	var reste=maxf(0.,temps-BORD)
	var t=1.
	for i in h.dt.size():
		if reste<=h.dt[i]:
			t=(i+reste/h.dt[i])/h.dt.size()
			break
		reste-=h.dt[i]
	return Vector2(t,poids)

static func direction(azimut,elevation):
	return Vector3(sin(azimut)*cos(elevation),sin(elevation),cos(azimut)*cos(elevation))

# Sorties absolues en repère local +Z, y compris les deux bras. Les seules
# transitions vers la pose extérieure se trouvent aux bords de la lecture.
static func articuler(p,t,duel=false):
	var v={"bassin":Vector3.ZERO,"buste":Vector3.UP*(valeur(p.buste,t,duel)-4.)*.15,
		"tete":Vector3.UP*(valeur(p.tete,t,duel)-4.)*.19}
	var pas=(valeur(p.pas,t,duel)-4.)*.082
	for i in 2:
		var cote="G" if i==0 else "D"
		var s=".L" if i==0 else ".R"
		var k=1. if i==0 else -1.
		var flex=valeur(p["genou"+cote],t,duel)*.14
		v["DEF-thigh"+s]=Vector3(-k*pas-flex*.48,0,-.06*k)
		v["DEF-shin"+s]=Vector3(flex,0,0)
		var az=(valeur(p["bras"+cote],t,duel)-4.)*.22
		var elevation=valeur(p["haut"+cote],t,duel)-4.
		var elev=elevation*(.105 if elevation<0. else .22)
		var coude=valeur(p["coude"+cote],t,duel)
		var lame=valeur(p["lame"+cote],t,duel)-4.
		v["haut"+s]=direction(az,elev-.29-.052*coude)
		v["avant"+s]=direction(az-.30*k,elev-.19+.11*coude)
		v["lame"+s]=direction(az-.18*k+.22*lame,elev+.035*coude+.09*lame)
	return v

static func appliquer(v,p,f,h,duel=false):
	var phase=instant(h,f)
	var pose=articuler(p,phase.x,duel)
	for k in pose:
		v[k]=pose[k] if phase.y==1. else v[k].lerp(pose[k],phase.y)
	var angle=(valeur(p.orientation,phase.x,duel)-4.)*PI*.25*phase.y
	var saut=0.
	if p.saut:
		var longueur=h.duree-2.*BORD
		var sommet=longueur*(.10+.16*p.saut)
		var demi=minf(.3,minf(sommet,longueur-sommet))
		var delta=f*h.duree-BORD-sommet
		saut=maxf(0.,4.905*(demi*demi-delta*delta))
	return Vector3(angle,saut,phase.y)

static func source(g):
	var p=g.poses
	var texte="Geste %d • %s • création libre • %.2f s • %s"%[g.id,g.modele,horloge(p).duree,"attaque" if g.contact else "hors combat"]
	if p.has("duree"):
		texte+="\nDurée choisie par Alina • %.2f s"%p.duree
		if horloge(p).duree>p.duree+.001:texte+=" • allongée pour respecter la vitesse des articulations"
	texte+="\n%d départs au Temple • %d impacts\nRythme %s • saut %d • orientation %s"%[g.departs,g.impacts,p.rythme,p.saut,p.orientation]
	texte+="\nBuste %s • tête %s • pas %s\nGenoux (flexion G/D) %s / %s"%[p.buste,p.tete,p.pas,p.genouG,p.genouD]
	for cote in ["G","D"]:
		texte+="\n%s • bras %s • hauteur %s • coude %s • lame %s"%[cote,p["bras"+cote],p["haut"+cote],p["coude"+cote],p["lame"+cote]]
	if g.has("idee"):texte="De zéro • "+g.idee+"\n"+texte
	return texte
