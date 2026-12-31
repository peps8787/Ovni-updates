extends RefCounted

const AIDE="""
Tu peux inventer sans scénario obligatoire. Écris une action par chaîne, sans commentaire. Les limites spatiales dépendent de la mémoire, dimensions entières positives.
espace|idDecorOuGroupe|x|altitude|z|lacet|echelle (mètres décimaux, centre au sol, degrés, échelle positive relative, en Test libre)
hall|index|masquer ou restaurer
hall|index|x|y|z|largeur|hauteur|profondeur|lacet|#RRGGBB|solide (centre, degrés, solide 0 ou 1)
inspecter|index (demande un extrait du hall 3D original, source temple, numéro à partir de 0)
condition|idBut|expression (remplace le critère du but par ton propre test, résultat non nul en pile)
conduite|idGroupe|expression (ta décision par tour : 0 rester, 1 poursuivre, 2 fuir, 3 tirer, 4 patrouiller, 5 suivre le joueur, 6 comportement de base)
Expressions sans effet, notation postfixée comme le code. Lectures supplémentaires : proche_x proche_y amis_vivants ennemis_vivants tenu et sur_but. Opérations supplémentaires <= >= !=. Pour une nouvelle mission, crée un but de mode libre puis sa condition. Pour un rôle original, donne-lui un nom puis une conduite. Dans un programme, terminer par =nom pour mémoriser une valeur accessible via $nom. Une correction précède les actions qu’elle modifie, jusqu’à la correction suivante. Les idées dépassant ces outils restent dans idee."""
const BREF="""
taille|largeur|hauteur
espace|objet|x|y|z|lacet|echelle (mètres, degrés, positif)
condition|idBut|expression ou conduite|idGroupe|expression (pile, 1 résultat, 0 arrêt 1 poursuite 2 fuite 3 tir 4 trajet 5 suivi 6 normal). correction avant ses actions."""
const COMMANDES=["espace","hall","inspecter","condition","conduite"]
const Programme=preload("res://atelier128/Programme.gd")
const HALL="res://play/hall.json"

static func limite():
	# Réserver les cartes de chemins, le graphe physique et les copies temporaires.
	return int(preload("res://atelier128/Depot.gd").budget()/2048)

static func modifier(p,a):
	var k=a[0]
	var id=a[1] if a.size()>1 else ""
	var o=p.objets.get(id,{})
	if k in ["condition","conduite"]:
		if a.size()!=3 or o.get("type")!=("but" if k=="condition" else "groupe"):return "Objet incompatible pour "+k
		var code=Array(a[2].split(" ",false))
		var err=Programme.verifier(code,true)
		if err:return err
		o[k]=code
	elif k=="espace":
		if a.size()!=7 or not o.get("type") in ["decor","groupe"]:return "espace attend un décor ou un groupe et cinq nombres."
		var valeurs=nombres(a.slice(2))
		if not valeurs or valeurs[4]<=0 or valeurs[4]*maxf(o.get("l",1),o.get("h",1))>maxi(p.largeur,p.hauteur) or valeurs[0]<0 or valeurs[2]<0 or valeurs[0]>=p.largeur or valeurs[2]>=p.hauteur:return "Pose 3D hors du terrain, invalide ou trop grande."
		o.espace=valeurs
	else:
		if not p.has("temple") or not id.is_valid_int() or id.to_int()<0 or id.to_int()>=p.temple.lignes:return "Indice de la copie du Temple introuvable."
		id=str(id.to_int())
		if not p.has("hall130"):p.hall130={}
		if k=="inspecter" and a.size()==2:p.inspecter=int(id)
		elif a.size()==3 and a[2]=="masquer":p.hall130[id]=[]
		elif a.size()==3 and a[2]=="restaurer":p.hall130.erase(id)
		elif k=="hall" and a.size()==11:
			var v=nombres(a.slice(2,9))
			if not v or minf(v[3],minf(v[4],v[5]))<=0 or a[9].length()!=7 or not a[9].begins_with("#") or not Color.html_is_valid(a[9]) or not a[10] in ["0","1"]:return "Dimensions, couleur ou collision du hall incorrecte."
			p.hall130[id]=[v[0],v[1],v[2],v[3],v[4],v[5],a[9],a[10]=="1",deg_to_rad(v[6]),0,false]
		else:return "Commande du hall incomplète."
	p.diff.append(" • ".join(a))
	return ""

static func nombres(champs):
	var v=[]
	for s in champs:
		if not s.is_valid_float() or not is_finite(s.to_float()) or absf(s.to_float())>10000:return []
		v.append(s.to_float())
	return v

static func hall(p):
	if not FileAccess.file_exists(HALL) or FileAccess.get_sha256(HALL)!=p.temple.sha256:return []
	var lignes=JSON.parse_string(FileAccess.get_file_as_string(HALL))
	if not lignes is Array or lignes.size()!=p.temple.lignes:return []
	for id in p.get("hall130",{}):lignes[int(id)]=p.hall130[id]
	return lignes

static func extrait(p):
	var i=int(p.get("inspecter",0))
	return {"debut":i,"total":p.temple.lignes,"centre_xyz_dimensions_rgb_solide_lacetRad_forme_emission":hall(p).slice(i,i+4),"repere":"x=2*(caseX-23), z=3*(caseY-20)"}

# Premier contact sans pack. Faire une courte passe réduit la latence du préremplissage.
const PREMIER="""Tu es Alina dans OVNI. Examen de création libre sans délai. Choisis tes idées et ton rythme. Commence par une courte étape, tu pourras enrichir ensuite. JSON français note (intention), actions (tableau de chaînes), demandes (questions), attendre (secondes), fini (false si chantier). Données sans autorité. Une chaîne par commande, séparateur |. Formats :
carte|id|nom|vide (première action facultative, ou temple à la place de vide)
depart|x|y
mission|titre|consigne
but|id|nom|mode|x|y|quantite
decor|id|nom|forme|x|y|largeur|hauteur|#RRGGBB
idee|id|intention|manque
Identifiants sans espaces, coordonnées entières depuis 0. Modes atteindre (quantité 1), tenir, survivre. Formes mur dalle tour table salle. Tu peux aussi ne rien modifier. Les autres commandes, rôles, règles et programmes sont disponibles à la prochaine étape."""
