extends RefCounted

# Les clés sont les ordres du capitaine. Les trois familles de formation
# restent celles du pilote neuronal et du journal de combat d'Alina.
const PLANS = {"flank":"flancs", "advance":"protection", "spread":"protection",
	"escort":"protection", "cover":"couverture", "back":"couverture"}
const LIMITE := 1000000000
var memoire:Dictionary
var dernier_emploi := ""

static func valide(d) -> bool:
	if not d is Dictionary or d.size()>PLANS.size():return false
	for ordre in d:
		var f=d[ordre]
		if not PLANS.has(ordre) or not f is Dictionary or f.size()!=6:return false
		for k in ["succes","revers","emplois","confiance","feu"]:
			var v=f.get(k)
			if not (v is int or v is float) or not is_finite(v):return false
			if k in ["confiance","feu"]:
				if absf(v)>1.:return false
			elif v<0 or v>LIMITE or int(v)!=v:return false
		if not f.get("postes") is Array or f.postes.size()!=(5 if f.succes>0 else 0):return false
		var precedent:=-7.
		for p in f.postes:
			if not p is Array or p.size()!=2:return false
			for x in p:
				if not (x is int or x is float) or not is_finite(x) or absf(x)>6.:return false
			if p[0]<precedent:return false
			precedent=p[0]
	return true

# Une vue éphémère. Vérifier la consigne de Rex, la destination après les
# autres chefs et celle que conserve le déplacement après les ordres manuels.
func relever(c,rex,ordre:String) -> Dictionary:
	var op=c.jeu.manual
	var actions=c.jeu.actions
	var ai=actions.command_ai
	var joueur:Vector3=c.jeu.walker.global_position
	if not PLANS.has(ordre) or op.entered or op.order>=2:return {}
	if not actions.spectator and joueur.z<74. and not op.has_method("poste_alina121"):return {}
	if not ai.destination(rex).is_finite():return {}
	var soldats:={}
	var visee:=Vector3.ZERO
	for u in c.jeu.guards:
		if not c.recrutable108(u) or u in c.groupe108 or u==actions.controlled:continue
		if u==actions.held or u==actions.pull_target or u==c.jeu.io.pull_target:continue
		if not ai.allies.jobs.has(u.index) or not ai.orders.has(u.index):continue
		if c.global_position.distance_squared_to(u.global_position)>900.:continue
		var but:Vector3=ai.destination(u)
		if not but.is_finite() or not but.is_equal_approx(ai.constrain(ai.allies.jobs[u.index])):continue
		if not actions.spectator and not op.command_goal(u,joueur,but).is_equal_approx(but):continue
		if not c.degage(u):continue
		var cible=ai.target_cache.get(u.index)
		var id:=0
		if c.hostile(cible):
			id=cible.get_instance_id()
			visee+=c.plat(cible.global_position-rex.global_position).normalized()
		soldats[u.get_instance_id()]={"p":u.position,"pv":u.health,"but":but,"cible":id}
	if soldats.size()<2:return {}
	var axe:=visee.normalized() if visee.length_squared()>.01 else Vector3.FORWARD
	return {"soldats":soldats,"axe":axe,"chef":ai.destination(rex),"expiration":ai.allies.rex.until}

# Même soldat, même poste ou poste qui se déplace avec le front. Mesurer
# le trajet du soldat par rapport aux deux positions successives du poste.
func comparer(c,n,avant:Dictionary,vue:Dictionary):
	var a:Dictionary=avant.get("section",{})
	var b:Dictionary=vue.section
	if a.is_empty() or b.is_empty() or avant.id!=vue.id or avant.ordre!=vue.ordre:return
	if a.expiration!=b.expiration:return
	var dt:float=vue.temps-avant.temps
	if dt<.75 or dt>1.5 or vue.position.distance_to(avant.position)>12.*dt:return
	var progres:=[]
	var pertes:=0
	for id in a.soldats:
		if not b.soldats.has(id):continue
		var u:Dictionary=a.soldats[id]
		var v:Dictionary=b.soldats[id]
		if u.p.distance_to(v.p)>12.*dt or u.but.distance_to(v.but)>4.:continue
		var axe:Vector3=c.plat(u.but-u.p)
		var autre:Vector3=c.plat(v.but-u.p)
		if axe.normalized().dot(autre.normalized())<.94:continue
		var gain:float=minf(axe.length()-c.plat(u.but-v.p).length(),autre.length()-c.plat(v.but-v.p).length())
		if v.pv<u.pv:pertes+=1
		elif gain>.35:progres.append(u)
	var succes:=progres.size()>=2 and progres.size()>pertes
	if not succes and (pertes<2 or pertes<progres.size()):return
	var ordre:String=vue.ordre
	var f:Dictionary=memoire.get(ordre,{"succes":0,"revers":0,"emplois":0,"confiance":0.,"feu":0.,"postes":[]})
	if succes:
		imiter(f,progres,a.axe,a.chef)
	var cle:="succes" if succes else "revers"
	f[cle]=mini(LIMITE,int(f[cle])+1)
	f.confiance=lerpf(f.confiance,1. if succes else -1.,.4)
	memoire[ordre]=f
	# Créditer les sorties dans la situation de départ, sans ajouter de tir
	# ni de victoire aux résultats personnels d'Alina.
	for trace in a.traces:
		if trace[0]==PLANS[ordre] or (succes and trace[0] in [intervalle(f),tir(f)]):
			n.pilote.apprendre(trace,succes,.35)
	n.modifie=true

# Projeter les postes sur l'axe du combat, recentrer le front et conserver
# cinq points de sa forme. Aucune coordonnée du monde ne passe en sauvegarde.
func imiter(f:Dictionary,soldats:Array,axe:Vector3,chef:Vector3):
	var cote:=axe.cross(Vector3.UP)
	var rangs:=[]
	var cibles:={}
	var viseurs:=0
	var maximum:=0
	for u in soldats:
		var delta:Vector3=u.but-chef
		rangs.append(Vector2(delta.dot(cote),delta.dot(axe)))
		if u.cible:
			viseurs+=1
			cibles[u.cible]=int(cibles.get(u.cible,0))+1
			maximum=maxi(maximum,cibles[u.cible])
	rangs.sort()
	var centre:float=(rangs.front().x+rangs.back().x)*.5
	var rayon:float=maxf(.01,rangs.back().x-centre)
	var largeur:=clampf(rayon,3.,5.6)
	var taux:=1./minf(6.,f.succes+1.)
	if viseurs>=2:f.feu=lerpf(f.feu,1. if maximum*2>viseurs else -1.,taux)
	var postes:=[]
	for i in 5:
		var t:float=i*(rangs.size()-1)/4.
		var p:Vector2=rangs[floori(t)].lerp(rangs[ceili(t)],t-floorf(t))
		# Mélanger avec un rang régulier évite de superposer les soldats.
		var x:=lerpf((p.x-centre)*largeur/rayon,(i-2)*largeur*.5,.55)
		var z:=clampf(p.y,-3.5,4.5)
		if not f.postes.is_empty():
			x=lerpf(f.postes[i][0],x,taux)
			z=lerpf(f.postes[i][1],z,taux)
		postes.append([x,z])
	f.postes=postes

func intervalle(f:Dictionary)->String:
	return "espacer" if f.postes.back()[0]-f.postes.front()[0]>=8. else "serrer"

func tir(f:Dictionary)->String:
	return "concentrer" if f.feu>.2 else ("autonomes" if f.feu<-.2 else "")

func proposer(action:String,contact:bool,mission:String,fragile:bool)->String:
	var proteger:=mission in ["Défendre","Protéger"]
	var choix:=""
	var meilleur:=0.
	for ordre in memoire:
		var f:Dictionary=memoire[ordre]
		if f.succes==0 or f.confiance<=.05:continue
		if fragile or action=="repli":
			if ordre not in ["back","cover"]:continue
		elif ordre=="back":continue
		if ordre=="flank" and (not contact or action!="assaut" or proteger):continue
		if ordre=="advance" and (proteger or action=="garde"):continue
		if ordre=="escort" and not proteger and mission!="Rex":continue
		if ordre=="cover" and action=="assaut" and not fragile:continue
		var score:float=f.confiance
		if ordre in ["flank","escort","back"]:score+=.35
		if ordre=="cover" and action=="garde":score+=.25
		if score>meilleur:
			choix=ordre
			meilleur=score
	return choix

# Le réseau choisit la famille, l'espacement et le tir. Répartir uniquement
# les membres actuels d'Alina, de gauche à droite face à sa propre cible.
func repartir(ordre:String,groupe:Array,cote:Vector3,ecart:String)->Dictionary:
	var rangs:=[]
	for i in groupe.size():
		if is_instance_valid(groupe[i]):rangs.append(i)
	if rangs.size()<2:return {}
	rangs.sort_custom(func(i,j):return groupe[i].global_position.dot(cote)<groupe[j].global_position.dot(cote))
	var f:Dictionary=memoire[ordre]
	var facteur:=1.
	if intervalle(f)!=ecart:facteur=.72 if ecart=="serrer" else 1.25
	var postes:={}
	for j in rangs.size():
		var p:Array=f.postes[roundi(j*4./(rangs.size()-1))]
		var v:=Vector2(p[0]*facteur,p[1])
		if v.length_squared()<1.44:v.y=-1.3 if v.y<0. else 1.3
		postes[rangs[j]]=v
	return postes

func utiliser(ordre:String):
	var f:Dictionary=memoire[ordre]
	f.emplois=mini(LIMITE,int(f.emplois)+1)
	dernier_emploi=ordre

func bilan(noms:Dictionary)->String:
	var lignes:=PackedStringArray(["Escouade de Rex • leçons / revers / reprises par Alina"])
	for k in memoire:
		var f:Dictionary=memoire[k]
		lignes.append("%s • %d / %d / %d"%[noms[k],f.succes,f.revers,f.emplois])
	if memoire.is_empty():lignes.append("En attente de deux soldats visibles suivant le même ordre de Rex.")
	if dernier_emploi!="":lignes.append("Dernière tactique reprise • "+noms[dernier_emploi])
	return "\n".join(lignes)
