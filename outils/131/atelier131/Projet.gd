extends RefCounted
const Plan=preload("res://atelier128/Plan.gd")
const Programme=preload("res://atelier128/Programme.gd")
const Session=preload("res://atelier128/Partie.gd")
const ACTES={"attendre":0,"approcher":1,"reculer":2,"tirer":3,"suivre":5,"agir":6}
const MESURES=["pv","distance","leader","ennemis","tour","bouclier"]
var actions=[]
var retouches=[]
var liens={}
var largeur=0
var hauteur=0
var sol={}
var reserves={}
var ident=""
var nom=""
var faute=""

func corriger(s):
	if not retouches.has(s):retouches.append(s)

func lire(texte):
	if not texte is String or not Plan.texte(texte,512):return []
	var a=Array(texte.split("|"))
	for i in a.size():
		a[i]=a[i].strip_edges()
		if not a[i]:return []
	return a

func entier(s,bas,haut):
	if not s.is_valid_int() or s.length()>6:
		faute="Entier attendu à la place de "+str(s).left(30)
		return bas
	var n=clampi(int(s),bas,haut)
	if n!=int(s):corriger("Borne dépassée • %s ramené à %d"%[s,n])
	return n

# Chercher l'emplacement libre le plus proche. Préserver les dimensions du dessin.
func placer(x,y,l,h,lieu,solide=true):
	var origine=Vector2i(entier(x,0,largeur-l),entier(y,0,hauteur-h))
	if not solide:return origine
	var meilleur=null
	var distance=INF
	for i in range(largeur-l+1):
		for j in range(hauteur-h+1):
			var ici=Vector2i(i,j)
			if origine.distance_squared_to(ici)>=distance:continue
			var libre=true
			for dx in l:
				for dy in h:
					var v=ici+Vector2i(dx,dy)
					if sol.has(v) or reserves.has(v):
						libre=false
						break
				if not libre:break
			if libre:
				meilleur=ici
				distance=origine.distance_squared_to(ici)
				if distance==0:break
		if distance==0:break
	if meilleur==null:
		faute="Pas d’espace libre pour "+lieu
		return origine
	if meilleur!=origine:corriger("%s déplacé de %s à %s pour éviter un chevauchement"%[lieu,origine,meilleur])
	for dx in l:
		for dy in h:reserves[meilleur+Vector2i(dx,dy)]=true
	return meilleur

func terrain(lignes,id):
	ident=id
	if lignes.size()<5:return "Il faut un monde, un départ, une mission, un but et au moins un objet."
	var m=lire(lignes[0])
	var d=lire(lignes[1])
	var titre=lire(lignes[2])
	var but=lire(lignes[3])
	if m.size()!=4 or m[0]!="monde":return "Commence par monde|nom|largeur|hauteur."
	if d.size()!=3 or d[0]!="depart":return "Départ manquant."
	if titre.size()!=3 or titre[0]!="mission":return "Mission manquante."
	if but.size()!=6 or but[0]!="but" or not but[2] in Plan.OBJECTIFS:return "Objectif incomplet."
	nom=m[1]
	largeur=entier(m[2],7,56)
	hauteur=entier(m[3],7,56)
	var debut=placer(d[1],d[2],1,1,"Départ")
	var cible=placer(but[3],but[4],1,1,"But")
	var nb=entier(but[5],1,9999)
	if but[2] in ["atteindre","escorter"] and nb!=1:
		corriger("Un seul repère pour cet objectif")
		nb=1
	actions=["carte|%s|%s|vide"%[id,nom],"taille|%d|%d"%[largeur,hauteur],"depart|%d|%d"%[debut.x,debut.y],"|".join(titre)]
	var ennemis=0
	for i in range(4,lignes.size()):
		var a=lire(lignes[i])
		if a.size()==8 and a[0]=="decor":
			var l=entier(a[5],1,largeur)
			var h=entier(a[6],1,hauteur)
			var pos=placer(a[3],a[4],l,h,a[1],a[2] in Plan.SOLIDES)
			actions.append("decor|d%d|%s|%s|%d|%d|%d|%d|%s"%[i,a[1],a[2],pos.x,pos.y,l,h,a[7]])
		elif a.size()==6 and a[0]=="ennemi":
			var pos=placer(a[3],a[4],1,1,a[1])
			var n=entier(a[5],1,999)
			ennemis+=n
			actions.append("groupe|e%d|%s|ennemi|%s|%d|%d|%d|0"%[i,a[1],a[2],pos.x,pos.y,n])
		else:return "Objet %d • utilise decor ou ennemi, avec tous ses champs."%i
		if faute:return faute
	if but[2]=="eliminer":
		if not ennemis:return "Objectif impossible • ajoute des ennemis à éliminer."
		if nb>ennemis:
			corriger("Objectif limité au nombre d’adversaires présents")
			nb=ennemis
	actions.append("but|but1|%s|%s|%d|%d|%d"%[but[1],but[2],cible.x,cible.y,nb])
	return faute

func evolution(lignes,p):
	actions=lignes.duplicate()
	if lignes.size()!=1:return ""
	var a=lire(lignes[0])
	if a.size()!=9 or a[0]!="decor" or p.objets.has(a[1]):return ""
	largeur=int(p.largeur)
	hauteur=int(p.hauteur)
	var l=entier(a[6],1,largeur)
	var h=entier(a[7],1,hauteur)
	sol=Plan.terrain(p)
	reserves[Vector2i(p.depart[0],p.depart[1])]=true
	for o in p.objets.values():
		if o.type in ["groupe","but"]:reserves[Plan.pos(o)]=true
	var place=placer(a[4],a[5],l,h,a[2],a[3] in Plan.SOLIDES)
	if faute:return faute
	actions[0]="|".join(a.slice(0,4))+"|%d|%d|%d|%d|%s"%[place.x,place.y,l,h,a[8]]
	return ""

func equipage(lignes,p):
	largeur=int(p.largeur)
	hauteur=int(p.hauteur)
	ident=p.id
	nom=p.nom
	sol=Plan.terrain(p)
	var debut=Vector2i(p.depart[0],p.depart[1])
	var acces=Plan.chemins(p,debut,sol)
	for x in largeur:
		for y in hauteur:
			if not acces.has(Vector2i(x,y)):sol[Vector2i(x,y)]=true
	reserves[debut]=true
	for o in p.objets.values():
		if o.type in ["groupe","but"]:reserves[Plan.pos(o)]=true
	var i=0
	var nombre=0
	while i<lignes.size():
		var a=lire(lignes[i])
		i+=1
		if a.size()!=8 or a[0]!="compagnon" or not a[2] in ["B2","212","carte"]:return "Commence par compagnon|nom|cible|x|y|pv|portee|degats."
		nombre+=1
		var id="ami"+str(nombre)
		var pos=placer(a[3],a[4],1,1,a[1])
		if faute:return faute
		actions.append("groupe|%s|%s|ami|autonome|%d|%d|1|0"%[id,a[1],pos.x,pos.y])
		actions.append("profil|%s|%s|%s|%s"%[id,a[5],a[6],a[7]])
		var regles=[]
		var fin=false
		while i<lignes.size():
			var r=lire(lignes[i])
			i+=1
			if r.size()==2 and r[0]=="sinon" and ACTES.has(r[1]) and regles:
				var code=str(ACTES[r[1]])
				regles.reverse()
				for test in regles:code=test+" "+code+" choix"
				actions.append("conduite|%s|%s"%[id,code])
				if a[2]!="carte":
					if liens.has(a[2]):corriger("Une seule conduite transmise à "+a[2]+". L’autre reste sur la carte.")
					else:liens[a[2]]={"nom":a[1],"regles":regles.duplicate(),"id":id,"sinon":ACTES[r[1]]}
				fin=true
				break
			if r.size()!=5 or r[0]!="si" or not r[1] in MESURES or not r[2] in ["<",">","==","<=",">=","!="] or not ACTES.has(r[4]):return "Condition invalide • indique si, mesure, comparaison, seuil et action."
			var seuil=entier(r[3],0,99999)
			regles.append("%s %d %s %d"%[r[1],seuil,r[2],ACTES[r[4]]])
		if not fin or i>=lignes.size():return "Il manque sinon ou le talent du compagnon."
		var t=lire(lignes[i])
		i+=1
		if t.size()!=4 or t[0]!="talent":return "Chaque compagnon doit écrire un talent."
		actions.append("talent|%s|%s|%s|%s"%[id,t[1],t[2],t[3]])
	if nombre==0:return "Aucun compagnon programmé."
	return faute

static func tester(p,mode="mission"):
	# La copie tactique emploie les mêmes programmes que la vue libre 3D.
	if p.largeur*p.hauteur>8192:return {"erreur":"Réduis le terrain pour le test mobile de cette version."}
	var groupes=0
	for o in p.objets.values():
		if o.type=="groupe":groupes+=o.get("formation",[0]).size()
	if groupes>36:return {"erreur":"Réduis les détachements pour le test mobile."}
	var j=Session.new(p)
	if j.visite:return {"erreur":"Mission incomplète."}
	var bilan={"tours":0,"decisions":0,"talents":0,"blocages":0,"pv":20,"fin":"","pertes":0}
	var programmes={}
	for id in p.objets:
		var obj=p.objets[id]
		if obj.type=="groupe" and obj.camp=="ami" and obj.get("conduite") and obj.get("talent"):programmes[id]=false
	if not programmes:return {"erreur":"Aucun compagnon avec conduite et talent."}
	for i in 12:
		var cible=j.heros.case if mode=="position" else Plan.pos(j.but())
		for u in j.unites:
			if mode!="avance" and u.camp=="ennemi" and j.actif(u) and j.peut_tirer(j.heros,u):
				cible=u.case
				break
		if not j.jouer(cible):
			bilan.blocages+=1
			if not j.jouer(j.heros.case):return {"erreur":"Tour impossible • "+j.info}
		for test in j.essais:
			if not programmes.has(test.get("groupe")):continue
			if test.has("choix"):
				if test.choix<0 or test.choix>6:return {"erreur":"Décision hors de 0 à 6 dans "+test.groupe}
				bilan.decisions+=1
				programmes[test.groupe]=true
			if test.has("talent"):bilan.talents+=1
		bilan.blocages+=j.obstacles.size()
		if j.fin:break
	bilan.tours=j.tour
	bilan.pv=j.heros.pv
	bilan.fin=j.fin
	bilan.pertes=j.pertes
	if not bilan.decisions or not bilan.talents or false in programmes.values():bilan.erreur="Le compagnon n’a pu ni agir ni utiliser son talent. Revois son apparition et sa survie."
	if j.heros.pv<=0 and j.tour<=2:bilan.erreur="Défaite immédiate. Éloigne ou réduis les adversaires."
	return bilan

# Trois politiques fixes, sur deux copies. Le premier essai fait déjà partie
# de la validation de chaque carte. Aucun résultat n'entre dans la mémoire du joueur.
static func comparer(avant,apres,initial,essai):
	var resume={"avant":0,"apres":0,"cas":[],"recul":false}
	for mode in ["mission","position","avance"]:
		var ligne={"mode":mode}
		for cote in ["avant","apres"]:
			var v=initial if cote=="avant" else essai
			if mode!="mission":v=tester(avant if cote=="avant" else apres,mode)
			var gagne=v.get("fin","").begins_with("Mission réussie")
			if gagne:resume[cote]+=1
			ligne[cote]={"gagne":gagne,"pv":v.get("pv",0),"fin":v.get("fin",""),"tours":v.get("tours",0)}
		if (ligne.avant.gagne and not ligne.apres.gagne) or (ligne.avant.pv>0 and ligne.apres.pv<=0):resume.recul=true
		resume.cas.append(ligne)
	return resume
