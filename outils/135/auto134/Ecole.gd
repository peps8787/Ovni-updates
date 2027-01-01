extends Node
const P=preload("res://auto134/Programme.gd")
const FICHIER="user://compagnons134.json"
var rng=RandomNumberGenerator.new()
var programmes={}
var resultats={}
var essai={}
var faits=[]
var actif=true
var verrou=false
var tour=0
var maintenant=0.
var reserve=0.
var prochain=0.
var prochaine_idee=0.
var suivant=0
var suivi={}
var etat="En attente d’Alina"
var acces
var galerie
var panneau
var s
var pending=false
var bilan={}
var corps=preload("res://ahsoka135/EcoleCorps.gd").new()

func _ready():
	name="Ecole134"
	rng.randomize()
	corps.charger()
	charger()
	process_physics_priority=92

func stats(nom):
	if not bilan.has(nom):bilan[nom]={"metres":0.,"tirs":0,"soins":0,"pv":0,"frappes":0,"parades":0,"avances":0}
	return bilan[nom]

func charger():
	if not FileAccess.file_exists(FICHIER):return
	var f=FileAccess.open(FICHIER,FileAccess.READ)
	verrou=true
	if not f or f.get_length()>200000:return
	var x=JSON.parse_string(f.get_as_text())
	if not x is Dictionary or not x.get("actif") is bool or not x.get("programmes") is Dictionary or not x.get("faits") is Array or not x.get("bilan") is Dictionary:return
	for nom in x.programmes:
		var v=x.programmes[nom]
		if nom not in P.NOMS or not v is Dictionary or not P.valide(v.get("code")) or not v.get("origine") is String or not v.get("version") is float or v.version<1:return
		var b=P.tester(v.code,nom)
		if not b.ok:return
		resultats[nom]=b
	for k in x.faits:
		if not k is String:return
	for nom in x.bilan:
		if nom not in P.NOMS or not x.bilan[nom] is Dictionary:return
		for k in stats(nom):
			var valeur=x.bilan[nom].get(k)
			if not valeur is float or valeur<0. or not is_finite(valeur):return
	actif=x.actif
	programmes=x.programmes
	bilan=x.bilan
	faits=x.faits.slice(-24)
	verrou=false

func sauver():
	if verrou:return
	var chemin=ProjectSettings.globalize_path(FICHIER)
	var f=FileAccess.open(FICHIER+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify({"actif":actif,"programmes":programmes,"bilan":bilan,"faits":faits}))
	f.flush()
	if f.get_error()!=OK:return
	f.close()
	if DirAccess.rename_absolute(chemin+".tmp",chemin)==OK:pending=false

func _notification(quoi):
	if quoi==NOTIFICATION_APPLICATION_PAUSED and pending:sauver()

func _exit_tree():
	corps.interrompre()
	if pending:sauver()

func noter(texte):
	faits.append(Time.get_time_string_from_system()+"   "+texte)
	if faits.size()>24:faits.pop_front()
	pending=true

func autorise():
	if not is_instance_valid(s) or s.suspendu or not s.autorise() or not s.g or s.g.pause or not s.g.get("studio131"):return false
	var duo=s.a.duo117
	return is_instance_valid(duo) and duo.initialise and not duo.en_veille and not duo.carnet.bloque and duo.carnet.etat.libre and not s.a.memoire.recuperation

func code(nom):
	if not actif or verrou or not autorise():return {}
	return programmes.get(nom,{}).get("code",{})

func basculer():
	if verrou or not is_instance_valid(s) or not s.autorise() or not s.diag.verifier68():return
	actif=not actif
	noter("Auto activé" if actif else "Auto suspendu")
	sauver()

func evaluer(nom,candidat,origine):
	if nom not in P.NOMS or not actif or verrou:return false
	var b=P.tester(candidat,nom)
	var v=programmes.get(nom,{})
	var note=resultats.get(nom,{}).get("points",-999.)
	var motif=""
	if not b:motif="programme incomplet ou valeur hors limites"
	elif not b.ok:motif="approches %d/3 • secours %s"%[b.approches,"oui" if b.secours else "non"]
	elif b.points<note:motif="%.1f points contre %.1f"%[b.points,note]
	elif v and v.code==candidat:motif="identique"
	elif v and b.points==note and origine!="Qwen":motif="score inchangé"
	essai[nom]=b
	if motif:
		noter(nom+" • "+origine+" • refusé • "+motif)
		return false
	var version=int(v.get("version",0))+1
	programmes[nom]={"code":candidat,"origine":origine,"version":version}
	resultats[nom]=b
	noter("%s • %s • v%d retenue • 3/3 • %.1f points"%[nom,origine,version,b.points])
	return true

func chercher(nom):
	var ancien=programmes.get(nom,{}).get("code",{})
	var meilleur={}
	var note=-INF
	for i in 12:
		var candidat=P.ecrire(rng,ancien if i<9 else {})
		var b=P.tester(candidat,nom)
		if b.ok and b.points>note:
			meilleur=candidat
			note=b.points
	if meilleur:evaluer(nom,meilleur,"Alina locale")
	else:noter(nom+" • Aucun programme retenu, reprise automatique")
	sauver()

func pret():
	return actif and not verrou and maintenant>=prochaine_idee and autorise() and s.a.hors_combat.call() and not s.vue.visible and not s.a.surchauffe()

func demande():
	var nom=P.NOMS[suivant%3]
	suivant+=1
	prochaine_idee=maintenant+120.
	etat="Alina programme "+nom+" avec Qwen"
	return P.demande(nom,programmes.get(nom,{}).get("code",{}),stats(nom),essai.get(nom,{}))

func reponse(nom,texte):
	if not autorise() or not actif or verrou or not s.a.hors_combat.call() or s.a.surchauffe():return
	var j=JSON.new()
	var candidat=j.data if j.parse(texte)==OK else null
	evaluer(nom,candidat,"Qwen")
	sauver()

func menu():
	var v=s.a.vue_s
	if not is_instance_valid(v) or v.get_script()!=preload("res://ovni/Galerie117.gd") or v==galerie:return
	galerie=v
	var ligne=v.get_child(0)
	acces=s.a.bouton(ligne,"Ahsoka • Auto",ouvrir,"09685e")
	ligne.move_child(acces,2)

func ouvrir():
	if not is_instance_valid(galerie) or not s.autorise() or not s.diag.verifier68():return
	if is_instance_valid(panneau):return
	panneau=preload("res://auto134/Labo.gd").new()
	galerie.add_child(panneau)
	panneau.ouvrir(self)

func _process(dt):
	s=get_parent().s
	if not is_instance_valid(s) or not s.autorise():
		if pending:sauver()
		return
	maintenant+=dt
	reserve-=dt
	if reserve>0.:return
	reserve=.25
	menu()
	if verrou:
		etat="Carnet illisible • sauvegarde conservée"
		return
	if not actif or not autorise():
		etat="Auto en pause • vérifier l’atelier des compagnons"
		if pending:sauver()
		return
	if not s.a.hors_combat.call():
		if corps.banc:corps.interrompre()
		etat="Combat • programmes en service"
		return
	if s.a.surchauffe():
		etat="Pause thermique"
		return
	if pending:sauver()
	if maintenant>=prochain and s.diag.verifier68():
		for nom in P.NOMS:
			if not programmes.has(nom):chercher(nom)
		if programmes.size()==3 and tour>0:chercher(P.NOMS[(tour-1)%3])
		tour+=1
		prochain=maintenant+(30. if programmes.size()==3 else 2.)
	if maintenant>=5. and programmes.size()==3 and not get_tree().paused:
		corps.avancer(self,Time.get_date_string_from_system())
	if is_instance_valid(s.req) and s.contexte.has("compagnon134"):etat="Qwen • "+str(s.contexte.compagnon134)+" en cours"
	else:etat="Alina • essais automatiques • "+("Qwen disponible" if not s.attente() else "calcul local")

func noter_pas(nom,n,delta):
	var b=stats(nom)
	b.metres+=maxf(0.,delta)
	if nom=="Ahsoka":
		var avant=suivi.get(n.get_instance_id(),[0,0])
		b.frappes+=n.impacts-avant[0]
		b.parades+=n.blocages-avant[1]
		suivi[n.get_instance_id()]=[n.impacts,n.blocages]
	pending=true

func en_combat():
	if get_tree().paused or not actif or verrou or not autorise():return false
	var c=s.diag.get("corps70")
	if not is_instance_valid(c) or c.rendu or c.suspendue or c.conclu or c.vie<=0. or not c.is_physics_processing():return false
	if not is_instance_valid(c.jeu) or not is_instance_valid(c.jeu.manual) or c.jeu.manual.finished or c.jeu.manual.frozen or c.jeu.duo.actif or c.autonomie not in ["Libre","Menaces"] or not c.permis():return false
	if c.jeu.manual.get("fuite126") or c.jeu.manual.visite92 or not c.jeu.manual.temple_v9:return false
	if not c.has_meta("escouade134"):
		if not s.diag.verifier68():return false
		c.set_meta("escouade134",true)
		suivi.clear()
	return programmes.has("B2") and programmes.has("212")

func _physics_process(dt):
	if not en_combat():return
	var c=s.diag.corps70
	var duo=s.a.duo117
	for i in 2:
		var n=duo.acteurs[i]
		var nom=P.NOMS[i+1]
		if not is_instance_valid(n) or duo.reculs[i] or not programmes.has(nom):continue
		var id=n.get_instance_id()
		var mem=suivi.get(id,{"tir":0,"metres":0.,"soin":0.,"temps":0.,"avance":false})
		var b=stats(nom)
		var delta=maxf(0.,n.metres-mem.metres)
		b.tirs+=maxi(0,n.tirs-mem.tir)
		if mem.avance and delta>0.:b.avances+=delta
		noter_pas(nom,n,delta)
		mem.tir=n.tirs
		mem.metres=n.metres
		mem.temps-=dt
		mem.soin-=dt
		suivi[id]=mem
		if mem.temps>0.:continue
		mem.temps=.12
		var programme=programmes[nom].code
		var d=n.global_position.distance_to(c.global_position)
		var danger=c.hostile(c.menace)
		var dist=n.global_position.distance_to(c.menace.global_position) if danger else 999.
		var ligne=danger and c.jeu.manual.blocked(n.global_position+Vector3.UP*1.34,c.menace.centre())
		if danger and not ligne:
			var debut=n.global_position+Vector3.UP*1.34
			var fin=c.menace.centre()
			for ami in [c,c.jeu.walker,duo.acteurs[1-i]]:
				if is_instance_valid(ami) and c.en_travers(ami.global_position+Vector3.UP*1.1,debut,fin):
					ligne=true
					break
		var action=P.decider(P.regles(programme,nom),c.vie,d,dist,ligne or n.repetitions>3)
		if action=="soigner":
			if d<2.35 and mem.soin<=0. and not c.jeu.manual.blocked(n.global_position+Vector3.UP,c.global_position+Vector3.UP):
				var gain=minf(7.,100.-c.vie)
				c.vie+=gain
				if c.appui:c.appui.vie107=c.vie
				mem.soin=5.
				b.soins+=1
				b.pv+=gain
			action="suivre" if d>=2.35 else ("tirer" if danger and not ligne and dist<=12. else "suivre")
		if action=="flanc" and not ligne and dist<4.2 and n.repetitions<=3:action="approcher"
		if action=="flanc":
			var gauche=programme.flanc=="gauche"
			if programme.approche=="alternee" and int(n.duree/1.5)%2:gauche=not gauche
			action="flancG" if gauche else "flancD"
		mem.avance=action in ["approcher","flancG","flancD"]
		var liaison=get_parent().get_child(1)
		liaison.ordonner134(n,action,programme,mem.soin>4.2)
