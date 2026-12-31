extends RefCounted
const Partie=preload("res://atelier128/Partie.gd")
var resultats={}
var attente=[]
var travail={}
var partie

static func cle(p):
	return JSON.stringify([p.id,int(p.version)])

static func nouveaux():
	return {"essais":0,"victoires":0,"defaites":0,"refus":0,"blocages":0,"tours":0,"fps_min":null}

func relever(ev):
	if ev.type=="creation" and ev.has("plan") and ev.plan.get("corrections") and ev.has("avant"):
		attente.append(ev)
	if ev.type=="comparaison":
		attente=attente.filter(func(x):return x.numero!=ev.creation)
	if not ev.has("carte"):return
	var id=JSON.stringify([ev.carte,int(ev.version)])
	if not resultats.has(id):resultats[id]=nouveaux()
	var m=resultats[id]
	match ev.type:
		"debut":m.essais+=1
		"action impossible":m.refus+=1
		"tour":
			m.tours+=1
			m.blocages+=ev.action.get("navigation",[]).size()
			if ev.fin.begins_with("Mission réussie"):m.victoires+=1
			if ev.fin.begins_with("Défaite"):m.defaites+=1
			if ev.fps>0:m.fps_min=ev.fps if m.fps_min==null else mini(m.fps_min,ev.fps)

func resume(p):
	var m=resultats.get(cle(p),nouveaux())
	if not m.essais:return "Aucun essai joueur mesuré"
	return "%d essais • %d victoires, %d défaites • %d actions refusées, %d blocages • FPS min. %s"%[m.essais,m.victoires,m.defaites,m.refus,m.blocages,str(m.fps_min) if m.fps_min!=null else "inconnus"]

# Rejouer les décisions du dernier essai sur deux copies. Un tour par pas.
# Aucun résultat synthétique n'entre dans les statistiques du joueur.
func pas(g):
	if not attente or g.erreur:return
	var ev=attente[0]
	if not travail:
		var session=""
		var actions=[]
		var precedent
		for e in g.journal:
			if e.numero>=ev.numero:break
			if e.has("plan") and [e.plan.id,int(e.plan.version)]==ev.avant:precedent=e.plan
			if e.get("carte")!=ev.avant[0] or e.get("version")!=ev.avant[1]:continue
			if e.type=="debut":
				session=e.session
				actions=[]
			if e.type=="tour" and session==e.session:actions.append(e.action)
		if not precedent or not actions:
			g.noter({"type":"comparaison","creation":ev.numero,"resultat":"Pas de parcours antérieur à rejouer."})
			return
		travail={"plans":[precedent,ev.plan],"actions":actions,"session":session,"mesures":[]}
	if not partie:
		var plan=travail.plans.pop_front()
		if Partie.entree(plan).is_empty():
			travail={}
			g.noter({"type":"comparaison","creation":ev.numero,"resultat":"Aucune entrée libre."})
			return
		partie=Partie.new(plan)
		travail.i=0
		travail.refus=0
		travail.blocages=0
	var a=travail.actions[travail.i]
	if not partie.jouer(Vector2i(a.case[0],a.case[1]),a.pouvoir):travail.refus+=1
	travail.blocages+=partie.obstacles.size()
	travail.i+=1
	if partie.fin or travail.i==travail.actions.size():
		travail.mesures.append({"tours":partie.tour,"pv":partie.heros.pv,"fin":partie.fin,"actions_refusees":travail.refus,"blocages":travail.blocages})
		partie=null
		if travail.plans.is_empty():
			g.noter({"type":"comparaison","creation":ev.numero,"session_source":travail.session,"resultat":"Rejeu automatique du lot de corrections","avant":travail.mesures[0],"apres":travail.mesures[1]})
			travail={}

func corrections(journal):
	var lignes=[]
	var comparaisons={}
	for e in journal:
		if e.type=="comparaison":comparaisons[int(e.creation)]=e
	for e in journal:
		if not e.has("plan"):continue
		for c in e.plan.get("corrections",[]):
			lignes.append({"carte":e.plan.id,"version":e.plan.version,"objectif":c.objectif,"risque":c.risque,"id":c.id,"avant":e.get("avant"),"apres":e.plan.diff,"mesure_du_lot":comparaisons.get(int(e.numero),{}),"resultat_joueur":resume(e.plan)})
	return lignes
