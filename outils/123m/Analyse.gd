extends Node
# 123m • Observateur local. Le seul chemin d'application est Suivi109b.decider.
const FICHIER := "user://analyse123m.json"
const PISTES := ["blocage","defense","ordre"]
const MAX_BILANS := 40
var actif := true
var bilans := []
var essai := {}
var etat := "En attente d’un combat"
var bouton:Button
var atelier_id := 0
var dernier := 0
var operation := 0
var terminee := false
var depart := 0
var ignores := 0
var tache := {}
var erreur_disque := false
var prochain_controle := 0
var duree := 0.0
var carte := ""
var partiel := false

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_priority=60
	if not FileAccess.file_exists(FICHIER):return
	var f=FileAccess.open(FICHIER,FileAccess.READ)
	var data=null
	if f and f.get_length()<262144:
		var document=JSON.parse_string(f.get_as_text())
		if document is Dictionary and document.get("texte") is String and document.texte.sha256_text()==document.get("sha256"):
			data=JSON.parse_string(document.texte)
	if not (data is Dictionary and data.get("actif") is bool and data.get("bilans") is Array and data.get("essai") is Dictionary):
		actif=false
		erreur_disque=true
		etat="Historique illisible"
		return
	actif=data.actif
	bilans=data.bilans.slice(-MAX_BILANS)
	essai=data.essai
	etat=str(data.get("etat",etat)).left(100)

func sauver(m)->bool:
	var data={"actif":actif,"bilans":bilans,"essai":essai,"etat":etat}
	var texte=JSON.stringify(data)
	if not erreur_disque and m.ecrire(FICHIER,JSON.stringify({"texte":texte,"sha256":texte.sha256_text()})):
		afficher()
		return true
	erreur_disque=true
	etat="Stockage indisponible"
	tache={}
	afficher()
	return false

func afficher():
	if not is_instance_valid(bouton):return
	bouton.text="Analyse et corrections auto • "+("ON" if actif else "OFF")+"   |   "+etat
	bouton.disabled=erreur_disque

func basculer():
	var d=get_node_or_null("/root/DiagnosticTemple47")
	if not d or not d.ouvert60() or d.prive79 or not is_instance_valid(d.atelier109):return
	actif=not actif
	tache={}
	atelier_id=0
	etat="En attente d’un combat" if actif else "Suspendues"
	sauver(d.atelier109.memoire)

func _process(delta):
	var d=get_node_or_null("/root/DiagnosticTemple47")
	var j=get_node_or_null("/root/AlinaJournal123h")
	if not d or not j:return
	var a=d.atelier109
	var ouvert=bool(d.ouvert60() and not d.prive79 and is_instance_valid(a) and not a.ferme)
	if ouvert and not is_instance_valid(bouton) and is_instance_valid(d.acces109):
		var parent=d.acces109.get_parent()
		bouton=d.bouton69(parent,"",basculer,"09685e")
		parent.move_child(bouton,d.acces109.get_index()+1)
		afficher()
	if is_instance_valid(bouton):
		bouton.visible=ouvert
		if ouvert and not j.permis():bouton.text="Analyse et corrections auto • suivi suspendu"
		elif ouvert and bouton.text.ends_with("suivi suspendu"):afficher()
	if not ouvert or not actif or erreur_disque or not j.permis() or a.memoire.bloque:
		if operation and not terminee:partiel=true
		tache={}
		atelier_id=0
		return
	var m=a.memoire
	var scene=get_tree().current_scene
	var op=scene.get("manual") if is_instance_valid(scene) else null
	var combat=bool(is_instance_valid(op) and op.get("tour")!=true and op.get("visite92")!=true)
	if atelier_id!=a.get_instance_id():
		# Ne pas retraiter les archives ni les combats effectués pendant un arrêt.
		atelier_id=a.get_instance_id()
		dernier=int(m.d.nombre)
		depart=Time.get_ticks_msec()
		ignores=j.ignores
		tache={}
	if combat:
		var id=op.get_instance_id()
		if operation!=id or (terminee and not op.finished):
			operation=id
			terminee=false
			depart=Time.get_ticks_msec()
			ignores=j.ignores
			duree=0.
			carte=str(get_tree().get_meta("operation",""))+" / "+scene.scene_file_path.trim_prefix("res://")
			if get_tree().get_meta("collecte118",false):carte+=" / campagne"
			partiel=op.elapsed>1.
		if not op.finished:
			if not op.frozen and not get_tree().paused:duree+=delta
			return
		if not terminee:
			terminee=true
			resumer(scene,op,incident(j))
			if not sauver(m):return
	if not d.entre_parties109b() or (is_instance_valid(op) and not combat):return
	if dernier!=int(m.d.nombre):
		tache={}
		for b in m.d.combats:
			if b.id>dernier:
				analyser(d,a,b,incident(j))
				if erreur_disque or not d.ouvert60():return
		dernier=int(m.d.nombre)
		depart=Time.get_ticks_msec()+1
		ignores=j.ignores
	if tache and not a.actif and not is_instance_valid(a.demande_c):
		avancer(d,a)

func resumer(scene,op,bug:bool):
	var ms=roundi(maxf(op.elapsed,duree)*1000)
	var b={"type":"partie","carte":carte,"victoire":op.won,"ms":ms,"etape":op.stage,
		"pv":scene.get("pro_hp"),"bug":bug,"partiel":partiel,"eliminations":0}
	var actions=scene.get("actions")
	if is_instance_valid(actions):b.tirs=actions.get("fired_count")
	var pertes=scene.get("kills")
	if pertes is Dictionary:
		for n in pertes.values():b.eliminations+=int(n)
	if ms>0:b.eliminations_min=snappedf(60000.*b.eliminations/ms,.1)
	etat="Bilan • "+("victoire" if op.won else "défaite")
	if bug or partiel:etat+=" • "+("bug signalé" if bug else "partiel")
	else:
		var joues=1
		var gagnes=int(op.won)
		for ancien in bilans:
			if ancien.type=="partie" and ancien.carte==carte and not ancien.bug and not ancien.partiel:
				joues+=1
				gagnes+=int(ancien.victoire)
		b.joues=joues
		b.gagnes=gagnes
		etat+=" • %d/%d victoires sur cette carte"%[gagnes,joues]
	ajouter(b)

func incident(j)->bool:
	j.lire()
	if j.ignores>ignores:return true
	for item in j.erreurs.values():
		if item.fin_ms>=depart and item.type!="avertissement":return true
	for item in j.alertes:
		if item.ms>=depart and item.motif.begins_with("Bug signalé"):return true
	return false

func ajouter(b:Dictionary):
	bilans.append(b)
	if bilans.size()>MAX_BILANS:bilans.pop_front()

func analyser(d,a,b:Dictionary,bug:bool):
	var m=a.memoire
	var r={"type":"alina","carte":carte,"id":b.id,"ms":b.ms,"pv":b.pv,"victoire":b.victoire,"pertes":b.pertes,
		"incidents":{},"bug":bug,"valide":not bug and not partiel and b.ms>0 and b.choix>0}
	for cle in b.erreurs:r.incidents[cle]=b.compte.get(cle,0)
	ajouter(r)
	etat="Combat %d • %d types d’incident"%[b.id,r.incidents.size()]
	if not r.valide:etat="Combat %d • exclu (%s)"%[b.id,"bug" if bug else "incomplet"]
	if not sauver(m) or not r.valide or b.id!=m.d.nombre or not d.verifier68():return
	if essai:
		evaluer(a,r)
		return
	for cle in PISTES:
		if not b.erreurs.has(cle):continue
		var avant=mesures(cle,m.d.combats)
		if avant.repetitions<2:continue
		var fiche=a.SUIVI.idee_r(m.d,b,cle)
		if fiche.is_empty() or not a.SUIVI.conforme(fiche,m.d):continue
		var strategie=int(a.REV.modele(cle).strategie)
		if strategie<=0:continue
		tache={"fiche":fiche,"avant":avant,"strategie":strategie,
			"serie":a.LAB.serie(1+int(b.id)%99999998,5,a.LAB.extraire(b.erreurs[cle]),int(b.id))}
		etat="Simulation • "+a.SUIVI.NOMS[cle]
		afficher()
		return

func mesures(cle:String,combats:Array)->Dictionary:
	# La mémoire peut avoir été restaurée. Garder les observations encore identifiables.
	var recus={}
	for b in combats:recus[int(b.id)]=b
	var avant=vide()
	for i in range(bilans.size()-1,-1,-1):
		var b=bilans[i]
		if not b is Dictionary or b.get("type")!="alina" or b.get("valide")!=true:continue
		var origine=recus.get(int(b.id))
		if not origine or origine.ms!=b.ms or origine.pv!=b.pv or origine.victoire!=b.victoire:continue
		recus.erase(int(b.id))
		cumuler(avant,b,cle)
		if avant.n>=5:break
	return avant

func vide()->Dictionary:
	return {"n":0,"victoires":0,"pv":0,"cas":0,"ms":0,"repetitions":0}

func cumuler(total:Dictionary,b:Dictionary,cle:String):
	total.n+=1
	total.victoires+=int(b.victoire)
	total.pv+=b.pv
	total.ms+=b.ms
	total.cas+=b.incidents.get(cle,0)
	total.repetitions+=int(b.incidents.has(cle))

func avancer(d,a):
	# Un bloc apparié par image entre les parties. Jamais de texte libre comme règle.
	var m=a.memoire
	var t=tache.serie
	var f=tache.fiche
	if t.combat!=m.d.nombre:
		tache={}
		return
	if Time.get_ticks_msec()<prochain_controle:return
	if a.surchauffe():
		prochain_controle=Time.get_ticks_msec()+2000
		etat="Essai suspendu"
		afficher()
		return
	a.LAB.avancer(t)
	if t.index!=t.reps*16:return
	var travail=tache
	tache={}
	var i=travail.strategie
	var resultat={"graine":t.graine,"piste":f.cle,"essais":t.lots[0].n,"controles":t.lots[1].n,
		"favorable":a.LAB.concluant(t.lots[0],i) and a.LAB.concluant(t.lots[1],i)}
	for b in bilans:
		if b.type=="alina" and b.id==t.combat:b.simulation=resultat
	etat="Simulation non concluante"
	if not d.verifier68() or not d.ouvert60():return
	if not resultat.favorable:
		sauver(m)
		return
	# Une décision manuelle a pu être prise pendant les essais.
	var offre=a.SUIVI.idee_r(m.d,m.d.combats.back(),f.cle)
	if offre.is_empty() or offre.id!=f.id or not a.SUIVI.conforme(offre,m.d):
		etat="Décision existante conservée"
		sauver(m)
		return
	essai={"id":f.id,"debut":t.combat,"avant":travail.avant,"apres":vide(),"dernier":t.combat}
	etat="Validation en cours"
	if not sauver(m):return
	var ancien=m.d.journal.duplicate(true)
	m.d.journal.append(offre)
	a.SUIVI.decider(m,offre,"acceptée")
	if not m.d.journal.any(func(h):return is_same(h,offre)) or offre.statut!="acceptée":
		m.d.journal=ancien
		essai={}
		etat="Correction non enregistrée"
	else:
		etat=a.SUIVI.NOMS[f.cle]+" • active au prochain combat"
	sauver(m)

func evaluer(a,r:Dictionary):
	var m=a.memoire
	var fiche={}
	for f in m.d.journal:
		if f.id==essai.get("id") and f.debut==essai.get("debut") and f.combat==f.debut and f.statut=="acceptée":
			fiche=f
			break
	if not fiche or not a.SUIVI.conforme(fiche,m.d):
		essai={}
		etat="Fin du suivi de la correction"
		sauver(m)
		return
	if r.id<=essai.dernier:return
	essai.dernier=r.id
	var avant=essai.avant
	var apres=essai.apres
	cumuler(apres,r,fiche.cle)
	etat=a.SUIVI.NOMS[fiche.cle]+" • contrôle %d/5"%apres.n
	var recul=apres.cas*avant.ms>avant.cas*apres.ms or apres.victoires*avant.n<avant.victoires*apres.n or apres.pv*avant.n<avant.pv*apres.n
	if apres.n>=2 and recul:
		a.SUIVI.decider(m,fiche,"retirée")
		if m.d.journal.any(func(h):return is_same(h,fiche)) and fiche.statut=="retirée":
			etat=a.SUIVI.NOMS[fiche.cle]+" • retrait après régression"
			essai={}
		else:etat="Retrait à réessayer"
	elif apres.n>=5:
		etat=a.SUIVI.NOMS[fiche.cle]+" • correction conservée"
		essai={}
	sauver(m)
