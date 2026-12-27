extends RefCounted

# Vocabulaire fermé. Les mots du joueur ne deviennent jamais un script ni un chemin.
const COULEURS = {
	"bleu":"3375dd", "bleue":"3375dd", "vert":"22956e", "verte":"22956e",
	"turquoise":"17bdc1", "orange":"f37829", "jaune":"edbd39", "or":"e6aa49",
	"dore":"e6aa49", "doree":"e6aa49", "rouge":"c83044", "rose":"de6287",
	"violet":"8759d9", "violette":"8759d9", "mauve":"a26bd7",
	"noir":"253147", "noire":"253147", "blanc":"e9eef5", "blanche":"e9eef5"
}
const NOMBRES = ["zero","une","deux","trois","quatre","cinq","six","sept","huit","neuf","dix"]
const ROLES = {
	"Reine":["reine","roi","princesse","couronne"],
	"Mage":["mage","magicien","magicienne","sorcier","sorciere"],
	"Chevalier":["chevalier","guerrier","guerriere","paladin","soldat"],
	"Eclaireur":["robot","eclaireur","eclaireuse","androide","pilote","avatar","personnage","perso"]
}
const AIDE = "Studio hors ligne • Joins un PNG ou un JPEG, puis écris « Prends exemple sur cette image, style BD » ou « Anime cette image 5 secondes avec de la neige ». Sans référence, essaie « Crée une image de montagnes au coucher du soleil » ou « Modélise une reine violette avec une épée ». Je peux aussi filmer ce personnage."
const REFERENCE = "Choisis une référence avec « Joindre image » puis renvoie ta demande. Je peux aussi utiliser la dernière image que j’ai créée ici."

func contient(t:String, mots:Array) -> bool:
	for mot in mots:
		if (" "+t+" ").contains(" "+mot+" "):
			return true
	return false

func secondes(t:String, brut:String) -> int:
	# La durée est indépendante des mentions « 3D », « 720p », etc.
	var fraction := RegEx.new()
	fraction.compile("[0-9][.,][0-9]+ *s")
	if fraction.search(brut.to_lower()):return -1
	var negatif:=RegEx.new()
	negatif.compile("[-−] *[0-9]+ *s")
	if negatif.search(brut.to_lower()):return -1
	var duree := RegEx.new()
	duree.compile("\\b([0-9]+|un|"+"|".join(NOMBRES)+") *(s|sec|secs|seconde|secondes)\\b")
	var durees := duree.search_all(t)
	if durees.size()>1 or contient(t,["minute","minutes","min","heure","heures","ms"]):return -1
	if durees.is_empty():
		return -1 if contient(t,["secondes","seconde","sec"]) else 5
	var n:String = durees[0].get_string(1)
	if n == "un":return 1
	return n.to_int() if n.is_valid_int() else NOMBRES.find(n)

func analyser(t:String, brut:String, joint:bool, image:bool, dernier:Dictionary) -> Dictionary:
	if t in ["studio","aide studio","aide creation","que peux tu creer"]:
		return {"message":AIDE}
	var film := contient(t,["video","film","clip","anime","animer","animation","filme","filmer","mp4","avi"])
	var dessin := contient(t,["image","photo","dessin","illustration","portrait","affiche","fond d ecran","png","paysage","dessine"])
	var modele := contient(t,["modelise","modeliser","modelisation","modele 3d","tscn","sculpte"])
	var suite := contient(t,["la meme","le meme","refais","recommence","variante","ajoute","retire","enleve","recommence la","transforme la","anime la","filme la","filme le","rends la","rends le","ce personnage","ce modele","cette reine","ma reine","ce chevalier","ce mage","ce robot","cette guerriere"])
	var action := contient(t,["cree","crees","creer","genere","generes","generer","fabrique","fabriquer","fais","fais moi","faire","dessine","dessiner","produis","realise","realiser","inspire","inspire toi","prends exemple","prend exemple","transforme","utilise","concocte","concois","je veux","je voudrais","anime","animer","filme","filmer","imagine","illustre","construis"])
	if contient(t,["comment","pourquoi","explique","ne cree pas","ne genere pas","ne fais pas","ne modelise pas","sans creer","c est quoi","apprends","decris","analyse","ne veux pas","j ai une question"]):
		return {}
	if not (action or modele or suite or t.begins_with("video ") or t.begins_with("image ")):
		return {}
	var muse:=contient(t,["imperatrice","femme","muse","mannequin","bustier","corset","lingerie","robe","pin up","sexy","sensuelle","seduisante","hot","glamour","coquine"]) and not contient(t,["robot","mecanique","paysage","montagne","decor"])
	if muse and contient(t,["mineure","mineur","ado","adolescente","enfant","fillette","petite fille","lyceenne","ecoliere","jeune fille"]):
		return {"message":"Le studio Couture propose uniquement des personnages adultes."}
	var role := ""
	for nom in ROLES:
		if contient(t,ROLES[nom]):
			role = nom
			break
	if muse:role="Muse"
	if not film and not modele and not dessin and contient(t,["cinematique","travelling"]):return {}
	if not (film or dessin or modele or role!="" or (suite and not dernier.is_empty())):return {}
	if contient(t,["alina","grace","iska"]) and (modele or not joint):
		return {"message":"Je peux styliser ou filmer une image que tu joins. Je ne sais pas reconstruire ce personnage en 3D."}
	if contient(t,["mp4","gif","audio","musique","parole","parler","chante","danse","court","marche","saute","vole","photorealiste"]):
		return {"message":"Le studio crée des PNG, des vidéos AVI muettes avec caméra et effets, ou des personnages mécaniques en 3D au repos. Cette demande dépasse ces outils. "+AIDE}
	var reprendre := suite and not dernier.is_empty()
	var type := "video" if film else "modele" if modele else "image" if dessin else "modele" if role!="" else str(dernier.get("type","image"))
	var derniere := contient(t,["derniere image","image generee","image que tu","ton image","ton dessin","ton illustration","dernier png","anime la","transforme la"])
	var exige := contient(t,["cette image","cet exemple","cette photo","ce dessin","image jointe","photo jointe","image d origine","la photo que","l image que je","une photo de reference","reference","prends exemple","prend exemple","inspire","mon image","ma photo","ce portrait","avec l image","a partir de l image","telle image"])
	if contient(t,["anime la","transforme la"]) and not image and joint:
		derniere=false
		exige=true
	var source := "jointe" if joint else ""
	if derniere or (exige and not joint and image):source = "derniere"
	if contient(t,["sans image","sans reference","sans photo","sans modele"]):
		source = ""
	elif (source=="derniere" and not image) or (exige and source==""):
		return {"message":REFERENCE,"manque":true}
	if reprendre and role=="" and not derniere and not exige:role=dernier.role
	if reprendre and contient(t,["ce personnage","ce modele"]) and dernier.role!="":role=dernier.role
	if type=="modele" and role=="":
		return {"message":"Quel prototype mécanique veux-tu modéliser ? Choisis une reine, un mage, un chevalier ou un éclaireur."}
	var duree := secondes(t,brut) if film else 0
	if film and (duree<1 or duree>10):
		return {"message":"Indique une seule durée entière de 1 à 10 secondes. Exemple « Génère une vidéo de 5 secondes avec cette image »."}
	if not film and type=="video":duree=dernier.duree
	var nuit := contient(t,["nuit","nocturne","lune","etoiles","etoile","espace","galaxie"])
	var soleil := contient(t,["soleil","aube","crepuscule","coucher","aurore","desert","jour"])
	var atelier := contient(t,["scene de l atelier","scene selectionnee","cette scene","ce palais","cette carte","cette piece","ce temple"])
	var decor := atelier or nuit or soleil or contient(t,["lac","montagne","montagnes","montagneux","ciel","paysage","ville","cite","foret","arbres","sapins","neige","pluie"])
	if role=="" and source=="" and not decor and not reprendre and not t in ["cree une image","genere une image","cree une video","genere une video"]:
		return {"message":"Je peux composer un paysage, une cité, une forêt ou un personnage mécanique. Pour un autre sujet, joins une image à styliser ou à filmer."}
	var p := dernier.duplicate() if reprendre else {
		"couleur":"","cape":false,"epee":false,"baton":false,"nuit":false,"ville":false,"foret":false,
		"effet":"lueurs","style":"bd","cadre":"auto","direction":0,"zoom":1
	}
	p.erase("taille_scene")
	p.merge({"atelier":atelier,"type":type,"role":role,"source":source,"duree":duree,"seed":t.hash()%10000},true)
	if role=="Muse":
		p.tenue=p.get("tenue","Bustier")
		if contient(t,["robe","fendue"]):p.tenue="Robe"
		if contient(t,["lingerie","dessous","sous vetements"]):p.tenue="Lingerie"
		if contient(t,["corset","bustier","mini jupe"]):p.tenue="Bustier"
		p.diademe=contient(t,["imperatrice","reine","couronne","diademe"]) or p.get("diademe",false)
		if contient(t,["sans couronne","sans diademe"]):p.diademe=false
		p.blonde=contient(t,["blonde","blonds"]) or p.get("blonde",false)
		if contient(t,["brune","cheveux noirs"]):p.blonde=false
		if p.couleur=="":p.couleur="a41b4e"
	for mot in t.split(" "):
		if COULEURS.has(mot):p.couleur=COULEURS[mot]
	if role!="" and (not reprendre or role!=dernier.role):
		p.cape=role in ["Reine","Chevalier","Mage"]
		p.epee=role=="Chevalier"
		p.baton=role=="Mage"
	for accessoire in ["cape","epee","baton"]:
		if contient(t,[accessoire]):
			p[accessoire]=not contient(t,["sans "+accessoire,"sans l "+accessoire,"sans la "+accessoire,"retire la "+accessoire,"enleve l "+accessoire,"retire l "+accessoire,"retire le "+accessoire,"enleve la "+accessoire])
	if nuit or soleil:p.nuit=nuit
	if contient(t,["ville","cite"]):p.ville=true
	if contient(t,["foret","sapins","arbres"]):p.foret=true
	if contient(t,["neige","flocons"]):p.effet="neige"
	if contient(t,["pluie","pleut"]):p.effet="pluie"
	if contient(t,["sans effet","sans effets","sans particules","sans neige","sans pluie"]):p.effet=""
	if contient(t,["crayon","croquis","noir et blanc","esquisse"]):p.style="crayon"
	elif contient(t,["pixel","pixels","pixel art"]):p.style="pixel"
	elif contient(t,["bd","bande dessinee","dessin","comic","illustration"]):p.style="bd"
	elif type=="video" and (not reprendre or derniere):p.style="photo"
	if contient(t,["vertical","verticale","format portrait"]):p.cadre="vertical"
	elif contient(t,["horizontal","horizontale","format paysage"]):p.cadre="horizontal"
	elif contient(t,["carree","carre"]):p.cadre="carre"
	if contient(t,["gauche"]):p.direction=-1
	if contient(t,["droite"]):p.direction=1
	if contient(t,["dezoom","dezoome","recule","arriere"]):p.zoom=-1
	if contient(t,["fixe","sans zoom"]):p.zoom=0
	if source!="" and (contient(t,["palette","couleurs de","inspire toi des couleurs"]) or (type=="image" and decor and contient(t,["prends exemple","inspire toi","inspire de"]))):
		p.style="palette"
	return p

# Prévalider les deux sorties avant d'écrire. Seule une vidéo peut suivre le
# premier résultat. Aucun ordre de jeu, appel réseau ou code dans la suite.
func preparer(t:String, brut:String, joint:bool, image:bool, dernier:Dictionary) -> Dictionary:
	var morceaux:=t.split(" puis ",false)
	if morceaux.size()<2:return analyser(t,brut,joint,image,dernier)
	var premier:=analyser(morceaux[0],brut,joint,image,dernier)
	if premier.is_empty() or premier.has("message"):return premier
	var erreur:={"message":"Essaie « Crée une image de forêt puis anime-la 5 secondes » ou « Modélise une reine puis filme-la 5 secondes »."}
	if morceaux.size()!=2 or premier.type=="video":return erreur
	var fin:=morceaux[1]
	if premier.type=="modele":
		fin=fin.replace("anime la","filme la")
		fin+=" ce personnage"
	else:
		fin+=" derniere image"
	var suite:=analyser(fin,brut,joint,true,premier)
	if suite.has("message"):return suite
	if suite.get("type","")!="video" or suite.atelier:return erreur
	if premier.type=="image":
		suite.style="photo"
		suite.source="derniere"
		suite.role=""
		suite.cadre=premier.cadre
		suite.couleur=""
	else:
		suite.role=premier.role
		suite.source=""
	premier.suite=suite
	return premier
