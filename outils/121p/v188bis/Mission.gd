extends "res://origine119/play/Operation.gd"

const SOLDAT=preload("res://v188bis/Soldat.gd")
const PLAN=preload("res://v188bis/Galeries.gd")
const DUEL=preload("res://v188bis/Duel.gd")
const PREMIERE:=45
const SECONDE:=50
const AVANCE:=5
const RESERVE:=40
const POSTES=[Vector3(-28,0,-58),Vector3(28,0,-74),Vector3(0,0,-88),Vector3(-28,0,-96),Vector3(28,0,-95),Vector3(-47,0,-74),Vector3(0,0,-65),Vector3(28,0,-55),Vector3(-28,0,-76),Vector3(-48,0,-36),Vector3(54,0,-36),Vector3(57,-4.8,-74)]
var trajets=preload("res://v188bis/Trajets.gd").new()
var garnison:=[]
var reserve_bis:=RESERVE
var rappels:=0
var cadence:=0.
var point_suivant:=0.
var guide_auto:=Vector3.ZERO
var prochain_nettoyage:=0.
var postes:=[]
var autorise_entree:=false
var attente_percee:=0.
var effectif:=0
var activations:=[]
var roles:=[]
var appels_amis:=0

func construire_bis(plan_v9):
	gallery=PLAN.new()
	add_child(gallery)
	gallery.conserver(plan_v9)
	gallery.construire(self)
	trajets.initialiser(gallery)
	stages=[["Traverse le parvis avec Rex",Vector3(0,-10.8,79)],["Prends le haut des marches",Vector3(0,0,48)],
		["Franchis la porte du Temple",Vector3(0,0,26)],["Première escouade",Vector3(0,0,-18)],
		["Deuxième escouade",Vector3(0,0,-70)],["Retour au parvis",Vector3(0,0,36)],["Dernier duel",Vector3(0,0,40)]]
	# Positions distinctes accessibles depuis la nef, sur les trois axes.
	# Écarter les piliers et les emplacements à l'intérieur des escaliers.
	for secteur in 2:
		var places:=[]
		for rang in 6:
			for axe in [0,-28,28]:
				for dx in [-5,-2,1,4]:
					var cle:=Vector2i(axe+dx,(-15 if secteur==0 else -66)-rang*5)
					if not trajets.reseau.is_point_solid(cle):places.append(trajets.point(cle))
		postes.append(places)
	roles=game.actions.command_ai.temple_manifest188()

func _ready():
	super._ready()
	cube.hide()
	say("TEST V188 bis • le parvis et les marches")

func zone121k(p:Vector3)->bool:
	return stage==6 and absf(p.x)<20.9 and p.z>=30. and p.z<49. and p.y>=-.5 and p.y<5.

func limit_room(p:Vector3,old:Vector3)->Vector3:
	if old.y>17.:
		var local:=super.limit_room(p-PLAN.HAUT,old-PLAN.HAUT)
		local.z=minf(26.,local.z)
		return local+PLAN.HAUT
	if not autorise_entree and old.z>=28.:return old
	return gallery.limite(p,old)

func sur_carte_bis(p:Vector3)->bool:
	if p.z>=28.:
		if p.z>117.5:return false
		if p.z>79.:return absf(p.x)<39.
		if p.z>49.:return absf(p.x)<12.+.15*(p.z-49.)
		if p.z>38.:return absf(p.x)<21.
		return absf(p.x)<2.8
	return autorise_entree and gallery.contient(p)

func spawn(p:Vector3,ally:bool,kind:int=-1,title:String=""):
	if title=="IO":return super.spawn(p,ally,kind,title)
	var u=SOLDAT.new()
	if title=="eclaireur":u.set_meta("tenue_renfort","Legion")
	game.add_child(u)
	u.setup_hall(self,p,ally)
	units.append(u)
	u.prochain=elapsed+float(u.index%9)*.024
	u.flanc=float(u.index%5-2)
	return u

func defenseur(place:Vector3,section:int,attendre:bool):
	var u=spawn(place,false)
	u.configure_role(roles[effectif%roles.size()])
	game.tune188(u)
	u.attend=attendre
	u.set_meta("section_bis",section)
	garnison.append(u)
	effectif+=1
	return u

func preparer_front():
	# Répartir uniquement le coût de création avant l'entrée. Les départs sont collectifs.
	var cible:=PREMIERE+SECONDE+AVANCE
	if effectif>=cible:return
	for i in mini(3,cible-effectif):
		var section:=0 if effectif<PREMIERE else 1
		var place:Vector3=postes[section][effectif-section*PREMIERE]
		defenseur(place,section if effectif<PREMIERE+SECONDE else 2,true)

func mobiliser(section:int):
	var nombre:=0
	for u in garnison:
		if u.get_meta("section_bis")==section and u.attend and u.health>0. and not u.escaped:
			u.attend=false
			u.prochain=elapsed+float(nombre%10)*.027
			nombre+=1
	activations.append(nombre)

func order_goal(u,p:Vector3)->Vector3:
	if u is SOLDAT:return u.position
	if p.z>=28. or p.y>17.:return Vector3(0,0,26)
	return trajets.cap(u.position,p)

func ralliement(u)->Vector3:
	var p:Vector3=game.walker.position
	if p.y>17.:return Vector3(0,5.75,-140)
	if p.z>=28.:p=Vector3(0,0,25)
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
	return p+Vector3(u.flanc,0,-1.-float(u.index%3))

func guide(p:Vector3)->Vector3:
	if p.z>=28. or p.y>17.:return destination
	if stage>=5 and p.z>22.:return Vector3(0.,0.,38.)
	if elapsed>=point_suivant:
		guide_auto=trajets.cap(p,destination)
		point_suivant=elapsed+.27
	return guide_auto

func ennemis()->Array:
	return units.filter(func(u):return is_instance_valid(u) and not u.allied and not u.escaped and u.health>0. and u!=duel_boss() and not u.get("attend"))

func duel_boss():
	return duel121l.boss if is_instance_valid(duel121l) else null

func marquer(but:Vector3,titre:String):
	destination=but
	waypoint=guide(game.walker.position)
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

func completer(nombre:int):
	var manque:=mini(SECONDE-nombre,reserve_bis)
	if manque<=0:return
	for u in garnison:
		if manque<=0:break
		if u.attend and u.get_meta("section_bis")==2:
			u.attend=false
			u.prochain=elapsed
			reserve_bis-=1
			if u.health>0. and not u.escaped and not u.allied:manque-=1
	manque=mini(manque,reserve_bis)
	for cote in [1,0]:
		for place in postes[cote]:
			if manque<=0:break
			if not poste_libre(place):continue
			defenseur(place,2,false)
			manque-=1
			reserve_bis-=1
	rappels+=1
	cadence=2.2

func appui():
	if appels_amis>=2:return
	if appels_amis==1 and reserve_bis>RESERVE/2:return
	for i in 4:
		var place:Vector3=trajets.point(trajets.proche(game.walker.position+Vector3((i-1.5)*1.6,0,7)))
		var ami=spawn(place,true)
		ami.configure_role("medic" if i==0 else "commando")
		ami.set_meta("escorte121n",units.size())
	appels_amis+=1
	say("Renforts • trois commandos et un médecin")

func progression(dt:float):
	var p:Vector3=game.walker.position
	if stage<=2:
		preparer_front()
		if stage<2:
			super.mission_step(dt)
			return
		if battle.charge_clock>=0.:attente_percee+=dt
		# La porte ne doit pas bloquer si la présence du joueur empêche les sorties.
		autorise_entree=effectif>=PREMIERE+SECONDE+AVANCE and (battle.charge>=40 or attente_percee>=30.)
		if not autorise_entree:
			objective="Tiens les marches • "+battle.status()
			marquer(Vector3(0,0,46),"MARCHES")
			return
		if not entered or p.z>=28.:
			objective="Franchis la porte du Temple"
			marquer(Vector3(0,0,25),"TEMPLE")
			return
		stage=3
		mobiliser(0)
	var restants:=ennemis()
	if stage==3 and not restants and not conversion_temporaire():
		stage=4
		mobiliser(1)
		appui()
		restants=ennemis()
		cadence=2.2
	if stage==4:
		cadence-=dt
		if cadence<=0. and reserve_bis>0 and restants.size()<SECONDE:
			completer(restants.size())
			appui()
			restants=ennemis()
		if not restants and reserve_bis==0 and not conversion_temporaire():
			gallery.ouvrir()
			trajets.verrouiller(false)
			say("Temple sécurisé • étage accessible par les escaliers du fond")
			stage=5
	if stage in [3,4]:
		objective="Escouade %d • %d hostiles"%[stage-2,restants.size()]
		if stage==4:objective+=" • %d renforts disponibles"%reserve_bis
		if restants:marquer(proche(restants).position,"GARDE")
		elif conversion_temporaire():objective="Attends la fin du ralliement temporaire"
		else:marquer(Vector3(0,0,-76),"RENFORTS")
		return
	if stage==5:
		gallery.changer_etage()
		p=game.walker.position
		if p.y>17.:
			objective="Étage historique • sortie par le seuil turquoise"
			marquer(PLAN.HAUT+Vector3(0,0,24),"SORTIE")
			return
		objective="Retourne sur le parvis par la nef"
		marquer(Vector3(0,0,36),"PARVIS")
		if p.z<32. or p.z>=49. or absf(p.x)>20.:return
		stage=6
		duel121l=DUEL.new()
		duel121l.decalage=Vector3(-30,-5.75,78)
		add_child(duel121l)
		duel121l.ouvrir(self,preload("res://origine119/play/Adversaire121L.gd").new(),dt)
		return
	if stage==6:
		duel121l.avancer(dt)
		destination=duel121l.boss.position
		waypoint=destination
		if duel121l.vaincu():
			objective="Parvis sécurisé"
			end(true)

func mission_step(dt):
	if finished or frozen:return
	if game.pro_hp<=0.:
		end(false)
		return
	if not game.actions.moving or game.enemies_static():return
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
	return stage==6 and super.securise121k() and ennemis().is_empty() and not conversion_temporaire()

func enregistrer121k():
	var etat:=ConfigFile.new()
	if FileAccess.file_exists(SAVE) and etat.load(SAVE)!=OK:
		say("Progression illisible • sauvegarde conservée")
		return
	etat.set_value("missions","v188bis",int(etat.get_value("missions","v188bis",0))+1)
	if etat.save(SAVE+".tmp188bis")==OK and DirAccess.rename_absolute(SAVE+".tmp188bis",SAVE)==OK:progress=etat
	else:say("Sauvegarde impossible")

func orienter_bis(ici:Vector3,but:Vector3,choix:Vector3)->Vector3:
	if ici.z>=28. or ici.y>17.:return choix
	# La décision et l'allure restent celles du pilote. Seul le détour est guidé.
	if choix.is_zero_approx() or (but-ici).slide(Vector3.UP).length_squared()<9.:return choix
	var cap:Vector3=trajets.cap(ici,but)
	var voie:Vector3=(cap-ici).slide(Vector3.UP)
	if voie.length_squared()<.09:return choix
	return voie.normalized()*choix.length()

func effectifs_bis()->Array:
	if not entered:return game.guards
	return units.filter(func(u):return not u.get("attend"))
