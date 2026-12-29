extends RefCounted
# Pas de scénario révélé au réseau. Seuls les choix et résultats habituels
# du pilote alimentent ses poids. Ce carnet compte les événements en jeu.
const FICHIER="user://alina-vagues121k.json"
const DUREE=22.
const PAUSE=8.
const LIMITE=40
var actif:=true
var lecture_seule:=false
var historique:=[]
var numero:=0
var groupe:=[]
var fiche:={}
var diagnostic
var corps
var mode:=""
var delai:=0.
var controle:=0.
var equipe:=0.
var utilises:={}
var presents:={}
var recus:={}
var alertes:={}
var origine:=Vector3.ZERO
var acquis:=0
var lectures:=0
var avance:={}
var repli:={}
var action_precedente:=""
var cible_precedente:=0
var instant:=0.

func _init():
	if not FileAccess.file_exists(FICHIER):return
	var donnees=JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	if not donnees is Dictionary or donnees.get("format")!=1 or not donnees.get("vagues") is Array:
		lecture_seule=true
		return
	for f in donnees.vagues:
		if not f is Dictionary or not f.get("resume") is String or not f.has_all(["scene","mode","vague","menace","essai","fin","appris","secondes","pertes","pv_fin","tirs","impacts"]):
			lecture_seule=true
			return
	historique=donnees.vagues.slice(-LIMITE)
	actif=bool(donnees.get("actif",true))

func enregistrer():
	if lecture_seule:return
	var fichier:=FileAccess.open(FICHIER+".tmp",FileAccess.WRITE)
	if not fichier:
		lecture_seule=true
		return
	fichier.store_string(JSON.stringify({"format":1,"actif":actif,"vagues":historique}))
	fichier.flush()
	var ok:=fichier.get_error()==OK
	fichier.close()
	if not ok or DirAccess.rename_absolute(FICHIER+".tmp",FICHIER)!=OK:lecture_seule=true

func basculer():
	terminer("changement du réglage")
	actif=not actif
	enregistrer()

func exporter()->Dictionary:
	var etat:=ConfigFile.new()
	etat.load("user://progression5.cfg")
	return {"actif":actif,"lecture_seule":lecture_seule,"vagues":historique.duplicate(true),
		"en_cours":fiche.duplicate(true),"victoires_hangar":etat.get_value("missions","hangars121k",0),
		"alina_derniere_victoire":etat.get_value("missions","alina121k","inconnue")}

func resume()->String:
	var bilan:=exporter()
	var texte:="Hangar • %d victoire(s) depuis la 121k"%bilan.victoires_hangar
	if bilan.victoires_hangar>0:texte+=" • Alina "+str(bilan.alina_derniere_victoire)
	texte+="\nV188 • "+("5 adversaires contre Alina" if actif else "comparaison sans poursuite")
	if lecture_seule:texte+=" • carnet en lecture seule"
	if not fiche.is_empty():texte+=" • en cours, %d tirs dirigés"%fiche.tirs
	if historique.is_empty():texte+=" • en attente d’une vague"
	for ligne in historique.slice(-2):texte+="\n"+ligne.resume
	if historique.size()>=2:texte+=comparaison()
	return texte

func comparaison()->String:
	var fin:Dictionary=historique.back()
	if fin.fin!="durée atteinte":return "\nEssai écourté • comparaison sur 22 secondes en attente."
	for i in range(historique.size()-2,-1,-1):
		var avant:Dictionary=historique[i]
		if avant.fin!=fin.fin or avant.scene!=fin.scene or avant.mode!=fin.mode or avant.vague!=fin.vague or avant.essai!=fin.essai:continue
		var type:="même réglage" if avant.menace==fin.menace else ("OFF puis ON" if fin.menace else "ON puis OFF")
		return "\nSur 22 s (%s) • PV %d → %d • pertes %d → %d • résultats appris %d → %d"%[
			type,avant.pv_fin,fin.pv_fin,avant.pertes,fin.pertes,avant.appris,fin.appris]
	return "\nRejoue cette vague dans le même mode pour comparer."

func possible()->bool:
	if not is_instance_valid(diagnostic) or not diagnostic.ouvert60() or diagnostic.prive79:return false
	if not is_instance_valid(corps) or corps!=diagnostic.corps70 or corps.conclu or corps.rendu or corps.suspendue:return false
	if diagnostic.get_tree().paused or not diagnostic.presence70() or not corps.is_visible_in_tree():return false
	var jeu=corps.jeu
	if not is_instance_valid(jeu) or not is_instance_valid(jeu.get("manual")):return false
	var op=jeu.manual
	if not op.battle or not op.temple_v9 or op.visite92 or op.entered or op.finished or op.frozen or op.soutien188.pilote:return false
	if jeu.actions.spectator or op.has_meta(&"observation115") or jeu.duo.actif or jeu.walker.position.z<28.:return false
	return corps.autonomie==mode and corps.permis() and corps.neurones120!=null

func detacher():
	terminer("sortie ou STOP")
	if is_instance_valid(corps) and is_instance_valid(corps.jeu) and is_instance_valid(corps.jeu.get("actions")):
		corps.jeu.actions.pression121k=null
	corps=null
	diagnostic=null
	utilises.clear()
	delai=0.
	controle=0.

func suivre(d,dt:float):
	if not d.ouvert60() or d.prive79 or not d.presence70() or d.get_tree().get_meta("operation","")!="ztt":
		if diagnostic!=null:detacher()
		return
	if corps!=d.corps70:
		detacher()
		diagnostic=d
		corps=d.corps70
		mode=corps.autonomie
		if not is_instance_valid(corps.jeu.get("actions")) or not "pression121k" in corps.jeu.actions:
			detacher()
			return
		corps.jeu.actions.pression121k=self
	if not possible():
		if not fiche.is_empty():
			terminer("KO" if corps.vie<=0. else "pause ou changement de situation")
		mode=corps.autonomie
		return
	# Le but du joueur est mobile. La pause de recrutement et les contrôles
	# de zone, de disponibilité, de rappel et d'ordre restent ceux de 108.
	if corps.autorisee108() and corps.point108.is_finite() and not corps.interieur108:
		corps.point108=corps.jeu.walker.global_position
	delai=maxf(0.,delai-dt)
	controle-=dt
	if not fiche.is_empty():
		fiche.secondes+=dt
		equipe-=dt
		observer()
		if fiche.secondes>=DUREE:
			terminer("durée atteinte")
			return
	if controle>0.:return
	controle=.25
	# Repérer la navette porteuse pendant la descente. L'affectation
	# proprement dite attend que chaque passager soit opérationnel.
	for navette in corps.get_tree().get_nodes_in_group("rear_transports"):
		if not navette.has_meta("vague121k"):continue
		for place in navette.passengers:
			if is_instance_valid(place.unit) and not place.unit.has_meta("vague121k"):
				place.unit.set_meta("vague121k",navette.get_meta("vague121k"))
	if not fiche.is_empty():
		var restants:=0
		for u in groupe:
			if ordinaire(u):restants+=1
		fiche.restants=restants
		# La disparition du dernier poursuivant termine la poursuite.
		# Conserver la même durée d'observation que le témoin sans poursuite.
		if restants==0 and not groupe.is_empty():
			groupe=[]
			fiche.dispersion_s=fiche.secondes
			fiche.appris_avant_dispersion=maxi(0,corps.neurones120.observations-acquis)
			fiche.pv_dispersion=corps.vie
	elif delai<=0. and corps.jeu.actions.age>=2.:
		recruter()

func ordinaire(u)->bool:
	if not is_instance_valid(u) or u.allied or u.health<=0. or u.escaped or u.deserting or u.deploying or not u.is_visible_in_tree():return false
	if u.rank!=0 or u.is_general or u.is_rex or u.is_varek or u.royal_guard or u.role not in ["soldat","assault","heavy","commando"]:return false
	if u.has_meta("caporal41") or u.has_meta("fuite93") or u.has_meta("repli93") or u.has_meta("secours188") or u.story_survival():return false
	var ia=corps.jeu.actions.command_ai
	# orders est le tableau des destinations ordinaires de toute l'IA adverse.
	return not ia.escorts.has(u.index) and not ia.assaults.has(u.index)

func disponible(u)->bool:
	if not actif or u not in groupe or not possible() or not ordinaire(u):return false
	var t:float=corps.jeu.actions.age
	if u.suspended or u.ragdoll or u.rising>0. or u.held_until>t or u.fear_until>t or u.jet_height>0.:return false
	if u.get("pas_restant")!=null and (u.pas_restant>0. or u.deseq>0.):return false
	return u.position.z>=39. and corps.hostile(u)

func recruter():
	var lots:={}
	var serie:=-1
	var jeu=corps.jeu
	for u in jeu.guards:
		if not ordinaire(u) or u.suspended or u.ragdoll or u.position.z<39.:continue
		var cle:=int(u.get_meta("vague121k",0))
		if utilises.has(cle):continue
		if not lots.has(cle):lots[cle]=[]
		lots[cle].append(u)
		if lots[cle].size()>=5:serie=maxi(serie,cle)
	if serie<0:return
	utilises[serie]=true
	var candidats:Array=lots[serie]
	candidats.sort_custom(func(a,b):return a.position.distance_squared_to(corps.position)<b.position.distance_squared_to(corps.position))
	groupe=candidats.slice(0,5)
	var affectations:=[]
	for u in groupe:affectations.append(u.index)
	numero+=1
	origine=corps.global_position
	acquis=corps.neurones120.observations
	lectures=corps.neurones120.consultations
	var source:="Test188" if "origine119" in jeu.scene_file_path else ("Campagne" if jeu.get_tree().get_meta("collecte118",false) else "Temple")
	fiche={"scene":source,"vague":serie,"session":corps.observation109.journal_s.session,"mode":mode,
		"menace":actif,"affectes":5 if actif else 0,"indices":affectations,"essai":"aucun","ripostes_alina":0,"paires":[],"restants":5,"secondes":0.,"pv_depart":corps.vie,
		"tirs":0,"impacts":0,"parades":0,"ordres_recus":0,"pertes":0,"alertes":0,"ripostes":0,
		"indeterminees":0,"prises_cible":0,"replis":0,"eloignements":0,"couverts":0,"sans_degats":0,"alternances":0}
	if actif:jeu.manual.say("V188 • cinq adversaires poursuivent Alina")

func approche(u,normale:Vector3)->Vector3:
	if not disponible(u):return normale
	var but:Vector3=corps.global_position
	var ecart:Vector3=u.global_position-but
	if ecart.length_squared()<=100. and not corps.jeu.manual.blocked(u.centre(),but+Vector3.UP):return u.position
	var cote:=float(groupe.find(u)-2)
	return corps.jeu.actions.command_ai.constrain(but+Vector3(cote*1.6,0.,-4.))

func tirer(u)->bool:
	if not disponible(u):return false
	var a=corps.jeu.actions
	var but:Vector3=corps.global_position+Vector3.UP*1.05
	var distance:float=u.centre().distance_to(but)
	if distance>32. or corps.jeu.get_node("Projection").blocked(u.centre()+Vector3.UP*.38,but):return false
	if not a.command_ai.sense.ready_to_fire(u,-107,but,a.age):
		u.fire_at=a.age+.16
		return true
	u.salvo+=1
	var chance:=lerpf(85.,48.,smoothstep(2.,18.,distance))
	if (u.salvo*43+u.index*17)%100>=chance:but+=a.miss_offset(u,but,1.1)
	var avant:int=a.shots.size()
	a.spawn_bolt(u,but,null,0,false)
	if a.shots.size()>avant:
		a.shots.back().pression121k=numero
		fiche.tirs+=1
	return true

func intercepter(tir:Dictionary,a:Vector3,b:Vector3)->bool:
	if tir.pression121k!=numero or fiche.is_empty() or not possible() or not actif:return false
	if not is_instance_valid(tir.source) or tir.source.allied or tir.source not in groupe:return false
	var pv:float=corps.vie
	if not corps.intercepter107(tir.source,a,b):return false
	if corps.vie<pv:fiche.impacts+=1
	else:fiche.parades+=1
	return true

func couvrir(u,cible):
	if not possible():return cible
	return corps.tir_escouade121(u,cible,false)

func salve(u,v):
	# Appelé après la validation du projectile, jamais sur une simple intention.
	if fiche.is_empty() or not possible() or not corps.autorisee108():return
	if not u.allied and v.allied and v in corps.groupe108 and corps.recrutable108(v) and corps.hostile(u):
		if not corps.degage(u) or not corps.degage(v) or corps.global_position.distance_squared_to(u.global_position)>361.:return
		corps.retour115.soutien(u)
		var id:int=u.get_instance_id()
		if alertes.has(id):
			if alertes[id].ami!=v:alertes[id].ambigu=true
			return
		fiche.alertes+=1
		alertes[id]={"ami":v,"ennemi":u,"debut":fiche.secondes,"ambigu":false,"choisi":false}
	elif u.allied and u in corps.groupe108 and corps.recrutable108(u) and not v.allied:
		riposte(u,v)

func riposte(u,v):
	if fiche.is_empty() or not is_instance_valid(v) or not possible() or not corps.autorisee108():return
	var id:int=v.get_instance_id()
	if not alertes.has(id):return
	var alerte:Dictionary=alertes[id]
	if alerte.ambigu or alerte.ami==u or alerte.ami not in corps.groupe108 or not corps.recrutable108(alerte.ami):return
	var temps:float=fiche.secondes-alerte.debut
	if temps>3. or not corps.degage(v) or not corps.degage(alerte.ami):return
	fiche.ripostes+=1
	if u==null:fiche.ripostes_alina+=1
	if fiche.paires.size()<16:
		fiche.paires.append({"agresseur":v.index,"allie":alerte.ami.index,"riposte":u.index if u else -107,"delai_ms":roundi(1000.*temps)})
	alertes.erase(id)

func observer_equipe():
	# La présence du char sert uniquement à séparer les essais dans le bilan.
	if is_instance_valid(diagnostic.poste114) and diagnostic.poste114.partie:
		fiche.essai="embuscade" if diagnostic.poste114.escorte else "char"
	for i in 5:
		var ami=corps.groupe108[i]
		if not is_instance_valid(ami) or corps.effectif108==0 or not corps.recrutable108(ami):continue
		if not presents.has(ami):presents[ami]=ami.global_position.z
		avance[ami]=presents[ami]-ami.global_position.z
		if corps.suivis108[i] and not recus.has(ami):
			recus[ami]=true
			fiche.ordres_recus+=1
	for ami in presents.keys():
		if not is_instance_valid(ami) or ami.health<=0.:
			if is_instance_valid(ami):fiche.pertes+=1
			presents.erase(ami)
		elif ami not in corps.groupe108 or not corps.effectif108:presents.erase(ami)

func observer():
	if equipe<=0.:
		equipe=.1
		observer_equipe()
	var cible=corps.menace
	var id:int=cible.get_instance_id() if is_instance_valid(cible) else 0
	for k in alertes.keys():
		var alerte:Dictionary=alertes[k]
		if alerte.ambigu or fiche.secondes-alerte.debut>3. or not is_instance_valid(alerte.ami) or alerte.ami not in corps.groupe108 or not is_instance_valid(alerte.ennemi):
			fiche.indeterminees+=1
			alertes.erase(k)
		elif id==k and not alerte.choisi:
			alerte.choisi=true
			fiche.prises_cible+=1
	if corps.action!=action_precedente or id!=cible_precedente:
		if id!=0 and id==cible_precedente and corps.action in ["assaut","repli"] and action_precedente in ["assaut","repli"] and fiche.secondes-instant<1.:
			fiche.alternances+=1
		action_precedente=corps.action
		cible_precedente=id
		instant=fiche.secondes
		if corps.action=="repli" and id and repli.is_empty():
			fiche.replis+=1
			repli={"cible":cible,"distance":corps.position.distance_to(cible.position),"pv":corps.vie,"t":fiche.secondes}
	corps.neurones120.pilote.prudence121k=0.
	if repli.is_empty():return
	var u=repli.cible
	if not is_instance_valid(u) or not corps.hostile(u):
		repli={}
		return
	var duree:float=fiche.secondes-repli.t
	# Petit avantage transitoire, seulement si le repli est encore permis.
	if cible==u and duree<.8:corps.neurones120.pilote.prudence121k=.30*(1.-duree/.8)
	if duree>=1.:
		if corps.position.distance_to(u.position)>repli.distance+.5:fiche.eloignements+=1
		if not corps.degage(u):fiche.couverts+=1
		if corps.vie>=repli.pv:fiche.sans_degats+=1
		repli={}

func terminer(motif:String):
	if fiche.is_empty():return
	if is_instance_valid(corps) and corps.neurones120:
		corps.neurones120.pilote.prudence121k=0.
		fiche.pv_fin=corps.vie
		var progression:=0.
		for metres in avance.values():progression+=metres
		fiche.avance_groupe_m=snappedf(progression/maxi(1,avance.size()),.1)
		fiche.allies_mesures=avance.size()
		fiche.avance_m=snappedf(origine.z-corps.global_position.z,.1)
		fiche.appris=maxi(0,corps.neurones120.observations-acquis)
		fiche.consultations=maxi(0,corps.neurones120.consultations-lectures)
		if fiche.has("dispersion_s"):
			fiche.appris_apres_dispersion=maxi(0,fiche.appris-fiche.appris_avant_dispersion)
		if corps.vie<=0.:motif="KO"
		fiche.indeterminees+=alertes.size()
		fiche.fin=motif
		fiche.appris_minute=snappedf(60.*fiche.appris/fiche.secondes,.1) if fiche.secondes>=1. else null
		fiche.resume="%s V%d %s • %.1f s • %d tirs, %d impacts • %d ripostes / %d alertes • %d pertes • %d PV • %d appris"%[
			fiche.scene,fiche.vague,"ON" if fiche.menace else "OFF",fiche.secondes,fiche.tirs,fiche.impacts,
			fiche.ripostes,fiche.alertes,fiche.pertes,fiche.pv_fin,fiche.appris]
		fiche.resume+=" • "+motif
		fiche.resume+="\n%d alliés ont reçu un ordre • avancée moyenne %.1f m • %d replis, %d à couvert"%[fiche.ordres_recus,fiche.avance_groupe_m,fiche.replis,fiche.couverts]
		if fiche.menace and fiche.has("dispersion_s"):
			fiche.resume+="\nDispersion à %.1f s • %d résultats avant, %d après"%[fiche.dispersion_s,fiche.appris_avant_dispersion,fiche.appris_apres_dispersion]
		historique.append(fiche)
		if historique.size()>LIMITE:historique.pop_front()
		enregistrer()
	groupe=[]
	fiche={}
	alertes.clear()
	recus.clear()
	presents.clear()
	avance.clear()
	repli={}
	action_precedente=""
	cible_precedente=0
	numero+=1
	delai=PAUSE
