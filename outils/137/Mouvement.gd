extends RefCounted
# Poses absolues dans le repère du GLB (+Z devant). Aucun clip source.
# Temps en %, angles en degrés. Les deux bras ont chacun trois directions
# (azimut, élévation). Le solveur du rig conserve les longueurs et la prise.
const COLONNES="t % | bassin, buste, flexion, inclinaison, tête | cuisse G, genou G, cuisse D, genou D | bras G, avant-bras G, lame G | bras D, avant-bras D, lame D"
const MINIMUM=[0,-25,-38,-14,-18,-45, -62,0,-62,0, -42,-85,-65,-55,-88,-55, -96,-85,-85,-55,-88,-55]
const MAXIMUM=[100,25,38,28,18,45, 50,80,50,80, 96,48,85,76,88,84, 42,48,65,76,88,84]
const PISTES=["repos","garde","marche","frappe"]
var pistes={}
var origine="Alina locale"

static func entier(x,mini_val,maxi_val):
	return (x is int or x is float) and is_finite(x) and x>=mini_val and x<=maxi_val and x==floor(x)

static func valide(p,nom):
	if not p is Dictionary or p.size()!=2 or not p.get("poses") is Array:return false
	if not entier(p.get("duree"),38 if nom=="frappe" else 45,56 if nom=="frappe" else 480):return false
	var poses=p.poses
	if poses.size()<3 or poses.size()>9:return false
	var precedent=-8
	for ligne in poses:
		if not ligne is Array or ligne.size()!=MINIMUM.size():return false
		for i in ligne.size():
			if not entier(ligne[i],MINIMUM[i],MAXIMUM[i]):return false
		if ligne[0]-precedent<8:return false
		precedent=ligne[0]
	if poses[0][0]!=0 or precedent!=100:return false
	if nom!="frappe":return poses.front().slice(1)==poses.back().slice(1)
	# Une pose statique de la lame ne constitue pas un coup.
	var ecart=0.
	for ligne in poses:
		ecart=maxf(ecart,Vector2(ligne[14]-poses[0][14],ligne[15]-poses[0][15]).length())
	return ecart>=28.

static func normaliser(p):
	# Le lecteur JSON renvoie des flottants, même pour les entiers validés.
	var copie=p.duplicate(true)
	copie.duree=int(p.duree)
	for ligne in copie.poses:
		for j in ligne.size():ligne[j]=int(ligne[j])
	return copie

func lire(data):
	if not data is Dictionary or data.size()!=5 or data.get("origine") not in ["Alina locale","Qwen"]:return false
	for nom in PISTES:
		if not valide(data.get(nom),nom):return false
	origine=data.origine
	for nom in PISTES:pistes[nom]=normaliser(data[nom])
	return true

func donnees():
	var d=pistes.duplicate(true)
	d.origine=origine
	return d

func source():
	var texte=["Création libre • "+origine+" (frappe)","Angles en degrés • chaque direction est une paire azimut, élévation.",COLONNES]
	for n in PISTES:
		var p=pistes[n]
		texte.append("\n%s • %d poses • %.2f s"%[n.capitalize(),p.poses.size(),p.duree*.01])
		for ligne in p.poses:texte.append(str(ligne))
	return "\n".join(texte)

# Dates libres, avec une borne sur l'espacement des poses.
static func instants(rng,n):
	var t=[0]
	for i in range(1,n):t.append(roundi(i*100./n)+rng.randi_range(-3,3))
	t.append(100)
	return t

static func boucle(rng,nom):
	var marche=nom=="marche"
	var garde=nom=="garde"
	var dates=instants(rng,rng.randi_range(5,7) if marche else rng.randi_range(3,5))
	var duree=rng.randi_range(48,66) if marche else rng.randi_range(175,395)
	var poses=[]
	var amplitude=rng.randi_range(26,35)
	var flexion=rng.randi_range(40,58)
	var appui=rng.randf_range(-.24,.24)
	var balancier=rng.randi_range(11,24)
	var pivot=rng.randi_range(5,10) if marche else rng.randi_range(2,7)
	var biais=rng.randi_range(-10,10) if garde else 0
	var bras=[]
	for i in 2:
		bras.append([rng.randi_range(28,66),rng.randi_range(-59,-39) if garde else rng.randi_range(-78,-64),
			rng.randi_range(3,25),rng.randi_range(7,29) if garde else rng.randi_range(-39,-18),
			rng.randi_range(22,59),rng.randi_range(43,65) if garde else rng.randi_range(-32,-12)])
	for t in dates:
		if t==100:
			poses.append([100]+poses.front().slice(1))
			break
		var cycle=t*TAU*.01
		var torsion=roundi(pivot*sin(cycle+appui))
		var ligne=[t,torsion,biais-2*torsion,(5 if marche else 1)+rng.randi_range(-1,2),roundi(3*cos(cycle)),torsion-biais]
		for k in [1,-1]:
			var genou=roundi(flexion*maxf(0.,-k*cos(cycle+appui))) if marche else rng.randi_range(7,16) if garde else rng.randi_range(1,5)
			var cuisse=roundi(-genou*.46-k*amplitude*sin(cycle)) if marche else roundi(-genou*.45+k*biais*.5)
			ligne.append_array([cuisse,genou])
		for i in 2:
			var k=1 if i==0 else -1
			var mouvement=roundi(k*balancier*sin(cycle)) if marche else rng.randi_range(-4,4)
			var b=bras[i]
			ligne.append_array([k*b[0],b[1]+roundi(mouvement*.28),k*b[2],maxi(-55,b[3]+mouvement),
				k*(b[4]+rng.randi_range(-8,8)),b[5]+roundi(mouvement*.6)])
		poses.append(ligne)
	return {"duree":duree,"poses":poses}

static func attaque(rng):
	# Tirer un point de passage devant l'adversaire et explorer les poses
	# possibles de part et d'autre. Aucun catalogue d'arcs ou d'enchaînements.
	var contact=rng.randi_range(42,58)
	var dates=instants(rng,rng.randi_range(2,3))
	var suite=instants(rng,rng.randi_range(2,3))
	var poses=[]
	var entree=Vector2.from_angle(rng.randf_range(-PI,PI))*rng.randf_range(47.,65.)
	var sortie=-entree.normalized().rotated(rng.randf_range(-1.4,1.4))*rng.randf_range(36.,65.)
	var depart=rng.randi_range(-16,-4)
	var hauteur=rng.randi_range(-7,9)
	var contre=rng.randi_range(15,48)
	var garde=rng.randi_range(16,54)
	var poids=rng.randi_range(16,26)
	var flexion=rng.randi_range(6,14)
	var soutien=rng.randi_range(5,22)
	var temps=[]
	for t in dates:temps.append(roundi(contact*t*.01))
	for t in suite.slice(1):temps.append(contact+roundi((100-contact)*t*.01))
	for t in temps:
		var distance=absf(contact-t)/float(contact if t<contact else 100-contact)
		var deviation=entree if t<contact else sortie
		# Chaque point intermédiaire est libre dans un cône. La phase de
		# sortie peut bifurquer sans reproduire la trajectoire d'entrée.
		if distance>0. and distance<1.:
			deviation=deviation.rotated(rng.randf_range(-.72,.72))
			distance=clampf(distance+rng.randf_range(-.15,.15),.2,.9)
		deviation*=distance
		var x=deviation.x
		var y=deviation.y
		var buste=roundi(x*.36)+rng.randi_range(-5,5)
		var appui=poids+roundi(8.*(1.-distance))
		var arriere=flexion+roundi(5.*distance)
		poses.append([t,roundi(buste*.36),buste,roundi(12.-distance*8.),roundi(-x*.12),-buste,
			-roundi(appui*.47)-6,appui,4-roundi(arriere*.45),arriere,
			roundi(x*.61)+rng.randi_range(0,9),roundi(y*.43)+rng.randi_range(-25,-14),
			maxi(-65,roundi(x*.74)+rng.randi_range(-21,-10)),maxi(-55,roundi(y*.57)+rng.randi_range(-21,-9)),
			roundi(depart+x),roundi(clampf(hauteur+y,-53.,82.)),
			-contre,roundi(-46.-distance*15.),roundi(-contre*.6-x*.32),soutien+roundi(distance*6.),
			roundi(-garde-x*.38),roundi(43.-y*.41)])
	return {"duree":rng.randi_range(40,56),"poses":poses}

func inventer(rng,proposition={}):
	for n in ["repos","garde","marche"]:pistes[n]=boucle(rng,n)
	origine="Qwen" if proposition else "Alina locale"
	pistes.frappe=normaliser(proposition) if proposition else attaque(rng)
	return self

# Interpolation cubique monotone, avec raccord cyclique sauf pour la frappe.
# Une tangente nulle à chaque changement de sens évite les dépassements.
static func pente(a,b):
	return 2.*a*b/(a+b) if a*b>0. else 0.

func echantillon(n,f):
	var lignes=pistes[n].poses
	var t=clampf(f,0.,1.)*100.
	var i=0
	while i<lignes.size()-2 and t>lignes[i+1][0]:i+=1
	var a=lignes[i]
	var b=lignes[i+1]
	var avant=lignes[i-1] if i>0 else lignes[-2]
	var apres=lignes[i+2] if i+2<lignes.size() else lignes[1]
	var dt=float(b[0]-a[0])
	var gauche=float(a[0]-avant[0]+(100 if i==0 else 0))
	var droite=float(apres[0]-b[0]+(100 if i+2==lignes.size() else 0))
	var u=(t-a[0])/dt
	var sortie=PackedFloat32Array()
	sortie.resize(a.size())
	for j in range(1,a.size()):
		var d=(b[j]-a[j])/dt
		var m=pente((a[j]-avant[j])/gauche,d) if n!="frappe" or i>0 else 0.
		var p=pente(d,(apres[j]-b[j])/droite) if n!="frappe" or i+2<lignes.size() else 0.
		sortie[j]=lerpf(a[j],b[j],u*u*(3.-2.*u))+dt*u*(1.-u)*(m*(1.-u)-p*u)
	return sortie

static func melanger(a,b,poids):
	for j in range(1,a.size()):a[j]=lerpf(a[j],b[j],poids)

static func direction(p,j):
	var azimut=deg_to_rad(p[j])
	var elevation=deg_to_rad(p[j+1])
	return Vector3(sin(azimut)*cos(elevation),sin(elevation),cos(azimut)*cos(elevation))

func jouer(v,temps,phase,marche,garde,f,main,hauteur):
	var n="garde" if garde>=1. else "repos"
	var pose=echantillon(n,fposmod(temps*100./pistes[n].duree,1.))
	if garde>0. and garde<1.:
		melanger(pose,echantillon("garde",fposmod(temps*100./pistes.garde.duree,1.)),garde)
	if marche>0.:melanger(pose,echantillon("marche",phase/TAU),marche)
	if f>=0. and f<=1.:
		var coup=echantillon("frappe",f)
		coup[15]=clampf(coup[15]+rad_to_deg(atan(hauteur)),-60.,82.)
		if main==1:
			for j in [1,2,4,5,10,12,14,16,18,20]:coup[j]=-coup[j]
			for j in [6,7,10,11,12,13,14,15]:
				var k=j+2 if j<10 else j+6
				var tmp=coup[j]
				coup[j]=coup[k]
				coup[k]=tmp
		melanger(pose,coup,smoothstep(0.,.26,minf(f,1.-f)))
	v.bassin=Vector3.UP*deg_to_rad(pose[1])
	v.buste=Vector3(pose[3],pose[2],pose[4])*(PI/180.)
	v.tete=Vector3(-pose[3]*.5,pose[5],-pose[4]*.6)*(PI/180.)
	for i in 2:
		var s=".L" if i==0 else ".R"
		v["DEF-thigh"+s]=Vector3.RIGHT*deg_to_rad(pose[6+i*2])
		v["DEF-shin"+s]=Vector3.RIGHT*deg_to_rad(pose[7+i*2])
		v["haut"+s]=direction(pose,10+i*6)
		v["avant"+s]=direction(pose,12+i*6)
		v["lame"+s]=direction(pose,14+i*6)

# Qwen 1,5B sur mobile. Une suite de points de passage tient dans un petit
# contexte. Chaque point dirige la lame, l'appui et le bras de protection.
static func demande(mesures,retour):
	var point={"type":"array","items":{"type":"integer","minimum":-60,"maximum":60},"minItems":4,"maxItems":4}
	var trace={"type":"array","items":point,"minItems":2,"maxItems":3}
	var props={"duree":{"type":"integer","minimum":38,"maximum":56},
		"impact":{"type":"integer","minimum":42,"maximum":58},"avant":trace,"apres":trace}
	var schema={"type":"object","properties":props,"required":props.keys(),"additionalProperties":false}
	var instructions="Tu es Alina. Invente une frappe pour Ahsoka. JSON seul. duree en centièmes, impact en %. Avant puis après la cible au centre, écris 2 ou 3 points par côté. Chaque point donne 4 entiers de -60 à 60 : direction latérale, hauteur, flexion du corps, ouverture de l’autre sabre. Traverse le centre en changeant de signe. Écarte la lame de 35 degrés ou plus."
	var ctx={"compagnon134":"Ahsoka","creation137":true,"temple":mesures,"essai":retour}
	return {"model":"local","stream":false,"temperature":.77,"max_tokens":240,"messages":[{"role":"system","content":instructions},{"role":"user","content":JSON.stringify(ctx)}],"response_format":{"type":"json_object","schema":schema}}

static func compiler(d):
	if not d is Dictionary:return {}
	if valide(d,"frappe"):return normaliser(d)
	if d.size()!=4 or not entier(d.get("duree"),38,56) or not entier(d.get("impact"),42,58):return {}
	var poses=[]
	for cote in ["avant","apres"]:
		var points=d.get(cote)
		if not points is Array or points.size()<2 or points.size()>3:return {}
		var debut=0 if cote=="avant" else d.impact
		var fin=d.impact if cote=="avant" else 100
		for i in points.size():
			var point=points[i]
			if not point is Array or point.size()!=4:return {}
			for angle in point:
				if not entier(angle,-60,60):return {}
			var u=float(i if cote=="avant" else i+1)/points.size()
			poses.append([roundi(lerpf(debut,fin,u)),point])
		if cote=="avant":
			var centre=points.back().duplicate()
			centre[0]=0
			centre[1]=0
			poses.append([int(d.impact),centre])
	# La taille du dessin dépend du modèle. Conserver sa forme, le mettre
	# à l'échelle de la portée du bras et écarter les tracés sans direction.
	var rayon=0.
	for p in poses:rayon=maxf(rayon,Vector2(p[1][0],p[1][1]).length())
	if rayon<5.:return {}
	var frappe={"duree":int(d.duree),"poses":[]}
	for p in poses:
		var point=p[1].duplicate()
		for i in 2:point[i]=roundi(point[i]*clampf(rayon,44.,60.)/rayon)
		frappe.poses.append(corps(p[0],point))
	return frappe if valide(frappe,"frappe") else {}

static func corps(t,point):
	var x=int(point[0])
	var y=int(point[1])
	var flex=int(point[2])
	var garde=int(point[3])
	var pivot=roundi(x*.38)
	var genou=roundi(23.+flex*.22)
	return [t,roundi(pivot*.34),pivot,roundi(8.+flex*.12),roundi(-x*.12),-pivot,
		-roundi(genou*.48)-6,genou,-1,roundi(11.-flex*.1),
		roundi(x*.59)+5,roundi(y*.4)-19,roundi(x*.74)-15,roundi(y*.57)-16,
		x-10,maxi(-55,y),-32-roundi(garde*.25),-52,-18-roundi(x*.3),15,
		-32-roundi(garde*.36),roundi(45.-y*.41)]
