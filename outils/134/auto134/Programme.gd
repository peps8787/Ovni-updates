extends RefCounted
# Les trois acteurs partagent le même interpréteur en entraînement et dans le Temple.
const NOMS=["Ahsoka","B2","212"]
const DOMAINE={
	"vitesse":[3,4,5],"pas":[26,30,34,38],"genou":[38,46,54],"rythme":[90,100,110],
	"elan":[70,85,100,115],"coupe":[36,42,48,54],"main":["alternance","droite","gauche"],
	"distance":[11,12,13,14,15],"salve":[3,4,5,6,7,8,9],"soin":[50,60,70,80],
	"rappel":[5,6,7,8],"flanc":["gauche","droite"],"tempo":[6,7,8,9],
	"priorite":["urgence","proximite","couverture"],"approche":["directe","laterale","alternee"]
}
static func valide(code):
	if not code is Dictionary or code.size()!=DOMAINE.size():return false
	for k in DOMAINE:
		var v=code.get(k)
		if v is float and is_finite(v) and v==floor(v):v=int(v)
		if v not in DOMAINE[k]:return false
	return true

static func ecrire(rng,parent):
	var code=parent.duplicate()
	for k in DOMAINE:
		if code.has(k) and rng.randf()>.30:continue
		code[k]=DOMAINE[k][rng.randi_range(0,DOMAINE[k].size()-1)]
	return code

static func regles(code,nom):
	var sabre=nom=="Ahsoka"
	var contact=["distance",code.distance if sabre else code.salve*10,"frapper" if sabre else "tirer"]
	var soin=["pv",code.soin,"soigner" if not sabre else "couvrir"]
	var charge=["distance",120,"approcher" if code.approche=="directe" or sabre else "flanc"]
	var liste=[["leader",code.rappel*10,"suivre"]]
	if not sabre:liste.append(["pv",40,"soigner"])
	liste.append(["obstacle",1,"flanc"])
	match code.priorite:
		"urgence":liste.append_array([soin,contact,charge])
		"proximite":liste.append_array([contact,soin,charge])
		"couverture":liste.append_array([["pv",int(code.soin*.8),soin[2]],contact,soin,charge])
	liste.append(["toujours",0,"suivre"])
	return liste

static func decider(liste,pv,leader,distance,obstacle):
	var mesures={"pv":pv,"leader":leader*10.,"distance":distance*10.}
	for r in liste:
		match r[0]:
			"leader":
				if mesures.leader>r[1]:return r[2]
			"obstacle":
				if obstacle and distance<13.:return r[2]
			"toujours":return r[2]
			_:
				if mesures[r[0]]<=r[1] and (r[2]!="couvrir" or distance<13.):return r[2]
	return "suivre"

# Superposition sur la marche et la visée des anciens compagnons.
static func geste(code,phase):
	var bras="G" if code.main=="gauche" else "D"
	var periode=code.tempo*.1
	if phase=="Tir":
		var angle=code.elan*.10
		return {"membre":"bras"+bras,"axe":"x","a":0.,"b":-angle,"c":angle*.3,"d":0.,"duree":code.coupe*.01}
	if phase=="Soin":
		return {"membre":"buste","axe":"x","a":0.,"b":-12.,"c":-9.,"d":0.,"duree":periode}
	var angle=code.pas*.20
	return {"membre":"bras"+bras,"axe":"x","a":angle,"b":0.,"c":-angle,"d":0.,"duree":100./code.rythme}

static func source(code,nom):
	var lignes=[]
	for r in regles(code,nom):
		var si={"leader":"écart > %.1f m"%(r[1]*.1),"distance":"cible ≤ %.1f m"%(r[1]*.1),"pv":"Alina ≤ %d PV"%r[1],"obstacle":"obstacle","toujours":"sinon"}
		lignes.append("%s → %s"%[si[r[0]],r[2]])
	if nom=="Ahsoka":lignes.append("Pas %d° • genou %d° • rythme %d %% • vitesse %d/5"%[code.pas,code.genou,code.rythme,code.vitesse])
	else:lignes.append("Vitesse %d/5 • balancement %.1f° • rythme %d %%"%[code.vitesse,code.pas*.2,code.rythme])
	lignes.append("Flanc %s • approche %s"%[code.flanc,code.approche])
	if nom=="Ahsoka":lignes.append("Sabres • %s • arc %d %% • %.2f s • reprise %.1f s"%[code.main,code.elan,code.coupe*.01,code.tempo*.1])
	else:lignes.append("Salve à %.1f m • soin à proximité d’Alina"%float(code.salve))
	return "\n".join(lignes)

# Trois distances initiales, un couloir encombré, un rappel et un secours.
# Aucune mesure du banc n'est inscrite dans le bilan des batailles.
static func tester(code,nom):
	if not valide(code):return {}
	var liste=regles(code,nom)
	var impacts=0
	var duree=0
	var metres=0.
	var flanc=decider(liste,100,2.,4.,true)=="flanc"
	var rappel=decider(liste,100,10.,3.,false)=="suivre"
	var secours=decider(liste,30,1.,4.,false)
	var aide=secours==("couvrir" if nom=="Ahsoka" else "soigner")
	for debut in [5.,8.,11.]:
		var d=debut
		for t in 36:
			duree+=1
			var acte=decider(liste,100,1.5,d,false)
			if acte in ["tirer","frapper"]:
				if (nom=="Ahsoka" and d<=1.55) or (nom!="Ahsoka" and d<=10.):impacts+=1
				break
			if acte not in ["approcher","flanc"]:break
			var pas=minf(d,(1.25+.65*code.vitesse)*.12*(.84 if acte=="flanc" else 1.))
			if nom=="Ahsoka" and d<=1.25:break
			d-=pas
			metres+=pas
	var score=impacts*30+int(aide)*18+int(flanc)*6+int(rappel)*6-.18*duree
	return {"ok":impacts==3 and aide and flanc and rappel and metres>0.,"points":snappedf(score,.01),
		"approches":impacts,"secours":aide,"rappel":rappel,"flanc":flanc,"metres":snappedf(metres,.1)}

static func demande(nom,ancien,mesures,retour):
	var props={}
	for k in DOMAINE:props[k]={"enum":DOMAINE[k]}
	var schema={"type":"object","properties":props,"required":props.keys(),"additionalProperties":false}
	var instructions="Tu es Alina. Programme de bout en bout la marche, le choix des priorités, le combat et mon soutien. Ahsoka a deux sabres. B2 et 212 marchent, tirent et me soignent. Invente toutes les valeurs. Atteins les trois cibles et interviens si je suis blessée. Distance sabre en dm, salve en m, coupe en centièmes de seconde, tempo en dixièmes, pas et genou en degrés. Corrige selon les essais. Retourne seulement le JSON conforme."
	var ctx={"compagnon134":nom,"programme":ancien,"temple":mesures,"essai":retour}
	return {"model":"local","stream":false,"temperature":.68,"max_tokens":250,"messages":[{"role":"system","content":instructions},{"role":"user","content":JSON.stringify(ctx)}],"response_format":{"type":"json_object","schema":schema}}
