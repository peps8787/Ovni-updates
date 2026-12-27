extends "res://ovni/Corps70.gd"

const Profil=preload("res://characters/zt/01_decide_personnalite.gd")
var savoir=preload("res://ovni/Competences107.gd").new()
var trace=preload("res://characters/zt/03_memoire_ennemi.gd").new()
var rythme=preload("res://ovni/Chronos60.gd").new()
var lame=preload("res://powers/Sabre.gd").new()
var base107:Vector3
var poste:Vector3
var action:="halte"
var menace
var energie:=100.
var epargne:=false
var pacifique:=false
var epuisee:=false
var danger:=false
var tete:=-1
var rotation_tete:=Quaternion.IDENTITY
var correction:=false
var azimut:=0.
var latere:=Vector3.ZERO
var detour:=0.
var boucle:=0
var cible_arc
var frappe:=false
var alerte:=0.
var cycle:=0.
var sauvegarde:=0.
var vu:={}
var essais:={}
var tactique:=""
var avance:=.18
var tempo:=0.
var prochain_contact:=0.
var preference:="Auto"
var pistolet:=Node3D.new()
var coups107:=0
var zone_tir:=false
var appui
var cahier=preload("res://ovni/Exercice107.gd").new()
var conclu:=false
var observation109=preload("res://ovni/Observation109.gd").new()
var vie:=100.
var degats_recents:=0.
var touche_depuis:=0.
var menace_id:=0
var derniere_cible:=Vector3.ZERO
var estimation:=Vector3.ZERO
const ORDRES={
	"suis moi":"Suivre","suit moi":"Suivre","viens avec moi":"Suivre","reste avec moi":"Suivre",
	"attends":"Attendre","attends moi ici":"Attendre","reste ici":"Attendre","attend":"Attendre","arrete toi":"Attendre",
	"protege moi":"Protéger","couvre moi":"Protéger","defends cette position":"Défendre","defends ici":"Défendre",
	"accompagne rex":"Rex","suis rex":"Rex","occupe toi des ennemis qui nous menacent":"Menaces",
	"occupe toi des ennemis":"Menaces","attaque les ennemis":"Menaces","ne combats pas reste discrete":"Discrète",
	"ne combats pas":"Discrète","reste discrete":"Discrète","ne te bats pas":"Discrète","economise ton energie":"Économiser",
	"retourne a la base":"Base","retour a la base":"Base","reviens a la base":"Base",
	"fais ce que tu juges necessaire":"Libre","fais ce que tu veux":"Libre","explore":"Libre","libre":"Libre",
	"patrouille":"Patrouille","patrouille ici":"Patrouille","observe":"Observer","salue":"Saluer","fais coucou":"Saluer",
	"reprends le combat":"Autoriser","combat autorise":"Autoriser","energie normale":"Normal","propose une tactique":"Conseil"
}

func lier(g,p):
	super.lier(g,p)
	base107=global_position
	poste=base107
	tete=alina.sk.find_bone("CC_Base_Head_038")
	appui=jeu.manual.get("soutien188")
	if appui:
		appui.corps107=weakref(self)
		vie=appui.vie107
		appui.exercice107={}
		appui.copie107=""
	add_child(pistolet)
	pistolet.name="PistoletAlina"
	jeu.manual.box(pistolet,Vector3(0,.01,0),Vector3(.048,.15,.062),Color("232638")).rotation.x=-.19
	jeu.manual.box(pistolet,Vector3(0,.089,-.095),Vector3(.073,.075,.29),Color("59697f"))
	jeu.manual.box(pistolet,Vector3(0,.09,-.26),Vector3(.05,.05,.083),Color("171b25"))
	jeu.manual.box(pistolet,Vector3(0,.13,-.1),Vector3(.026,.012,.19),Color("55e4f4"),true)
	add_child(lame)
	lame.arm.hide()
	lame.manuel(true)
	lame.flash.hide()
	ranger()

# Emprunt en lecture seule du classement MAPCL, jamais dans la boucle physique.
func associer107(d):
	var n=d.compte95
	var absents=d.absentes96
	var lignes=d.classement96("anticipation obstacle protection repli garde escouade formation precision pistolet tir sabre","GDScript Godot 4",[])
	d.compte95=n
	d.absentes96=absents
	savoir.liens.clear()
	avance=.18
	for f in lignes:
		var x=f.x
		if d.total92(x,"rechute")>d.total92(x,"repris"):continue
		var mots:Dictionary=d.indexer96(x).poids
		for mot in mots:
			if str(mot).begins_with("anticip"):
				avance=.30
				savoir.liens.anticipation=1.
			elif mot in ["precision","pistolet","tir"]:savoir.liens.pistolet=2.
			elif str(mot).begins_with("protec") or mot in ["garde","gardien","formation","escouade"]:savoir.liens.garde=2.
			elif mot=="repli":savoir.liens.repli=2.
			elif mot=="encerclement":savoir.liens.assaut=1.

# Escouade d'observation. Aucun changement permanent sur les soldats.
var auto108:=true
var pause108:=0.
var point108:=Vector3.INF
var prochain108:=0.
var interieur108:=false
var groupe108:=[null,null,null,null,null]
var cibles108:=[Vector3.INF,Vector3.INF,Vector3.INF,Vector3.INF,Vector3.INF]
var suivis108:=[false,false,false,false,false]
var effectif108:=0
var plan108:=""

func bilan108()->String:
	if not auto108:return "Escouade désactivée."
	if effectif108==0:return "Escouade auto • reste immobile au sol 1,5 s en combat libre avec des alliés disponibles."
	return "Escouade d’Alina • %d/5 • %s"%[effectif108,plan108]

func rendre108():
	observation109.ordonne=false
	point108=Vector3.INF
	pause108=0.
	prochain108=0.
	if effectif108>0:
		groupe108.fill(null)
		cibles108.fill(Vector3.INF)
		suivis108.fill(false)
		effectif108=0
		plan108=""

func autorisee108()->bool:
	return auto108 and appui!=null and not suspendue and not jeu.duo.actif and not jeu.manual.frozen and not jeu.manual.finished and jeu.manual.order<2 and not jeu.actions.spectator and not jeu.jet_on and jeu.player_height<.08 and not jeu.manual.soutien188.pilote and permis()

func recrutable108(u)->bool:
	var op=jeu.manual
	return disponible(u) and op.available(u) and op.leader_id(u)==0 and not u.is_general and u.get("title")!="IO" and not op.called(u) and not u.story_survival() and u.index!=-4 and u.role!="medic" and not u.has_meta("secours188")

# Une destination temporaire, consommée par le déplacement habituel.
func objectif108(u)->Vector3:
	if effectif108==0:return Vector3.INF
	var i:=groupe108.find(u)
	if i<0 or not autorisee108() or not recrutable108(u):return Vector3.INF
	if interieur108!=jeu.manual.entered:return Vector3.INF
	suivis108[i]=cibles108[i].is_finite()
	if suivis108[i] and not observation109.ordonne:observation109.poste(self,i)
	return cibles108[i]

func commander108(dt:float):
	if not autorisee108():
		rendre108()
		return
	var p:Vector3=jeu.walker.global_position
	if not point108.is_finite() or p.distance_squared_to(point108)>.16 or interieur108!=jeu.manual.entered:
		rendre108()
		point108=p
		interieur108=jeu.manual.entered
	pause108+=dt
	if pause108<1.5:return
	prochain108-=dt
	if prochain108>0.:return
	prochain108=.5
	var op=jeu.manual
	var liste:Array=op.units if interieur108 else jeu.guards
	var avant:=effectif108
	effectif108=0
	for i in 5:
		var u=groupe108[i]
		if is_instance_valid(u) and u.health<=0.:observation109.perte(self,i,avant)
		if not recrutable108(u) or u not in liste or global_position.distance_squared_to(u.global_position)>900.:
			groupe108[i]=null
		else:
			effectif108+=1
			if suivis108[i]:
				cahier.mesures108+=1
				if plat(u.global_position-cibles108[i]).length_squared()<=9.:cahier.proches108+=1
		suivis108[i]=false
		cibles108[i]=Vector3.INF
	if effectif108<5:
		# Une seule passe, au plus cinq candidats classés par distance.
		var proches:=[]
		var distances:=[]
		for u in liste:
			if not is_instance_valid(u) or not u.allied or u in groupe108:continue
			var d2:=global_position.distance_squared_to(u.global_position)
			if d2>576. or (interieur108 and absf(u.global_position.y-global_position.y)>3.) or not recrutable108(u):continue
			var j:=distances.bsearch(d2,false)
			if j>=5-effectif108:continue
			distances.insert(j,d2)
			proches.insert(j,u)
			if proches.size()>5-effectif108:
				proches.pop_back()
				distances.pop_back()
		for u in proches:
			groupe108[groupe108.find(null)]=u
			effectif108+=1
	if effectif108==0:
		plan108=""
		observation109.ordonne=false
		return
	var axe:=Vector3.FORWARD
	if hostile(menace):
		var direction108:=plat(menace.global_position-global_position)
		if direction108.length_squared()>.01:axe=direction108.normalized()
	var cote:=axe.cross(Vector3.UP)
	var ancien:=plan108
	plan108="couverture" if action=="repli" or vie<35. else ("flancs" if action=="assaut" else "protection")
	var ecart:=1.35 if global_position.z>28. and global_position.z<49. else (2.65 if plan108=="flancs" else 2.)
	for i in 5:
		if not is_instance_valid(groupe108[i]):continue
		var rang:=float(i-2)
		var profondeur:=2.8-absf(rang)*.9
		if plan108=="flancs":profondeur=1.+absf(rang)
		if plan108=="couverture":profondeur=3.8-absf(rang)*.35
		var cible:=global_position+axe*profondeur+cote*rang*ecart
		if not autorise(cible) or (interieur108 and cible.z>27.) or (not interieur108 and cible.z<28.):continue
		if op.blocked(global_position+Vector3.UP,cible+Vector3.UP):continue
		cibles108[i]=cible
	cahier.pic108=maxi(cahier.pic108,effectif108)
	if ancien!=plan108:
		observation109.ordonne=false
		cahier.plans108[plan108]+=1
	if avant==0 or (avant<5 and effectif108==5):jeu.actions.hint(bilan108())

func ordre107(t:String,brut:String)->String:
	var mot:=t.trim_prefix("alina ").trim_prefix("chronos ").trim_suffix(" s il te plait").trim_suffix(" stp")
	if mot in ["escouade auto","escouade on","commande 5 soldats","commande cinq soldats","prends une escouade"]:
		auto108=true
		return bilan108()
	if mot in ["escouade off","libere l escouade","libere ton escouade"]:
		auto108=false
		rendre108()
		return bilan108()
	if mot in ["escouade","bilan escouade","ton escouade"]:return bilan108()
	var armes:={"sabre":"Sabre","prends ton sabre":"Sabre","pistolet":"Pistolet","prends ton pistolet":"Pistolet","arme auto":"Auto","armes auto":"Auto"}
	if armes.has(mot):
		preference=armes[mot]
		ranger()
		decision=0.
		return "Arme • "+preference+(" • combat toujours interdit" if pacifique else " • ordre "+autonomie)
	var mode:String=ORDRES.get(mot,"")
	if vie<=0. and mode!="":return "Je suis à terre. Mes actions sont arrêtées."
	if mode.is_empty():
		var rx:=RegEx.new()
		rx.compile("^(?:(?:alina|chronos)[, ]+)?(?:va en|rejoins le point|rejoins la position) +(-?[0-9]{1,3}(?:[.][0-9]{1,2})?) +(-?[0-9]{1,3}(?:[.][0-9]{1,2})?)[.!]?$")
		var m:=rx.search(brut.strip_edges().to_lower())
		if not m:return ""
		var point:=Vector3(m.get_string(1).to_float(),global_position.y,m.get_string(2).to_float())
		if not sur_carte(point):return "Point hors de la zone. Je garde mon ordre."
		demander("Point")
		poste=point
	elif mode=="Conseil":return savoir.suggestion()
	elif mode=="Économiser":epargne=true
	elif mode=="Normal":epargne=false
	elif mode=="Autoriser":pacifique=false
	elif mode=="Discrète":
		pacifique=true
		demander("Suivre")
	else:demander(mode)
	decision=0.
	if mode=="Saluer":return "Je te salue."
	return "Ordre • "+autonomie+(" • sans combat jusqu’à « Reprends le combat »" if pacifique else "")+(" • économie" if epargne else "")+(" • en pause" if suspendue else "")

func demander(mode:String,temporaire:=false):
	if rendu or (temporaire and (autonomie!="Libre" or pacifique or epargne)):return
	if mode not in ["Libre","Suivre","Attendre","Observer","Saluer","Protéger","Défendre","Rex","Menaces","Base","Patrouille","Point"]:return
	ranger()
	menace=null
	trace.forget()
	essais.clear()
	latere=Vector3.ZERO
	detour=0.
	blocage=0.
	direction=Vector3.ZERO
	velocity=Vector3.ZERO
	decision=0.
	geste=0.
	if mode=="Saluer":
		geste=4.8
		return
	autonomie=mode
	intention_fin=9. if temporaire else 0.
	poste=base107 if mode=="Base" else global_position
	boucle=0
	pause=0.
	objectif=poste

func restaurer_tete():
	if correction and is_instance_valid(alina) and is_instance_valid(alina.sk):
		alina.sk.set_bone_pose_rotation(tete,rotation_tete)
	correction=false

func _notification(what):
	if what==NOTIFICATION_PAUSED and is_instance_valid(lame) and is_instance_valid(pistolet):
		ranger()
		restaurer_tete()

func quitter():
	if rendu:return
	rendre108()
	ranger()
	restaurer_tete()
	savoir.enregistrer()
	if appui and appui.active107()==self:appui.corps107=null
	super.quitter()

func _exit_tree():
	savoir.enregistrer()

func ranger():
	pistolet.hide()
	lame.hide()
	lame.set_process(false)
	lame.elapsed=1.
	cible_arc=null
	frappe=false

func disponible(u)->bool:
	return is_instance_valid(u) and not u.is_queued_for_deletion() and u.has_method("story_survival") and u.is_visible_in_tree() and u.health>0. and not u.escaped and not u.deploying and not u.suspended and not u.get("ragdoll")

func hostile(u)->bool:
	return disponible(u) and not u.allied and not u.story_survival() and u!=jeu.actions.held and u!=jeu.actions.pull_target and u!=jeu.io.pull_target

func permis()->bool:
	return vie>0. and not rendu and not pacifique and geste<=0. and autonomie in ["Protéger","Défendre","Rex","Menaces","Libre"] and jeu.actions.moving and not jeu.enemies_static() and not jeu.manual.visite92 and not jeu.manual.bubble_held and jeu.pro_hp>0.

func plat(v:Vector3)->Vector3:
	return Vector3(v.x,0,v.z)

func degage(u)->bool:
	return not jeu.manual.blocked(global_position+Vector3.UP*1.1,u.centre())

func analyser(centre:Vector3,dt:float)->Vector2i:
	var nombre:=Vector2i.ZERO
	var meilleur:=INF
	var cible=null
	for groupe in [jeu.guards,jeu.manual.units]:
		for u in groupe:
			if not is_instance_valid(u) or u.global_position.distance_squared_to(centre)>225. or not disponible(u):continue
			if u.allied:
				nombre.x+=1
				continue
			if not hostile(u):continue
			var d:float=u.global_position.distance_to(centre)
			var moi:float=u.global_position.distance_to(global_position)
			if moi>19. or (autonomie=="Défendre" and d>6.):continue
			nombre.y+=1
			var note:=d+.35*moi-(.75 if u==menace else 0.)
			if note<meilleur and degage(u):
				meilleur=note
				cible=u
	if cible!=menace:ranger()
	menace=cible
	estimation=Vector3.ZERO
	if cible:
		if menace_id==cible.get_instance_id():
			estimation=plat((cible.global_position-derniere_cible)/maxf(.05,dt)).limit_length(5.)*avance
		menace_id=cible.get_instance_id()
		derniere_cible=cible.global_position
		trace.observe_enemy(derniere_cible)
		if meilleur<7. and alerte<=0.:
			jeu.actions.hint("Alina • Menace proche, %.0f m"%centre.distance_to(derniere_cible))
			alerte=6.
	else:menace_id=0
	return nombre

# On observe une variation mesurable. Aucun crédit de victoire par simple
# proximité, aucune modification des ordres de Rex, IO ou PRO.
func temoins(rex):
	var suite:={}
	if rex:
		var commande=jeu.actions.command_ai.allies.rex
		var but:Vector3=jeu.actions.command_ai.destination(rex)
		var ecart:float=rex.global_position.distance_to(but)
		if vu.has("Rex") and vu.Rex.id==rex.get_instance_id() and vu.Rex.ordre==commande.order and vu.Rex.but.distance_to(but)<.5:
			if absf(ecart-vu.Rex.d)>.35:savoir.resultat("Rex",ecart<vu.Rex.d)
		suite.Rex={"id":rex.get_instance_id(),"ordre":commande.order,"but":but,"d":ecart}
	for nom in ["IO","PRO"]:
		var actif:bool=jeu.io.enabled if nom=="IO" else jeu.pro_mode
		if not actif:continue
		var hp:float=jeu.io.hp if nom=="IO" else jeu.pro_hp
		var recul:bool=jeu.io.retreating if nom=="IO" else jeu.pro_retreat
		if vu.has(nom) and vu[nom].recul and hp!=vu[nom].hp:savoir.resultat(nom,hp>vu[nom].hp)
		suite[nom]={"hp":hp,"recul":recul}
	vu=suite

func choisir():
	choix+=1
	regard()
	var temps:=tempo
	tempo=0.
	var joueur:Vector3=jeu.walker.global_position
	var rex=jeu.get_rex() if cycle<=0. or autonomie=="Rex" else null
	if not disponible(rex) or not rex.allied:rex=null
	if cycle<=0.:
		cycle=1.
		temoins(rex)
	var centre:=joueur
	if autonomie=="Défendre":centre=poste
	if autonomie=="Rex" and rex:centre=rex.global_position
	savoir.zone="parvis" if position.z>79. else "marches" if position.z>38. else "hall"
	cahier.noter("perception",savoir.zone)
	if savoir.liens.has("anticipation") and menace:cahier.noter("anticipation",savoir.zone)
	if appui and permis() and not jeu.duo.actif and (autonomie!="Rex" or rex):appui.soutien107(jeu.manual,self)
	var nombre:=Vector2i.ZERO
	if permis() and (autonomie!="Rex" or rex):
		nombre=analyser(centre,temps)
	else:
		menace=null
		trace.forget()
	decision=clampf(rythme.cadence(nombre.x,nombre.y,.145,Engine.get_frames_per_second()<28),.125,.23)
	danger=jeu.actions.command_ai.sense.jedi_danger(minf(vie,jeu.pro_hp),maxf(degats_recents,jeu.pro_recent_damage),nombre.y,nombre.x)
	tactique=Profil.decide(nombre.x+1,nombre.y,energie/100.,1. if danger else .15,"stratege")
	if energie<(24. if epargne else 13.):epuisee=true
	if energie>=45.:epuisee=false
	var offres:={"trajet":0}
	if geste>0. or autonomie in ["Attendre","Observer"] or (autonomie=="Rex" and not rex):
		offres={"halte":0}
	elif vie<=22. and menace and autonomie!="Défendre":
		offres={"repli":0}
	elif epuisee:
		offres={"repli":0} if menace and global_position.distance_to(menace.global_position)<4. else {"repos":0}
	elif menace:
		var proche:bool=menace.global_position.distance_to(centre)<4.
		offres.garde=5 if (danger or autonomie=="Protéger") else 0
		if not epargne or proche or global_position.distance_to(menace.global_position)<2.:
			offres.assaut=(9 if autonomie=="Menaces" else 0)+(5 if tactique=="ATTACK" else 0)+(8 if proche else 0)
		if tactique=="RETREAT" and not proche and autonomie!="Défendre":offres.repli=0
	elif autonomie=="Rex":offres.rex=0
	elif trace.remembers_enemy() and trace.confidence>.78:offres.veille=0
	action=savoir.elire(offres)
	observation109.decision(self,nombre)
	cahier.noter(action,savoir.zone)
	zone_tir=false
	if menace and action in ["assaut","garde"]:
		var portee:=global_position.distance_to(menace.global_position)
		var seuil:=4.6-.15*float(savoir.contextes.get(savoir.zone+"/pistolet",0))-.25*float(savoir.liens.get("pistolet",0))
		zone_tir=preference=="Pistolet" or (preference=="Auto" and portee>seuil and not (action=="garde" and autonomie=="Protéger" and portee<7.))
	var rayon:=.36
	var but:=global_position
	intention=action
	match action:
		"halte":
			intention="Saluer" if geste>0. else ("Rex indisponible" if autonomie=="Rex" else "En attente")
		"repos":intention="Reprendre des forces"
		"veille":
			intention="Surveiller le dernier contact"
			orienter_vers(trace.last_enemy_position,temps)
		"repli":
			var recul:=plat(global_position-menace.global_position).normalized()
			if recul.is_zero_approx():recul=Vector3.BACK
			but=global_position+recul*3.+plat(centre-global_position).limit_length(1.3)
			intention="Repli"
		"assaut","garde":
			var vers:Vector3=menace.global_position+estimation
			if action=="garde":
				but=centre+plat(vers-centre).limit_length(1.55)
				intention="Interposition"
				rayon=.38
			else:
				but=vers
				rayon=1.18
				intention="Interception"
			if autonomie=="Défendre":but=poste+plat(but-poste).limit_length(3.)
			if autonomie=="Rex":but=centre+plat(but-centre).limit_length(4.)
			if zone_tir and (action=="assaut" or plat(but-global_position).length()<=rayon):
				but=global_position
				intention="Pistolet"
			elif not zone_tir and global_position.distance_to(menace.global_position)<=1.53:
				but=global_position
				intention="Sabre"
			if plat(but-global_position).length()<=rayon:orienter_vers(vers,temps)
		"rex":
			but=centre+Vector3(1.65,0,1.3)
			if centre.z>=49. and global_position.z>=49.:
				but=centre+(jeu.jedi_support_goal(global_position,but)-centre).limit_length(3.)
			rayon=1.1
			intention="Escorte de Rex"
		"trajet":
			match autonomie:
				"Base","Point","Défendre":
					but=poste
					intention="Rejoindre le poste"
				"Patrouille":
					var delta109:Vector3=[Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT,Vector3.BACK][boucle]*3.
					but=poste+delta109
					if not sur_carte(but) or plat(but-global_position).length()<.7 or detour>5.:
						boucle=(boucle+1)%4
						detour=0.
					intention="Patrouille"
				_:
					but=joueur
					rayon=2.15 if autonomie=="Suivre" else 1.8
					if autonomie=="Libre" and plat(joueur-global_position).length()<4.:
						but=joueur+Vector3(1.65,0,-1.7)
						rayon=.85
					intention="Te suivre"
	if action not in ["assaut","garde"]:ranger()
	if not essais.is_empty() and essais.t<=0.:
		var gain:float=essais.d-plat(essais.p-global_position).length()
		savoir.resultat(essais.k,gain>.15)
		if gain<=.15:observation109.noter("trajet",self,{"gain_cm":roundi(gain*100),"but":essais.k})
		essais.clear()
	objectif=but
	var longueur:=plat(but-global_position).length()
	if longueur<=rayon:
		latere=Vector3.ZERO
		direction=Vector3.ZERO
		detour=0.
		blocage=0.
		if action=="trajet" and autonomie in ["Base","Point","Défendre"]:intention="Poste atteint"
		if not essais.is_empty():
			if plat(essais.p-global_position).length()<rayon+.1:savoir.resultat(essais.k,true)
			essais.clear()
		return
	if longueur>5. and not epargne and not epuisee:intention="Te rejoindre"
	elif intention=="Te suivre":intention="Accompagner"
	direction=chemin(but,temps)
	# Freiner en approchant du point, même quand les perceptions sont espacées.
	direction*=minf(1.,(longueur-rayon*.75)/maxf(.1,decision*2.45))
	if essais.is_empty():
		essais={"d":longueur,"p":but,"k":"detour" if latere!=Vector3.ZERO else action,"t":.85}

func orienter_vers(point:Vector3,temps:float):
	var vers:=plat(point-global_position)
	if not vers.is_zero_approx():cap=lerp_angle(cap,atan2(vers.x,vers.z),minf(.86,temps*5.))
	yeux=false

func autorise(p:Vector3)->bool:
	return sur_carte(p) and not (p.z<39. and position.z>=39. and jeu.manual.flux and not jeu.manual.flux.ia_active)

func chemin(but:Vector3,dt:float)->Vector3:
	var ici:=global_position
	if ici.z>79. and but.z<=79. and absf(ici.x)>14.:but=Vector3(signf(ici.x)*11.,ici.y,81.)
	if ici.z>=38. and but.z<38. and absf(ici.x)>3.4:but=Vector3(0,ici.y,40.)
	elif ici.z<=28. and but.z>28. and absf(ici.x)>3.4:but=Vector3(0,ici.y,26.)
	elif ici.z>=28. and ici.z<=38.:but=Vector3(0,ici.y,27. if but.z<28. else 39.) if (but.z<28. or but.z>38.) else but
	var v:=plat(but-ici)
	var course:=v.normalized()*minf(2.15,v.length())
	var contact:=KinematicCollision3D.new()
	if blocage>.48 or detour>7.:
		observation109.noter("blocage",self,{"blocage_ms":roundi(blocage*1000),"detour_ms":roundi(detour*1000)})
		cote=-cote
		latere=Vector3.ZERO
		blocage=0.
		detour=0.
	if test_move(global_transform,course+Vector3.UP*(sol(ici+course)-dernier_sol),contact):
		var n:=plat(contact.get_normal()).normalized()
		if latere.is_zero_approx() or absf(latere.dot(n))>.8:
			latere=n.cross(Vector3.UP)
			if latere.dot(v)<-.05 or (absf(latere.dot(v))<=.05 and cote<0.):latere=-latere
		detour+=dt
		if autorise(ici+latere*1.12):return voie(latere)
	else:
		latere=Vector3.ZERO
		detour=0.
	return voie(v)

func avancer_pose(dt:float,longueur:float):
	restaurer_tete()
	super.avancer_pose(dt,longueur)
	if geste>0.:return
	var sk:Skeleton3D=alina.sk
	var proche:bool=is_instance_valid(menace) and action in ["assaut","garde"] and permis()
	var vue:Vector3=menace.global_position if proche else jeu.walker.global_position
	var vec:=plat(vue-global_position)
	if tete>=0:
		rotation_tete=sk.get_bone_pose_rotation(tete)
		var ecart:=wrapf(atan2(vec.x,vec.z)-cap,-PI,PI)
		azimut=move_toward(azimut,clampf(ecart,-.68,.68) if absf(ecart)<2.4 else 0.,dt*3.)
		sk.set_bone_pose_rotation(tete,rotation_tete*Quaternion(Vector3.UP,azimut))
		correction=true
	if not proche or not hostile(menace) or energie<5.:
		if lame.visible or pistolet.visible:ranger()
		return
	if zone_tir:
		if lame.visible:ranger()
		viser107(sk)
		return
	pistolet.hide()
	if not lame.visible:
		lame.show()
		lame.set_process(true)
	lame.advance(dt)
	var axe:=Vector3(sin(cap),0,cos(cap))
	if vec.length()<=1.93 and axe.dot(vec.normalized())>.72 and energie>=13. and prochain_contact<=0. and degage(menace) and lame.swing():
		cible_arc=menace
		frappe=false
		energie-=9.
		prochain_contact=.72 if epargne else .55
	var bras=alina.bras[1]
	var inv:Basis=sk.global_basis.inverse()*alina.global_basis
	var lateral:float=sin(lame.angle_at(lame.elapsed))*.52
	alina.orienter(bras[0],bras[1],inv*Vector3(.32+lateral,-.62,.68).normalized())
	alina.orienter(bras[1],bras[2],inv*Vector3(lateral,.17,1.).normalized())
	lame.rotation.y=cap+PI
	var poing:=sk.to_global(sk.get_bone_global_pose(bras[2]).origin)
	lame.global_position=poing-lame.global_basis*lame.base(lame.elapsed)
	var segment:Array=lame.world_blade(lame.elapsed)
	if cible_arc==menace and not frappe and lame.active_sweep() and vec.length()<=2.1:
		var point:Vector3=menace.centre()
		if Geometry3D.get_closest_point_to_segment(point,segment[0],segment[1]).distance_to(point)<.52 and degage(menace) and not jeu.manual.blocked(poing,point):
			frappe=true
			var pv:float=menace.health
			jeu.manual.slice_target(menace,poing,(point-poing).normalized(),12.,"Sabre Alina",-107)
			savoir.resultat("frappe",is_instance_valid(menace) and menace.health<pv)
			observation109.arme(self,"frappe",is_instance_valid(menace) and menace.health<pv)
	if not frappe and cible_arc!=null and lame.previous_elapsed<=.29 and lame.elapsed>.29:
		savoir.resultat("frappe",false)
		observation109.arme(self,"frappe",false)
		cible_arc=null
	if action=="garde" and energie>=8.:parer(dt,segment)

func parer(dt:float,segment:Array):
	var tirs:Array=jeu.actions.shots
	for i in range(tirs.size()-1,maxi(-1,tirs.size()-13),-1):
		var tir=tirs[i]
		if tir.returned or not is_instance_valid(tir.node) or not hostile(tir.source) or tir.left<=0.:continue
		var a:Vector3=tir.node.global_position
		if global_position.distance_squared_to(a)>16.:continue
		var b:Vector3=a+tir.direction*minf(tir.left,38.*dt)
		var points:=Geometry3D.get_closest_points_between_segments(a,b,segment[0],segment[1])
		if points[0].distance_to(points[1])>.37 or jeu.manual.blocked(segment[0],a):continue
		jeu.obo.release_object("tir",tir.node)
		tirs.remove_at(i)
		energie-=4.
		savoir.resultat("parade",true)
		observation109.noter("parade",self)
		return

func _physics_process(dt:float):
	if rendu:return
	if is_instance_valid(jeu) and is_instance_valid(jeu.manual) and jeu.manual.finished:conclure107()
	if not is_instance_valid(jeu) or not is_instance_valid(alina) or not is_instance_valid(jeu.manual) or not is_instance_valid(jeu.walker) or not is_instance_valid(jeu.duo) or jeu.manual.finished:
		quitter()
		return
	if jeu.duo.actif or jeu.manual.frozen or vie<=0.:rendre108()
	if jeu.duo.actif or jeu.manual.frozen:
		ranger()
		restaurer_tete()
		super._physics_process(dt)
		return
	if vie<=0.:
		alina.restaurer()
		alina.rotation=Vector3(-1.48,cap,0.)
		alina.global_position=global_position+Vector3.UP*.16
		return
	touche_depuis+=dt
	observation109.avancer(dt,self)
	degats_recents=maxf(0.,degats_recents-6.*dt)
	if appui and vie<100. and touche_depuis>4. and (appui.alina107.has(2) or appui.utilises.has(2)) and cycle<=0.:
		for med in appui.groupe(jeu.manual):
			if disponible(med) and med.allied and med.has_meta("secours188") and med.global_position.distance_to(global_position)<12.:
				var avant_soin109:=vie
				vie=minf(100.,vie+5.)
				observation109.noter("soin",self,{"avant":roundi(avant_soin109)})
				appui.vie107=vie
				break
	if not permis() and action in ["assaut","garde","repli"]:
		decision=0.
		ranger()
	cycle-=dt
	tempo+=dt
	sauvegarde+=dt
	if sauvegarde>=25.:
		sauvegarde=0.
		savoir.enregistrer()
	alerte-=dt
	prochain_contact-=dt
	if not essais.is_empty():essais.t-=dt
	trace.update(dt)
	var taux:=11. if direction.is_zero_approx() else (3. if epargne or epuisee else -1. if velocity.length()>3. else 1.)
	if lame.visible or pistolet.visible:taux=1.5
	energie=clampf(energie+dt*taux,0.,100.)
	super._physics_process(dt)
	commander108(dt)

func observation()->String:
	return super.observation()+" %d PV • "%ceili(vie)+"Ordre • "+autonomie+" • "+action+" • énergie "+str(roundi(energie))+" %"+(" • sans combat" if pacifique else "")+" • "+bilan108()

func en_travers(p:Vector3,a:Vector3,b:Vector3)->bool:
	return p.distance_to(Geometry3D.get_closest_point_to_segment(p,a,b))<.56

func visee_libre(a:Vector3,b:Vector3)->bool:
	if jeu.manual.blocked(a,b) or jeu.manual.blocked(global_position+Vector3.UP*1.1,a):return false
	if en_travers(jeu.walker.global_position+Vector3.UP*1.1,a,b):return false
	for groupe in [jeu.guards,jeu.manual.units]:
		for u in groupe:
			if is_instance_valid(u) and u!=menace and u.get("allied") and disponible(u) and en_travers(u.centre(),a,b):return false
	return true

func viser107(sk:Skeleton3D):
	var but:Vector3=menace.centre()
	var bras=alina.bras[1]
	var visee:Vector3=(but-(global_position+Vector3.UP*1.32)).normalized()
	if visee.dot(Vector3(sin(cap),0,cos(cap)))<.65:
		pistolet.hide()
		return
	var inv:=sk.global_basis.inverse()
	alina.orienter(bras[0],bras[1],inv*(visee-Vector3.UP*.43).normalized())
	alina.orienter(bras[1],bras[2],inv*(visee+Vector3.UP*.23).normalized())
	pistolet.global_position=sk.to_global(sk.get_bone_global_pose(bras[2]).origin)
	pistolet.look_at(but)
	pistolet.show()
	if prochain_contact>0. or energie<10.:return
	prochain_contact=.18
	var bouche:=pistolet.to_global(Vector3(0,.09,-.3))
	if not degage(menace) or not visee_libre(bouche,but):return
	var veteran:bool=appui!=null and appui.precision107>0.
	prochain_contact=(.28 if veteran else .64)*(1.5 if epargne else 1.)
	energie-=2. if veteran else 3.
	coups107+=1
	var touche:bool=(coups107*43+17)%100<(80 if veteran else 63)
	if not touche:
		var manque:=but+Vector3(.78,1.,0.)
		if visee_libre(bouche,manque):jeu.manual.trace(bouche,manque,Color.CYAN)
		savoir.resultat("pistolet",false)
		observation109.arme(self,"pistolet",false)
		return
	var pv:float=menace.health
	jeu.manual.trace(bouche,but,Color.CYAN)
	jeu.manual.bullet(menace,bouche,8. if veteran else 4.,-107,"Pistolet Alina")
	savoir.resultat("pistolet",is_instance_valid(menace) and menace.health<pv)
	observation109.arme(self,"pistolet",is_instance_valid(menace) and menace.health<pv)

func conclure107():
	if conclu or rendu:return
	conclu=true
	savoir.enregistrer()
	var copie:Dictionary=cahier.finir(savoir,jeu.manual.won)
	if jeu.manual.finished:observation109.finir(self,jeu.manual.won)
	if appui:
		appui.exercice107=copie
		if jeu.manual.get("hud"):jeu.manual.hud.queue_redraw()

# Un tir ennemi traverse la capsule, même en mode discret. La parade du
# sabre et le bouclier précèdent la perte de PV. Aucun changement de camp.
func intercepter107(u,a:Vector3,b:Vector3)->bool:
	if vie<=0. or rendu or suspendue or jeu.manual.finished or jeu.manual.frozen or jeu.duo.actif or not jeu.actions.moving or jeu.enemies_static():return false
	if global_position.distance_squared_to(a)>9. and a.distance_squared_to(b)<1.5:return false
	if not is_instance_valid(u) or u.allied or a.is_equal_approx(b):return false
	var torse:=global_position+Vector3.UP*1.05
	var croisement:=Geometry3D.get_closest_points_between_segments(global_position+Vector3.UP*.42,global_position+Vector3.UP*1.52,a,b)
	if croisement[0].distance_squared_to(croisement[1])>.34*.34 or jeu.manual.blocked(a,torse):return false
	if action=="garde" and lame.visible and energie>=8. and permis():
		var seg:Array=lame.world_blade(lame.elapsed)
		var pts:=Geometry3D.get_closest_points_between_segments(a,b,seg[0],seg[1])
		if pts[0].distance_to(pts[1])<.37:
			energie-=4.
			savoir.resultat("parade",true)
			observation109.noter("parade",self)
			return true
	cahier.noter("impact",savoir.zone)
	var avant109:=vie
	var distance109:=-1.
	if action=="assaut" and lame.visible and energie>=8. and permis():
		var lame109:Array=lame.world_blade(lame.elapsed)
		var points109:=Geometry3D.get_closest_points_between_segments(a,b,lame109[0],lame109[1])
		distance109=points109[0].distance_to(points109[1])
	var perte:=2. if appui and appui.protection>0. else 4.
	touche_depuis=0.
	degats_recents+=perte
	vie=maxf(0.,vie-perte)
	observation109.tir(self,avant109,distance109)
	if appui:appui.vie107=vie
	decision=0.
	if vie<=0.:
		direction=Vector3.ZERO
		velocity=Vector3.ZERO
		menace=null
		intention="À terre"
		ranger()
		restaurer_tete()
		jeu.actions.hint("Alina est à terre")
	return true
