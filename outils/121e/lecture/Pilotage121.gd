extends RefCounted
# Les cinq estimations du réseau 120 alimentent les sorties de commande.
# Une ligne par option, jamais de nom d'action fourni par la sauvegarde.
# Entrées : biais, vulnérabilité, distance, pression, groupe, risque de
# l'option, exposition au combat. Les poids initiaux sont des réglages de jeu.
const SORTIES = {
	"garde":       ["garde",     .48, .18, .04, .18,-.08,-1.7,-.08],
	"assaut":      ["assaut",    .48,-.35,-.11,-.09, .12,-1.7,-.24],
	"trajet":      ["trajet",    .12,-.02, .10,-.09, .04,-.35,-.08],
	"repli":       ["repli",     .08, .95,-.10, .42,-.07,-.32, .36],
	"veille":      ["veille",    .24, .12, .00, .03, .00,-.25, .06],
	"rex":         ["trajet",    .52, .00, .04, .00, .00,-.35, .00],
	"repos":       ["veille",    .05, .48, .00, .00, .00,-.30, .00],
	"halte":       ["veille",    .10, .00, .00, .00, .00,-.20, .00],
	"intercepter": ["garde",     .10, .30, .00, .25,-.10,-.60, .12],
	"poursuivre":  ["assaut",    .10,-.16, .08,-.10, .12,-.60,-.16],
	"direct":      ["trajet",    .40,-.12, .08,-.08, .00,-.36,-.16],
	"prudent":     ["garde",     .06, .27,-.10, .10, .00,-.32, .20],
	"deborder":    ["assaut",    .11,-.08, .10, .05, .18,-.36, .12],
	"reculer":     ["repli",     .38, .20,-.06, .16, .00,-.40, .12],
	"rallier":     ["trajet",    .34, .18, .08,-.06, .20,-.42,-.07],
	"tenir":       ["garde",     .34, .18,-.07, .16,-.02,-.40, .12],
	"autonomes":   ["garde",     .20, .06, .00, .07,-.02,-.35, .02],
	"concentrer":  ["assaut",    .12,-.06, .00, .02, .10,-.45,-.04],
	"pistolet":    ["assaut",    .23, .18, .83,-.06, .06,-.62,-.13],
	"sabre":       ["garde",     .22,-.06,-.83, .06,-.06,-.62, .13],
	"attaquer":    ["assaut",    .53,-.17, .01, .04, .10,-.55,-.26],
	"parer":       ["garde",     .05, .26,-.04, .26,-.06,-.55, .28],
	"protection":  ["garde",     .33, .07, .03, .05,-.10,-.45, .05],
	"flancs":      ["assaut",    .16,-.16, .05,-.10, .24,-.45,-.12],
	"couverture":  ["repli",     .14, .44,-.06, .25,-.04,-.32, .21],
	"serrer":      ["garde",     .19, .23,-.09, .09,-.07,-.35, .08],
	"espacer":     ["assaut",    .20,-.20, .09, .04, .13,-.35,-.08],
	"renforcer":   ["trajet",    .36, .10, .08, .22,-.14,-.24, .14],
	"preserver":   ["veille",    .02, .03, .03,-.05, .07,-.24,-.06],
	"commando":    ["assaut",    .18,-.10, .06, .05, .04,-.45,-.13],
	"air":         ["assaut",    .24, .06, .20, .18, .00,-.36, .11],
	"medic":       ["garde",     .35, .34, .00, .00, .12,-.40, .08],
	"heavy":       ["garde",     .22, .05,-.12, .14,-.04,-.40, .07],
	"jet":         ["trajet",    .14,-.02, .19, .04, .07,-.30,-.04],
	"shield":      ["repli",     .31, .48,-.03, .16,-.03,-.33, .21],
	"precision":   ["assaut",    .35, .02, .12, .08, .06,-.35,-.03]
}
const DIM := 7
const MAX_AJUSTEMENT := .38
var poids:Dictionary
var risques:Dictionary
var entrees:Dictionary
var derniers:Dictionary
var comptes:Dictionary
var resultats:=0
var comparaisons121e:=0
var influences121e:=0
var dernier_ecart121e:={}


static func valide(d) -> bool:
	if not d is Dictionary or d.size()>SORTIES.size():return false
	for k in d:
		if not SORTIES.has(k) or not d[k] is Array or d[k].size()!=DIM:return false
		for v in d[k]:
			if not (v is float or v is int) or not is_finite(v) or absf(v)>MAX_AJUSTEMENT:return false
	return true

func percevoir(reseau, s:Dictionary, distance:float, danger:bool, degats:float):
	for a in reseau.ACTIONS:
		risques[a]=reseau.risque(s,a)
	var fragilite:=tanh((58.-s.pv)/35.+maxf(0.,42.-s.energie)/29.+minf(degats,24.)/24.)
	var portee:=tanh((distance-4.3)/3.)
	var pression:=tanh((s.ennemis-s.amis*.32)/7.+(.6 if danger else 0.))
	var groupe:=clampf(s.groupe/5.,0.,1.)
	var exposition:float=risques.garde+risques.assaut-1.
	for a in risques:
		entrees[a]=[1.,fragilite,portee,pression,groupe,2.*risques[a]-1.-exposition,exposition]

# Les contrôleurs ne transmettent que les options exécutables et leurs
# indices locaux (ligne de tir, ordre de mission, obstacle, expérience).
func choisir(domaine:String, options:Dictionary) -> String:
	var choix:=""
	var meilleur:=-INF
	var neutre:=-INF
	var sans_risques:=""
	# Même classement des options légales, une fois avec les deux
	# entrées de risque, une fois en les neutralisant. Une seule exécution.
	var comparer:=options.size()>1
	for k in options:
		var w:Array=SORTIES[k]
		var x:Array=entrees[w[0]]
		var ajustement:Array=poids.get(k,[])
		var z:=float(options[k])
		for i in 5:
			z+=x[i]*(w[i+1]+(0. if ajustement.is_empty() else ajustement[i]))
		if comparer and z>neutre:
			neutre=z
			sans_risques=k
		for i in range(5,DIM):
			z+=x[i]*(w[i+1]+(0. if ajustement.is_empty() else ajustement[i]))
		if z>meilleur:
			meilleur=z
			choix=k
	if comparer:
		comparaisons121e+=1
		if sans_risques!=choix:
			influences121e+=1
			dernier_ecart121e={"domaine":domaine,"sans_risques":sans_risques,"avec_risques":choix,"risques":risques.duplicate()}
	derniers[domaine]=choix
	comptes[domaine]=int(comptes.get(domaine,0))+1
	return choix

# Le vecteur de la décision est immuable. Ne jamais apprendre avec les
# observations d'une autre cible, d'un autre poste ou d'une autre image.
func trace(k:String) -> Array:
	return [k,entrees[SORTIES[k][0]]]

func apprendre(essai:Array, succes:bool, intensite:=1.):
	var k:String=essai[0]
	var x:Array=essai[1]
	if not poids.has(k):
		poids[k]=[0.,0.,0.,0.,0.,0.,0.]
	var w:Array=poids[k]
	var z:=0.
	for i in DIM:z+=w[i]*x[i]
	var delta:=(float(succes)-1./(1.+exp(-z)))*.026*intensite
	for i in DIM:
		w[i]=clampf(.998*w[i]+delta*x[i],-MAX_AJUSTEMENT,MAX_AJUSTEMENT)
	resultats+=1

func bilan() -> String:
	var lignes:=PackedStringArray()
	for domaine in derniers:
		lignes.append("%s • %s (%d)"%[domaine,derniers[domaine],comptes[domaine]])
	return "Décisions de la session • %d résultats de commande\n"%resultats+"\n".join(lignes)
