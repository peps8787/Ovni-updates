extends RefCounted
const Plan=preload("res://atelier128/Plan.gd")
# Un pion représente un groupe. Les PV et les pertes sont individuels.
const PROFILS={"assaut":[3,2,2],"garde":[5,3,1],"sniper":[2,6,3],"soutien":[3,3,1],"eclaireur":[2,2,1],"joueur":[20,4,4]}
var p
var murs
var unites=[]
var tour=0
var etape=0
var tenue=0
var pertes=0
var requis=0
var fin=""
var info=""
var heros
var tirs=[]
var chemins={}
var activations={}
var pouvoirs=[]
var bouclier=0
var declenchements=[]
var journal=[]
var visite=false
var departs=[]
var registres={}
var obstacles=[]
var essais=[]
const Programme=preload("res://atelier128/Programme.gd")


static func entree(plan):
	if plan.depart:return plan.depart
	var obstacles=Plan.terrain(plan)
	for y in int(plan.hauteur):
		for x in int(plan.largeur):
			if not obstacles.has(Vector2i(x,y)):return [x,y]
	return []

func _init(plan):
	p=plan.duplicate(true)
	murs=Plan.terrain(p)
	visite=Plan.bilan(p,true)!=""
	if visite:
		p.depart=entree(p)
		p.ordre=[]
	heros={"nom":"Toi","role":"joueur","profil":PROFILS.joueur.duplicate(),"camp":"ami","case":Vector2i(p.depart[0],p.depart[1]),"pv":20,"tour":0}
	unites.append(heros)
	for cle in p.objets:
		var g=p.objets[cle]
		if g.type=="regle" and g.quand=="pouvoir":pouvoirs.append(g)
		if g.type=="groupe":
			var stats=g.get("profil",PROFILS[g.role])
			var formation=g.get("formation",[[g.x,g.y]])
			for i in formation.size():
				var n=int(g.n)/formation.size()+int(i<int(g.n)%formation.size())
				var vie=n*int(stats[0])
				var debut=Vector2i(formation[i][0],formation[i][1])
				unites.append({"id":cle,"rang":i,"nom":g.nom,"profil":stats.duplicate(),"role":g.role,"camp":g.camp,"case":debut,"pv":vie,"max_pv":vie,"tour":int(g.tour),"trajet":g.get("trajet",[]),"cible":0})
	placer()

func actif(u):
	return u.tour<=tour and u.pv>0 and not u.get("attend",false)

func effectif(u):
	return ceili(float(u.pv)/u.profil[0])

func occupe(c):
	for u in unites:
		if actif(u) and u.case==c:return u
	return null

func placer():
	var occ={}
	# Les renforts ne déplacent pas les unités déjà présentes.
	var ordre=unites.filter(func(u):return u.tour<tour or u==heros)
	ordre.append_array(unites.filter(func(u):return u.tour==tour and u!=heros))
	for u in ordre:
		if not actif(u) and not (u.get("attend",false) and u.pv>0 and u.tour<=tour):continue
		if occ.has(u.case) or murs.has(u.case):
			obstacles.append([u.nom,"Apparition occupée",u.case.x,u.case.y])
			var places=Plan.chemins(p,u.case,murs)
			u.attend=true
			for c in places:
				if not occ.has(c) and not murs.has(c):
					u.case=c
					u.attend=false
					break
		else:u.attend=false
		if actif(u):occ[u.case]=true

func but():
	return p.objets[p.ordre[etape]] if etape<p.ordre.size() else {"mode":"visite"}

func objectif():
	if fin:return fin
	if visite:return "Visite du chantier • pas encore de mission complète"
	var b=but()
	var texte={"atteindre":"Rejoindre le repère","tenir":"Tenir la case %d / %d"%( [tenue,b.n] ),"survivre":"Survivre %d / %d tours"%[tenue,b.n],"eliminer":"Vaincre %d / %d adversaires"%[clampi(pertes-requis,0,b.n),b.n],"escorter":"Guider un allié au repère"}[b.mode]
	return "%d/%d  ·  %s  —  %s"%[etape+1,p.ordre.size(),b.nom,texte]

func voir(a,b):
	var d=b-a
	var n=maxi(absi(d.x),absi(d.y))
	for i in range(1,n):
		if murs.has(a+Vector2i((Vector2(d)*float(i)/n).round())):return false
	return true

func peut_tirer(u,cible):
	return u.case.distance_to(cible.case)<=u.profil[1] and voir(u.case,cible.case)

func tirer(u,cible):
	var avant=effectif(cible)
	var degats=u.profil[2]+int(sqrt(maxi(0,effectif(u)-1)))
	if cible!=heros and cible.get("bouclier",0)>0:
		var bloque=mini(cible.bouclier,degats)
		cible.bouclier-=bloque
		degats-=bloque
	if cible==heros:
		var bloque=mini(bouclier,degats)
		bouclier-=bloque
		degats-=bloque
	cible.pv=maxi(0,cible.pv-degats)
	tirs.append([u.case,cible.case,u.camp])
	if cible.camp=="ennemi":pertes+=avant-effectif(cible)

func avancer(u,c):
	if not chemins.has(c):chemins[c]=Plan.chemins(p,c,murs)
	var carte=chemins[c]
	var meilleur=carte.get(u.case,99999)
	var choix=u.case
	for v in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var a=u.case+v
		if carte.get(a,99999)<meilleur and not occupe(a):
			meilleur=carte[a]
			choix=a
	if choix==u.case:
		if choix!=c and choix.distance_to(c)>1:obstacles.append([u.nom,"Trajet bloqué",choix.x,choix.y,c.x,c.y])
		return false
	u.case=choix
	return true

func agir(u):
	if u.get("gel",0)>=tour:return
	var talent=p.objets[u.id].get("talent")
	if talent and (not u.has("dernier") or (talent.delai and tour-u.dernier>=talent.delai)):
		Programme.jouer(self,talent,u)
		u.dernier=tour
		declenchements.append(u.nom+" • "+talent.nom)
		essais.append({"groupe":u.id,"rang":u.rang,"talent":talent.nom,"tour":tour,"registres":registres.duplicate()})
		if not actif(u):return
	var cible=null
	var distance=INF
	var escorte=u.camp=="ami" and but().mode=="escorter"
	if escorte and u.case.distance_to(heros.case)<=3 and Plan.pos(but()).distance_to(heros.case)<=3:
		if avancer(u,Plan.pos(but())):return
	for v in unites:
		if not actif(v) or v.camp==u.camp:continue
		var d=u.case.distance_to(v.case)
		if d<distance:
			distance=d
			cible=v
	if u.role=="soutien":
		for v in unites:
			if actif(v) and v.camp==u.camp and u.case.distance_to(v.case)<=2 and v.pv<effectif(v)*v.profil[0]:
				v.pv+=1
				return
	if cible and peut_tirer(u,cible):
		tirer(u,cible)
		return
	if u.trajet:
		var point=u.trajet[u.cible]
		if u.case==Vector2i(point[0],point[1]):
			u.cible=(u.cible+1)%u.trajet.size()
			point=u.trajet[u.cible]
		avancer(u,Vector2i(point[0],point[1]))
		return
	if escorte or (not cible and u.camp=="ami"):
		avancer(u,heros.case)
	elif cible and (u.role!="garde" or distance<=6):
		avancer(u,cible.case)
		if u.role=="eclaireur":avancer(u,cible.case)

func disponible(o):
	return not activations.has(o.nom) or (o.delai>0 and tour+1-activations[o.nom]>=o.delai)

func activer(quand,choisi=""):
	for id in p.objets:
		var o=p.objets[id]
		if o.type!="regle" or o.quand!=quand or (choisi and choisi!=o.nom):continue
		if o.quand=="case" and heros.case!=Plan.pos(o):continue
		if activations.has(o.nom) and (o.delai==0 or tour-activations[o.nom]<o.delai):continue
		activations[o.nom]=tour
		declenchements.append(o.nom)
		if o.has("programme"):
			Programme.jouer(self,o)
			essais.append({"programme":id,"tour":tour,"registres":registres.duplicate()})
		for effet in o.effets:
			var cible=Plan.pos(o)
			match effet:
				"soigner":heros.pv=mini(20,heros.pv+o.force)
				"bouclier":bouclier=mini(100,bouclier+o.force)
				"ouvrir":
					for objet in p.objets.values():
						if objet.type=="decor" and objet.forme in Plan.SOLIDES and Plan.rect(objet).has_point(cible):
							objet.forme="dalle"
					murs=Plan.terrain(p)
					chemins.clear()
				"saut":
					if not occupe(cible) and not murs.has(cible):heros.case=cible
				"rappel":
					for u in unites:
						if u!=heros and actif(u) and u.camp=="ami":avancer(u,heros.case)
				_:
					var centre=cible if effet=="explosion" else heros.case
					for u in unites:
						if not actif(u) or u.camp!="ennemi" or u.case.distance_to(centre)>o.rayon:continue
						if effet=="laser" and not voir(centre,u.case):continue
						match effet:
							"laser","explosion":
								tirs.append([centre,u.case,"ami"])
								var n=effectif(u)
								u.pv=maxi(0,u.pv-o.force)
								pertes+=n-effectif(u)
							"geler":u.gel=tour+int(o.force)-1
							"repousser","attirer":
								var dir=Vector2i((Vector2(u.case-centre).normalized()).round())
								if effet=="attirer":dir=-dir
								for i in int(o.force):
									var dest=u.case+dir
									if murs.has(dest) or occupe(dest) or not Rect2i(0,0,p.largeur,p.hauteur).has_point(dest):break
									u.case=dest

func jouer(c,pouvoir=""):
	if fin:return false
	info=""
	tirs.clear()
	obstacles.clear()
	essais.clear()
	chemins.clear()
	if not Rect2i(0,0,p.largeur,p.hauteur).has_point(c):
		info="Cible hors carte."
		return false
	var cible=occupe(c)
	var declencheur="marche"
	var pv=heros.pv
	declenchements.clear()
	if pouvoir!="":
		if not pouvoirs.any(func(o):return o.nom==pouvoir and disponible(o)):return false
		declencheur="pouvoir"
	elif cible==heros:declencheur="attente"
	elif cible and cible.camp=="ennemi":
		if not peut_tirer(heros,cible):
			info="Cible hors de portée ou masquée."
			return false
		tirer(heros,cible)
		declencheur="tir"
	elif cible:
		var ancienne=heros.case
		if ancienne.distance_to(c)>1:
			info="Approche-toi de cet allié pour échanger vos places."
			return false
		heros.case=c
		cible.case=ancienne
	elif murs.has(c) or not avancer(heros,c):
		info="Passage bloqué."
		return false
	tour+=1
	placer()
	departs.clear()
	for u in unites:
		if u.tour==tour and actif(u):
			var groupe=p.objets[u.id]
			if groupe.has("transport"):departs.append(p.objets[groupe.transport].nom+" → "+u.nom)
			departs.append(u.nom)
			for o in p.objets.values():
				if o.type=="decor" and o.forme=="navette" and Plan.rect(o).has_point(u.case):departs[-1]+=" • "+o.nom
	if departs:activer("arrivee")
	activer(declencheur,pouvoir)
	activer("case")
	activer("tour")
	for u in unites:
		if u!=heros and actif(u):agir(u)
	if heros.pv<pv and heros.pv>0:activer("blesse")
	journal.append({"navigation":obstacles.duplicate(true),"programmes":essais.duplicate(true),"tour":tour,"case":[c.x,c.y],"type":declencheur,"pouvoir":pouvoir,"effets":declenchements.duplicate(),"arrivees":departs.duplicate(),"pv":heros.pv,"bouclier":bouclier,"pertes":pertes,"but":etape+1})
	if heros.pv<=0:
		fin="Défaite • tu es tombé au tour %d"%tour
		return true
	var b=but()
	var ok=false
	match b.mode:
		"atteindre":ok=heros.case==Plan.pos(b)
		"tenir","survivre":
			tenue=tenue+1 if b.mode=="survivre" or heros.case==Plan.pos(b) else 0
			ok=tenue>=b.n
		"eliminer":
			ok=pertes-requis>=b.n
			if ok:requis+=b.n
		"escorter":
			var reste=false
			for v in unites:
				if v!=heros and v.camp=="ami" and v.pv>0:
					reste=true
					if actif(v) and v.case==Plan.pos(b):ok=true
			if not reste:fin="Défaite • escorte perdue"
	if ok:
		tenue=0
		etape+=1
		if etape>=p.ordre.size():fin="Mission réussie en %d tours"%tour
	return true
