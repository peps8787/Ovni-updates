extends RefCounted
const Programme=preload("res://atelier128/Programme.gd")
const COMMANDES=["talent","etudier","debarquer","modele","matiere","formation","trajet","programme","idee","correction","classer","reprendre","volume"]
const FORMES=["bloc","rond","sphere"]
const HALL="res://play/hall.json"

static func temple(p):
	if not FileAccess.file_exists(HALL):return "Le fichier local play/hall.json manque."
	var source=JSON.parse_string(FileAccess.get_file_as_string(HALL))
	if not source is Array:return "Hall illisible."
	p.largeur=46
	p.hauteur=32
	p.temple={"source":"play/hall.json","sha256":FileAccess.get_sha256(HALL),"lignes":source.size(),"metres":[2,3]}
	# Projection du rez-de-chaussée. Les murs et colonnes deviennent éditables
	# séparément. Fusion des empreintes superposées sur la grille tactique.
	var occ={}
	for i in source.size():
		var a=source[i]
		if not a is Array or a.size()<11 or not a[7] or a[1]-a[4]*.5>1.8 or a[1]+a[4]*.5<.2:continue
		var taille=Vector2i(clampi(roundi(a[3]/2.),1,46),clampi(roundi(a[5]/3.),1,32))
		var x=clampi(roundi(23.+a[0]/2.-taille.x*.5),0,46-taille.x)
		var y=clampi(roundi(20.+a[2]/3.-taille.y*.5),0,32-taille.y)
		for j in taille.y:
			var debut=-1
			for k in taille.x+1:
				var pos=Vector2i(x+k,y+j)
				if k<taille.x and not occ.has(pos):
					occ[pos]=true
					if debut==-1:debut=k
				elif debut>=0:
					p.objets["t%d_%d_%d"%[i,j,debut]]={"type":"decor","nom":"Temple %d"%i,"x":x+debut,"y":y+j,"l":k-debut,"h":1,"forme":"colonne" if a[9] else "mur","couleur":a[6]}
					debut=-1
	return ""

static func modifier(p,a,bib,cartes):
	var k=a[0]
	if {"talent":5,"etudier":3,"debarquer":3,"modele":5,"matiere":3,"formation":3,"trajet":3,"programme":8,"idee":4,"correction":4,"classer":3,"reprendre":6,"volume":6}[k]!=a.size():return "Champs incorrects pour "+k
	var id=a[1]
	if " " in id or id.length()>32:return "Identifiant incorrect."
	var o=p.objets.get(id,{})
	match k:
		"talent":
			if o.get("type")!="groupe" or not a[3].is_valid_int() or a[3].to_int()<0:return "Groupe ou délai incorrect."
			var code=Array(a[4].split(" ",false))
			var erreur=Programme.verifier(code)
			if erreur:return erreur
			o.talent={"nom":a[2],"delai":a[3].to_int(),"programme":code}
		"etudier":
			if not bib or not bib.fiches.has(id) or not a[2].is_valid_int() or a[2].to_int()<1:return "Référence ou ligne absente."
			p.etudes.append([id,a[2].to_int()])
		"debarquer":
			if o.get("type")!="groupe" or p.objets.get(a[2],{}).get("type")!="decor":return "Groupe ou véhicule absent."
			o.transport=a[2]
		"idee":
			p.idees.append({"idee":id,"intention":a[2],"manque":a[3]})
		"correction":
			p.corrections.append({"id":id,"objectif":a[2],"risque":a[3]})
		"classer":
			if not bib or not bib.fiches.has(id):return "Référence de bibliothèque inconnue."
			p.classements[id]=a[2]
		"reprendre":
			if o or not cartes.has(a[2]) or not cartes[a[2]].objets.has(a[3]) or not a[4].is_valid_int() or not a[5].is_valid_int():return "Objet source absent, coordonnées invalides ou identifiant occupé."
			var copie=cartes[a[2]].objets[a[3]].duplicate(true)
			copie.x=a[4].to_int()
			copie.y=a[5].to_int()
			p.objets[id]=copie
			if copie.type=="but":p.ordre.append(id)
		"programme":
			if (o and o.type!="regle") or not a[3].is_valid_int() or not a[4].is_valid_int() or not a[6].is_valid_int():return "Programme • position, type ou délai invalide."
			var code=Array(a[7].split(" ",false))
			var erreur=Programme.verifier(code)
			if erreur:return erreur
			p.objets[id]={"type":"regle","nom":a[2],"x":a[3].to_int(),"y":a[4].to_int(),"quand":a[5],"delai":a[6].to_int(),"programme":code,"effets":[],"rayon":0,"force":1}
		"formation","trajet":
			if o.get("type")!="groupe":return "Groupe absent."
			var points=[]
			for couple in a[2].split("/"):
				var v=couple.split(",")
				if v.size()!=2 or not v[0].is_valid_int() or not v[1].is_valid_int():return "Paires x,y attendues."
				points.append([v[0].to_int(),v[1].to_int()])
			o[k]=points
		"volume":
			if o.get("type")!="decor" or not a[2] in FORMES:return "Décor ou forme de volume inconnu."
			for i in [3,4,5]:
				if not a[i].is_valid_float() or not is_finite(a[i].to_float()) or absf(a[i].to_float())>360:return "Dimension invalide."
			if a[3].to_float()<=0:return "Hauteur positive attendue."
			o.volume=[a[2],a[3].to_float(),a[4].to_float(),a[5].to_float()]
		"modele","matiere":
			if not o.get("type") in ["decor","groupe"]:return "Décor ou groupe absent."
			if a[2]=="aucun":
				o.erase(k)
				return ""
			if not bib or not bib.fiches.has(a[2]):return "Référence de bibliothèque inconnue."
			var f=bib.fiches[a[2]]
			if k=="modele":
				if f.type!="modèle" or not a[3].is_valid_int():return "Modèle ou rotation invalide."
				if a[4]!="auto" and a[4]!="fixe" and not f.animations.any(func(anim):return anim[0]==a[4]):return "Animation absente de "+f.nom
				o.angle=a[3].to_int()%360
				o.animation=a[4]
			elif f.type not in ["texture","matériau"]:return "Texture ou matériau attendu."
			o[k]=a[2]
	p.diff.append(" • ".join(a))
	return ""

static func ressources(p):
	var resultat=[]
	for etude in p.get("etudes",[]):
		if not etude[0] in resultat:resultat.append(etude[0])
	for o in p.objets.values():
		for k in ["modele","matiere"]:
			if o.has(k) and not o[k] in resultat:resultat.append(o[k])
	return resultat
