extends "res://origine119/play/Operation.gd"

const SOLDAT=preload("res://v188bis/Soldat.gd")
const PLAN=preload("res://v188bis/Galeries.gd")
const DUEL=preload("res://v188bis/Duel.gd")
const CAP=12
const TAILLE=4
const POSTES=[Vector3(-28,0,-58),Vector3(28,0,-74),Vector3(0,0,-88),Vector3(-28,0,-96),Vector3(28,0,-95),Vector3(-47,0,-74),Vector3(0,0,-65),Vector3(28,0,-55),Vector3(-28,0,-76),Vector3(-48,0,-36),Vector3(54,0,-36),Vector3(57,-4.8,-74)]
var trajets=preload("res://v188bis/Trajets.gd").new()
var file:=[]
var embuscade:=[]
var arriere:=[]
var lot:=0
var total_lots:=0
var delai:=0.
var deploiement:=false
var effectif:=0
var amis:=0
var engages:=0
var guide_auto:=Vector3.ZERO
var point_suivant:=0.
var renfort:=0
var prochain_nettoyage:=0.

func construire_bis():
	gallery=PLAN.new()
	add_child(gallery)
	gallery.construire(self)
	trajets.initialiser(gallery)
	entered=true
	game.walker.position=Vector3(0,0,18)
	game.camera_pitch=0.
	stages=[["Nettoie la nef",Vector3(0,0,-12)],["Rejoins le grand hall",Vector3(0,0,-16)],["Repousse les renforts",Vector3(0,0,-72)],["Monte au hall vitré",Vector3(0,5.75,-137)],["Vaincs Anakin et sa garde",Vector3(0,5.75,-148)]]
	for g in game.guards:
		g.hide()
		if is_instance_valid(g.proxy):g.proxy.collision_layer=0

func _ready():
	super._ready()
	cube.hide()
	say("TEST V188 bis • Nef du Temple")
	start_delay=1.5
	marker.text="NEF"

func passage121n(_dt:float):pass

func zone121k(p:Vector3)->bool:
	return absf(p.x)<13.4 and p.z<=-135.8 and p.z> -160. and p.y>=5.4

func limit_room(p:Vector3,old:Vector3)->Vector3:
	return gallery.limite(p,old)

func sur_carte_bis(p:Vector3)->bool:
	return gallery.contient(p)

func spawn(p:Vector3,ally:bool,kind:int=-1,title:String=""):
	if title=="IO":return super.spawn(p,ally,kind,title)
	return recrue(p,ally,{})

func recrue(p:Vector3,ami:bool,fiche:Dictionary):
	var u=SOLDAT.new()
	if fiche.has("tenue"):u.set_meta("tenue_renfort",fiche.tenue)
	game.add_child(u)
	u.setup_hall(self,p,ami)
	units.append(u)
	if fiche.has("role"):
		u.rank=fiche.get("rang",0)
		u.is_general=u.rank>0
		u.is_rex=fiche.get("rex",false)
		u.is_varek=fiche.get("varek",false)
		u.configure_role(fiche.role)
		if fiche.has("pv"):
			u.max_health=fiche.maxi
			u.health=fiche.pv
		elif not ami:game.tune188(u)
		if u.is_general and not u.badge:u.create_badge()
		u.set_allied(ami)
	if ami:u.set_meta("escorte121n",units.size())
	u.prochain=elapsed+float(u.index%9)*.024
	u.flanc=float(u.index%5-2)
	return u

func repartir():
	if deploiement:return
	deploiement=true
	# La formation d'origine vient de choisir ses classes, ses chefs et leurs PV.
	for g in game.guards:
		if g.escaped or g.health<=0.:continue
		var fiche:={"role":g.role,"rang":g.rank,"rex":g.is_rex,"varek":g.is_varek,"pv":g.health,"maxi":g.max_health,"tenue":g.get_meta("tenue_renfort","")}
		if g.allied:
			var p:=Vector3((amis%6-2.5)*1.32,0,19.5+floori(amis/6.)*1.65)
			recrue(p,true,fiche)
			amis+=1
		else:file.append(fiche)
		g.escaped=true
		g.set_process(false)
		g.hide()
		if is_instance_valid(g.proxy):g.proxy.collision_layer=0
	effectif=file.size()
	# Les seize gardes du hall et les six garnisons de siège.
	for n in [16,12,10,8,8,8,12]:
		for i in n:file.append({"role":"commandant" if i==0 and n!=16 else "soldat"})
	for role in game.actions.command_ai.temple_manifest188():file.append({"role":role})
	for cote in 2:
		var roles:=[]
		for j in 12:roles.append("heavy" if j%6==0 else "elite" if j%5==0 else "soldat")
		for r in game.renforts_temple(roles):file.append({"role":r.get_slice("@",0),"tenue":r.get_slice("@",1)})
	# Deux renforts alliés en cours de traversée, douze défenseurs supplémentaires.
	for i in 12:file.append({"role":"commando" if i%4==0 else "assault"})
	for i in 8:
		var z:=3.-floori(i/4.)*8.
		var u=recrue(Vector3((i%4-1.5)*1.65,0,z),false,file.pop_front())
		embuscade.append(u)
	total_lots=ceili(file.size()/float(TAILLE))
	refresh_squad()
	say("Nef • %d alliés avec toi"%amis)

func order_goal(u,p:Vector3)->Vector3:
	if u is SOLDAT:return u.position
	return trajets.cap(u.position,p)

func ralliement(u)->Vector3:
	var p:Vector3=game.walker.position
	if u.allied:
		var place:=int(u.get_meta("escorte121n",u.index))
		var cible:Vector3=p+Vector3((place%7-3)*1.18,0,1.8*float(floori(place/7.)%5)-2.)
		if p.z< -118. and p.z> -138.:cible.x=clampf(cible.x,-2.,2.)
		if p.z>=-8.:cible.z=minf(26.,cible.z)
		return command_goal(u,p,cible)
	var ecart:Vector3=(u.position-p).slide(Vector3.UP)
	if ecart.length()<10. and not blocked(u.centre(),p+Vector3.UP):
		if ecart.length()>3.:return u.position
		return p+ecart.normalized()*5.
	if u.has_meta("garde_bis") and not zone121k(p):return u.home
	return p+Vector3(u.flanc,0,-1.-float(u.index%3))

func guide(p:Vector3)->Vector3:
	if elapsed>=point_suivant:
		guide_auto=trajets.cap(p,destination)
		point_suivant=elapsed+.27
	return guide_auto

func ennemis()->Array:
	return units.filter(func(u):return is_instance_valid(u) and not u.allied and not u.escaped and u.health>0. and u!=duel_boss())

func duel_boss():
	return duel121l.boss if is_instance_valid(duel121l) else null

func marquer(but:Vector3,titre:String):
	destination=but
	waypoint=but
	marker.position=but+Vector3.UP*2.7
	marker.text="%s  •  %d m"%[titre,ceili(game.walker.position.distance_to(but))]

func proche(groupe:Array):
	var meilleur=null
	var distance:=INF
	for u in groupe:
		var r:float=game.walker.position.distance_squared_to(u.position)
		if r<distance:
			distance=r
			meilleur=u
	return meilleur

func poste_libre(p:Vector3)->bool:
	if p.distance_squared_to(game.walker.position)<81.:return false
	for u in units:
		if not u.escaped and u.health>0. and u.position.distance_squared_to(p)<2.25:return false
	return true

func envoyer(n:int,attendre:bool):
	var recus:=0
	for j in 45:
		if recus>=n or file.is_empty():break
		var p:Vector3=POSTES[(lot+j)%POSTES.size()]+Vector3((floori(j/9.)-2)*1.8,0,0)
		p=trajets.point(trajets.proche(p))
		if not poste_libre(p):continue
		var u=recrue(p,false,file.pop_front())
		u.attend=attendre
		if attendre:arriere.append(u)
		recus+=1
	return recus

func renforts():
	if renfort>=2 or lot<(renfort+1)*floori(total_lots/3.):return
	var p:Vector3=game.walker.position
	for i in 4:
		var place:Vector3=trajets.point(trajets.proche(p+Vector3((i-1.5)*1.6,0,7)))
		recrue(place,true,{"role":"medic" if i==0 else "commando","tenue":"Legion"})
	renfort+=1
	say("Renforts • trois commandos et un médecin")

func progression(dt:float):
	var p:Vector3=game.walker.position
	var restants:=ennemis()
	if stage==0:
		if not restants.is_empty():
			objective="Nef • dernier garde" if restants.size()==1 else "Nef • neutralise les %d gardes"%restants.size()
			marquer(proche(restants).position,"NEF")
			return
		stage=1
		envoyer(12,true)
		delai=0.
	if stage==1:
		objective="Traverse la nef et entre dans le grand hall"
		marquer(Vector3(0,0,-13),"HALL")
		if p.z> -8.:return
		stage=2
	if stage==2:
		restants=ennemis()
		var actifs:=restants.size()
		for u in arriere:
			if u.attend and u.health>0. and not u.allied:actifs-=1
		delai-=dt
		if delai<=0. and actifs<=CAP-TAILLE and (not arriere.is_empty() or not file.is_empty()):
			var n:=TAILLE
			var recus:=0
			while recus<n and not arriere.is_empty():
				var u=arriere.pop_front()
				u.attend=false
				recus+=1
			if recus<n:recus+=envoyer(n-recus,false)
			if recus>0:
				engages+=recus
				lot=ceili(engages/float(TAILLE))
				delai=4.8
				renforts()
			restants=ennemis()
		if not restants.is_empty() or not file.is_empty() or not arriere.is_empty() or conversion_temporaire():
			objective="Galeries • %d ennemis encore en réserve"%file.size()
			var cible=proche(restants)
			if cible:marquer(cible.position,"GARDE")
			else:marquer(Vector3(0,0,-80),"NORD")
			return
		gallery.ouvrir()
		trajets.verrouiller(false)
		say("Les trois accès au hall vitré sont ouverts")
		stage=3
	if stage==3:
		objective="Monte l’un des trois escaliers du fond"
		var axe:=clampf(roundf(p.x/28.),-1.,1.)*28.
		if p.z> -103.25:marquer(Vector3(axe,.4,-105),"ESCALIER")
		elif p.z> -119.:marquer(Vector3(axe,5.75,-121),"PALIER")
		elif absf(p.x)>2.5:marquer(Vector3(0,5.75,-121),"PASSERELLE")
		else:marquer(Vector3(0,5.75,-139),"HALL VITRÉ")
		if p.z> -124. or p.y<5.4:return
		for i in 6:
			var u=recrue(Vector3((-1 if i%2 else 1)*(4.+floori(i/2.)),5.75,-143.-floori(i/2.)*4.),false,{"role":"commando","tenue":"501"})
			u.set_meta("garde_bis",true)
		duel121l=DUEL.new()
		duel121l.decalage=Vector3(-30,0,-115)
		add_child(duel121l)
		stage=4
		duel121l.ouvrir(self,preload("res://origine119/play/Adversaire121L.gd").new(),dt)
		return
	if stage==4:
		duel121l.avancer(dt)
		destination=duel121l.boss.position
		waypoint=destination
		if duel121l.vaincu():
			if conversion_temporaire() and restants.is_empty():
				objective="Tiens la position • fin du ralliement temporaire"
			elif restants.is_empty():
				objective="Hall vitré sécurisé"
				end(true)
			else:
				duel121l.modele.hide()
				duel121l.cercle.hide()
				objective="Anakin vaincu • %d gardes restants"%restants.size()
				marquer(proche(restants).position,"GARDE")

func mission_step(dt):
	if finished or frozen:return
	if game.pro_hp<=0.:
		end(false)
		return
	if not game.actions.moving or game.enemies_static():return
	if deploiement:
		if elapsed>=prochain_nettoyage:
			prochain_nettoyage=elapsed+1.
			var morts:=0
			for i in range(units.size()-1,-1,-1):
				var u=units[i]
				if u is SOLDAT and u.health<=0. and u.corpse:
					morts+=1
					if morts>12 and u.visible:
						u.hide()
						u.set_process(false)
		progression(dt)

func conversion_temporaire()->bool:
	for u in rallied:
		if is_instance_valid(u) and u.health>0. and not u.escaped:return true
	return false

func securise121k()->bool:
	return stage==4 and super.securise121k() and ennemis().is_empty() and not conversion_temporaire()

func enregistrer121k():
	var etat:=ConfigFile.new()
	if FileAccess.file_exists(SAVE) and etat.load(SAVE)!=OK:
		say("Progression illisible • sauvegarde conservée")
		return
	etat.set_value("missions","v188bis",int(etat.get_value("missions","v188bis",0))+1)
	if etat.save(SAVE+".tmp188bis")==OK and DirAccess.rename_absolute(SAVE+".tmp188bis",SAVE)==OK:progress=etat
	else:say("Sauvegarde impossible")

func orienter_bis(ici:Vector3,but:Vector3,choix:Vector3)->Vector3:
	# La décision et l'allure restent celles du pilote. Seul le détour est guidé.
	if choix.is_zero_approx() or (but-ici).slide(Vector3.UP).length_squared()<9.:return choix
	var cap:Vector3=trajets.cap(ici,but)
	var voie:Vector3=(cap-ici).slide(Vector3.UP)
	if voie.length_squared()<.09:return choix
	return voie.normalized()*choix.length()
