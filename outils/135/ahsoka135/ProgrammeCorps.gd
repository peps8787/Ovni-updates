extends RefCounted
## Générateur local d'Alina. Une instruction additionne un entree pondéré
## à une rotation, une translation, ou une cible de cinématique inverse.
var lignes=[]
var trajet={}
var hasard=RandomNumberGenerator.new()
var cle=0
var ton=0.
var style=0


func ligne(canal,entree,v):
	lignes.append([canal,entree,v.snapped(Vector3.ONE*.0001)])

func choix(a,b):
	return hasard.randf_range(a,b)

func ecrire(graine):
	cle=graine
	hasard.seed=graine
	lignes.clear()
	ton=choix(.43,.75)
	style=hasard.randi_range(0,2)
	trajet={"formation":choix(1.38,1.92),"retrait":choix(.12,.48),"angle":choix(.24,.54),
		"detour":choix(.83,1.26),"contour":choix(1.1,1.78),"arret":choix(.93,1.18),"retour":choix(5.4,6.6)}
	ligne("bassin","pas",Vector3.UP*choix(.04,.10))
	ligne("buste","pas",Vector3(0,choix(-.22,-.13),choix(-.06,-.02)))
	ligne("buste","souffle",Vector3.RIGHT*choix(.008,.015))
	ligne("buste","course",Vector3.RIGHT*choix(.035,.078))
	ligne("buste","frappe",Vector3.RIGHT*choix(.06,.13))
	ligne("buste","pivot",Vector3.UP*choix(.39,.65))
	ligne("tete","pivot",Vector3.UP*choix(-.51,-.36))
	ligne("tete","pas",Vector3(0,choix(.08,.14),.025))
	ligne("tete","course",Vector3.RIGHT*choix(-.08,-.04))
	if hasard.randf()>.17:ligne("tete","veille",Vector3.UP*choix(.02,.07))
	ligne("CTRL_Hair.001","course",Vector3.RIGHT*choix(.09,.16))
	ligne("CTRL_Hair.001","pivot",Vector3.UP*choix(.05,.16))
	var abaisse=choix(.37,.52)
	var ouverture=choix(.52,.78)
	var angle=choix(1.35,1.95)
	var diagonale=choix(.65,1.08) if style==0 else (choix(-.85,-.45) if style==1 else choix(-.14,.14))
	var amplitude=choix(.72,.86)
	var pas_armure=choix(.4,.6)
	var prise=choix(.965,1.028)
	for s in [".L",".R"]:
		var k=1. if s==".L" else -1.
		ligne("DEF-thigh"+s,"foulee",Vector3.RIGHT*(-k*amplitude))
		ligne("DEF-thigh"+s,"flex"+s,Vector3.LEFT*abaisse)
		ligne("DEF-thigh"+s,"garde",Vector3(.058*k,0,.06*k))
		ligne("DEF-thigh"+s,"frappe",Vector3(.052*k,0,0))
		ligne("DEF-thigh"+s,"fixe",Vector3(0,0,-.06*k))
		ligne("DEF-shin"+s,"flex"+s,Vector3.RIGHT)
		ligne("CTRL_Skirt_Def"+s,"leve"+s,Vector3.LEFT*choix(.37,.54))
		ligne("CTRL?skirtPouch"+s,"foulee",Vector3.LEFT*k*pas_armure)
		ligne("CTRL_FRNT_Hair"+s+".002","pas",Vector3.LEFT*k*choix(.035,.062))
		if hasard.randf()>.2:ligne("CTRL_FRNT_Hair"+s+".002","frappe",Vector3.LEFT*choix(.07,.12))
		ligne("haut"+s,"fixe",Vector3(k*choix(.4,.5),-.88,.03))
		ligne("haut"+s,"pas",Vector3(0,0,-k*choix(.26,.41)))
		ligne("haut"+s,"garde",Vector3(0,0,choix(.24,.38)))
		ligne("avant"+s,"fixe",Vector3(k*choix(.16,.29),-.5,.93))
		ligne("avant"+s,"pas",Vector3.DOWN*k*choix(.15,.26))
		ligne("avant"+s,"garde",Vector3.UP*choix(.62,.74))
		ligne("lame"+s,"fixe",Vector3(k*.94,-.49+.15*k,.51))
		ligne("lame"+s,"garde",Vector3(k*(ouverture-.94),1.35-.15*k,-.05))
		ligne("attaque"+s,"fixe",Vector3(k*.07,choix(-.46,-.29),1.))
		ligne("attaque"+s,"arc",Vector3.RIGHT*k*choix(.78,1.13))
		ligne("coupe"+s,"fixe",Vector3(k*choix(-.43,-.23),choix(-.41,-.22),1.))
		ligne("coupe"+s,"arc",Vector3(k*choix(1.05,1.42),diagonale*.57,0))
		ligne("pointe"+s,"fixe",Vector3(k*choix(-.32,-.18),choix(-.06,.07),1.))
		ligne("pointe"+s,"arc",Vector3(k*angle,diagonale,0))
		ligne("pointe"+s,"hauteur",Vector3.UP*choix(.85,1.15))
		for levre in ["DEF-lip.T","DEF-lip.B"]:
			var n=levre+s+".001"
			ligne("p:"+n,"sourire",Vector3(.022*k,.048,-.008)*ton)
			ligne(n,"sourire",Vector3.BACK*k*.29*ton)
		ligne("p:DEF-cheek.B"+s,"sourire",Vector3(.004*k,.023,0.)*ton)
		ligne("p:DEF-cheek.T"+s,"sourire",Vector3(.005*k,.012,0.)*ton)
		for doigt in ["index","middle","ring","pinky"]:
			for j in 3:ligne("DEF-f_"+doigt+".0"+str(j+1)+s,"fixe",Vector3.BACK*(-k*[1.21,1.32,.81][j]*prise))
		for j in 3:ligne("DEF-thumb.0"+str(j+1)+s,"fixe",[Vector3.RIGHT*.63,Vector3.BACK*k*.74,Vector3.BACK*k*.48][j])
	trajet.salut=choix(1.75,2.4)
	return self

func calcul(signaux):
	var sorties={}
	for l in lignes:
		sorties[l[0]]=sorties.get(l[0],Vector3.ZERO)+l[2]*signaux[l[1]]
	return sorties

func source():
	var t=["ALINA   /   Mouvement %d"%cle,"Trajectoire"]
	for n in trajet:t.append("  %s  %.3f"%[n,trajet[n]])
	t.append("Gestes • rotations en radians, p: position")
	for l in lignes:t.append("%s  +=  %s × %s"%[l[0],l[1],l[2]])
	return "\n".join(t)
