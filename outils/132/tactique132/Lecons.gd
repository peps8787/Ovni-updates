extends RefCounted
# Les bilans ne donnent pas l'action qui a gagné ou perdu le combat.
# Les impacts confirmés donnent un indice de répétition, les paires du réseau
# donnent le dénominateur des essais. Ne pas additionner ces deux sources.
const ZONES=["parvis","marches","hall"]
const ACTIONS=["garde","assaut"]
var bilans=0
var victoires=0
var incidents=0
var avec_impact=0
var repetitions={}
var mesures={}
var couples=0

static func contexte(zone,pv,groupe):
	return "%s/%d/%d"%[zone,0 if pv<60 else (1 if pv<80 else 2),int(groupe>0)]

func analyser(h):
	for id in h.ids:
		var partie=h.parties[id]
		bilans+=1
		victoires+=int(partie.bilan.victoire)
		var vus={}
		for e in partie.faits:
			if e.type!="attaque" or e.get("action")!="assaut" or e.zone not in ZONES:continue
			if not e.has_all(["pv","groupe"]) or e.pv<0 or e.groupe<0 or e.groupe>5:continue
			var d=e.get("details",{})
			if not d.has_all(["avant","depuis_ms"]) or d.avant>100 or d.avant<=e.pv or d.depuis_ms<0 or d.depuis_ms>2000:continue
			incidents+=1
			var cle=contexte(e.zone,d.avant,e.groupe)
			if vus.has(cle):continue
			vus[cle]=true
			repetitions[cle]=repetitions.get(cle,0)+1
		if vus:avec_impact+=1

func etudier(memoire):
	mesures.clear()
	couples=0
	for ligne in memoire:
		var x=ligne[0]
		var action=0 if x[0]==1 else (1 if x[1]==1 else -1)
		if action<0:continue
		var zone=-1
		for i in 3:
			if x[5+i]==1:zone=i
		if zone<0:continue
		var cle=contexte(ZONES[zone],roundi(x[9]*100),x[12])
		if not mesures.has(cle):mesures[cle]=[[0,0],[0,0]]
		mesures[cle][action][int(ligne[1])]+=1
		couples+=1

# Avantage de la garde sur l'assaut. Lissage par deux succès et deux échecs.
# Un problème d'assaut récurrent pèse davantage si le bilan global est mauvais.
# Si la garde est elle-même en échec, aucune prime de précaution ne la favorise.
func avantage(cle):
	var m=mesures.get(cle)
	if not m:return 0.
	var g=m[0]
	var a=m[1]
	var ng=g[0]+g[1]
	var na=a[0]+a[1]
	var rep=int(repetitions.get(cle,0))
	if na<8 and ng<8:return 0.
	var ecart=log((a[1]+2.)/(a[0]+2.))-log((g[1]+2.)/(g[0]+2.))
	if rep>=3 and a[1]>a[0] and g[1]<=g[0]:
		var fragilite=(bilans-victoires+1.)/(bilans+2.)
		ecart+=.5*fragilite*rep/(rep+6.)
	if ng<3 and rep<3:return 0.
	if na<3 and ecart>0:return 0.
	return clampf(ecart,-1.,1.)

func bilan():
	return {"bilans":bilans,"victoires":victoires,"impacts":incidents,"combats_avec_impact":avec_impact,
		"resultats_recents":couples,"situations":mesures.size()}
