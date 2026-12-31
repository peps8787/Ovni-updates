extends RefCounted
const Langue=preload("res://atelier131/Langue.gd")
const Projet=preload("res://atelier131/Projet.gd")
const Plan=preload("res://atelier128/Plan.gd")
var phase="terrain"
var chantier={}
var dernier={}
var trace={}
var comparaison={}
var combat={}
var lecons=[]
var echecs=0
var historique=0
var imports=0
var resume=""
var temple={}
var actif=true
var probleme=""
var essai=""
var secours=false

static func profil(d):
	if not d.get("data") is Array or d.data.size()!=1 or not d.data[0] is Dictionary:return false
	var modele=d.data[0]
	var id=str(modele.get("id","")).get_file().to_lower()
	if "qwen" not in id or not ("1.5b" in id or "1_5b" in id):return false
	var meta=modele.get("meta")
	if meta is Dictionary and meta.has("n_params"):
		var n=meta.n_params
		return (n is float or n is int) and n>=1400000000 and n<=1800000000
	return true

func apprendre(s):
	if s.is_empty():return
	lecons.erase(s)
	lecons.append(s.left(155))
	if lecons.size()>12:lecons.pop_front()

func relire(ev):
	if ev.type=="option131":
		actif=ev.actif
		return
	if not ev.has("studio131"):
		if ev.type=="creation" and ev.has("erreur"):
			historique+=1
			if "Format incorrect" in ev.erreur:apprendre("Les phrases ne sont pas du code. Choisis des valeurs, sans numéroter des intentions.")
			if "note vide" in ev.erreur:apprendre("Donne un nom concret à la mission. La note sera tirée du projet.")
		if ev.type in ["bug","avis","tour","tour3d","action impossible","sortie3d","sortie"] and dernier and ev.get("carte")==dernier.id and ev.get("version")==dernier.version:
			if ev.type in ["bug","action impossible"] or ev.get("incidents") or str(ev.get("fin","")).begins_with("Défaite"):
				essai=str(ev.get("retour","")).left(95)+" "+str(ev.get("incidents",[])).left(100)
				apprendre("Retour de jeu à vérifier • "+essai)
				if phase=="terrain" and not chantier:phase="evolution"
		return
	var z=ev.studio131
	phase=z.suite
	echecs=int(z.echecs)
	resume=z.resume
	probleme=z.get("probleme","")
	secours=z.get("secours",false)
	if z.get("nouveau"):chantier={}
	for s in z.get("retouches",[]):apprendre(s)
	if ev.get("erreur"):
		historique+=1
		apprendre(ev.erreur)
	if z.has("chantier"):chantier=z.chantier
	if ev.has("plan"):
		dernier=ev.plan
		chantier={}
		trace=z.banc
		comparaison=z.get("comparaison",{})
		essai=""
		if z.has("temple"):temple=z.temple
		if z.get("reprise"):apprendre("Révision validée après essai • "+z.reprise.left(90))

func suivant(g):
	var i=g.numero+1
	while g.cartes.has("alina_"+str(i)):i+=1
	return "alina_"+str(i)

func contexte_plan(p):
	var objets=[]
	for id in p.objets:
		var o=p.objets[id]
		objets.append([id,o.nom,o.x,o.y,o.get("forme",o.get("mode",o.get("role",o.type)))])
	return {"nom":p.nom,"taille":[p.largeur,p.hauteur],"depart":p.depart,"objets":objets.slice(0,12)}

func demander(g,nouveau,experience):
	var etape="terrain" if nouveau else phase
	if etape=="equipage" and not chantier or etape=="evolution" and not dernier:etape="terrain"
	var ctx={"atelier131":etape,"nouveau":nouveau,"etape":g.numero+1,"lecons":lecons.slice(-3)}
	if etape=="terrain":
		ctx.deja_crees=g.cartes.values().slice(-3).map(func(p):return str(p.nom).left(30))
		ctx.inspiration=experience.get("combats",[]).slice(-1)
		ctx.eviter="Ne recopie aucun plan. Invente un lieu inédit et des positions distinctes."
	else:
		var p=chantier if etape=="equipage" else dernier
		ctx.plan=contexte_plan(p)
		ctx.source=[p.id,p.version]
		if etape=="evolution":
			ctx.essai=trace
			if comparaison:ctx.victoires=[comparaison.avant,comparaison.apres,comparaison.cas.size()]
			ctx.retour=essai if essai else g.avis.left(96)
			ctx.ressources=g.bib.fiches.keys().slice(-4)
	if probleme and not nouveau:ctx.a_corriger=probleme.left(250)
	if g.service and g.service.get_ref() and is_instance_valid(g.service.get_ref().a) and g.service.get_ref().a.cle_i:
		ctx=JSON.parse_string(JSON.stringify(ctx).replace(g.service.get_ref().a.cle_i,"[masqué]"))
	var demande=Langue.charge(etape,ctx)
	if secours:demande.erase("grammar")
	g.dernier_systeme=demande.messages[0].content
	return demande

func refus(g,ev,texte,now,reprendre=""):
	var z=ev.studio131
	z.echecs+=1
	z.suite=reprendre if reprendre else z.etape
	z.probleme=texte.left(180)+" • "+ev.reponse.left(125)
	z.resume="À corriger • "+texte.left(108)
	ev.erreur=texte.left(240)
	ev.prochaine=now+[4,12,35,90,180][mini(z.echecs-1,4)]
	# Une évolution qui échoue laisse la dernière version jouable disponible.
	if z.echecs>=3 and z.etape=="evolution":
		z.suite="terrain"
		z.resume="Copie précédente conservée • nouveau projet à suivre"
		z.echecs=0
	return g.noter(ev)

func recevoir(g,brut,now,ctx):
	var etape=ctx.atelier131
	var nouveau=ctx.get("nouveau",false)
	var z={"etape":etape,"suite":etape,"nouveau":nouveau,"echecs":0 if nouveau else echecs,"retouches":[]}
	var ev={"type":"essai131","auteur":"Alina / Termux local","reponse":brut.left(12000),"contexte":ctx,"studio131":z,"source":[g.active.id,g.active.version]}
	if etape!="terrain":
		var base=chantier if etape=="equipage" else dernier
		var ticket=ctx.get("source")
		if not base or not ticket is Array or ticket.size()!=2 or ticket[0]!=base.id or int(ticket[1])!=int(base.version):return refus(g,ev,"Projet modifié pendant la rédaction.",now,"terrain")
	var doc=JSON.new()
	if brut.length()>12000 or doc.parse(brut)!=OK or not doc.data is Dictionary or not doc.data.get("actions") is Array:
		return refus(g,ev,"Réponse coupée ou illisible. Raccourcis ton prochain essai.",now)
	var lignes=doc.data.actions
	if not lignes or lignes.size()>64 or not lignes.all(func(s):return Plan.texte(s,512)):return refus(g,ev,"Écris quelques commandes complètes, une par chaîne.",now)
	var projet=Projet.new()
	var probleme_local=""
	var note=""
	if etape=="terrain":
		var uniques=[]
		for ligne in lignes:
			if ligne in uniques:
				projet.corriger("Objet répété à la même place • doublon retiré")
				continue
			uniques.append(ligne)
		probleme_local=projet.terrain(uniques,suivant(g))
		note="Terrain original • "+projet.nom
	elif etape=="equipage":
		probleme_local=projet.equipage(lignes,chantier)
		note="Mission et compagnons programmés par Alina"
	elif etape=="evolution":
		if not g.cartes.has(dernier.id) or g.cartes[dernier.id].version!=dernier.version:
			return refus(g,ev,"La galerie a une révision plus récente. Nouvelle création séparée.",now,"terrain")
		for ligne in lignes:
			if ligne.get_slice("|",0) not in ["decor","dessin","depart","mission","taille","but","groupe","formation","trajet","modele","matiere","volume","profil","talent","conduite","condition","regle","programme","supprimer","espace","debarquer"]:return refus(g,ev,"Instruction d’évolution inconnue.",now)
		probleme_local=projet.evolution(lignes,dernier)
		note="Révision autonome • "+dernier.nom
	else:return false
	z.retouches=projet.retouches
	if probleme_local:return refus(g,ev,probleme_local,now)
	var r={"note":note,"actions":projet.actions,"fini":etape!="terrain","demandes":[],"attendre":300}
	var result
	if etape=="terrain":result=g.construire(r,now)
	else:
		var source=chantier if etape=="equipage" else dernier
		if etape=="equipage" and g.cartes.has(source.id):return refus(g,ev,"Identifiant occupé entre deux essais.",now,"terrain")
		result=Plan.appliquer(source,r,now,g.bib,g.cartes)
		ev.source=[source.id,source.version]
	if result.has("erreur"):return refus(g,ev,result.erreur,now)
	var p=result.plan
	if etape=="terrain":
		if p.objets.size()==1:return refus(g,ev,"Place au moins un objet.",now)
		z.chantier=p
		z.suite="equipage"
		z.resume=p.nom+" • terrain vérifié, programmation des compagnons"
		z.echecs=0
		ev.prochaine=now+2
		return g.noter(ev)
	if etape=="evolution":
		var changement=false
		for k in ["largeur","hauteur","objets","mission","depart","ordre"]:
			if JSON.parse_string(JSON.stringify(p[k]))!=JSON.parse_string(JSON.stringify(dernier[k])):changement=true
		if not changement:return refus(g,ev,"Version identique. Modifie un objet ou une règle.",now)
		ev.avant=[dernier.id,dernier.version]
	else:
		p.version=1
		p.diff=chantier.diff+p.diff
	var mesures=Projet.tester(p)
	z.banc=mesures
	if mesures.has("erreur"):
		var reprise="terrain" if mesures.get("pv",1)<=0 or (etape=="equipage" and z.echecs>=2) else ""
		if etape=="evolution":reprise=""
		return refus(g,ev,mesures.erreur,now,reprise)
	if etape=="evolution" and trace:
		z.comparaison=Projet.comparer(dernier,p,trace,mesures)
		if z.comparaison.recul:
			return refus(g,ev,"Régression au parcours de contrôle. Modifie une autre règle.",now)
	if etape=="equipage":
		z.temple=projet.liens
		p.liaisons131=projet.liens.keys()
		z.suite="evolution"
		p.prochaine=now+75
	else:
		z.suite="terrain"
		z.temple=temple.duplicate(true)
		# Une conduite de mission peut avoir été réécrite lors d’une révision.
		for cible in temple:
			var id=temple[cible].id
			var actuelle=p.objets.get(id,{}).get("conduite",[])
			if actuelle==dernier.objets[id].conduite:continue
			if actuelle.size()==6 and actuelle[0] in Projet.MESURES and actuelle[1].is_valid_int() and actuelle[2] in ["==","!=",">","<","<=",">="] and actuelle[3].is_valid_int() and actuelle[4].is_valid_int() and actuelle[5]=="choix":
				z.temple[cible].regles=[" ".join(actuelle.slice(0,4))]
				z.temple[cible].sinon=int(actuelle[4])
			else:z.temple.erase(cible)
		p.liaisons131=z.temple.keys()
		p.prochaine=now+420
	z.resume="%s • Tours de test %d • Décisions %d • Talents %d"%[p.nom,mesures.tours,mesures.decisions,mesures.talents]
	z.echecs=0
	if probleme and not nouveau:z.reprise=probleme
	ev.plan=p
	ev.type="creation"
	ev.prochaine=p.prochaine
	return g.noter(ev)
