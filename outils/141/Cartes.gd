extends RefCounted
# Le relais ne fournit que des valeurs. Le jeu reste propriétaire des commandes,
# des identifiants, de la navigation, du journal et du choix du plan affiché.
const Plan=preload("res://atelier128/Plan.gd")
const Sources=preload("res://auto134/Modeles.gd")
const Serie=preload("res://auto134/ProgrammeTermux.gd")
const MODES={"atteindre":"Rejoins la destination","tenir":"Tiens la zone pendant trois tours","eliminer":"Élimine les gardes"}
const FORMES=["bloc","rond","sphere"]
const PAUSE_MS=90000
var ticket=""
var empreinte=""
var lecture=false
var local=false
var debut=0
var prochain=0
var incidents=0
var dernier=""

static func ligne(a,n):
	if not a is Array or a.size()!=n:return false
	for i in a:
		if not Plan.entier(i,0,360):return false
	return true

# Comparer les emprises relatives, sans titre, couleur, ordre, hauteur ni
# translation globale. Renommer ou décaler une construction ne suffit pas.
static func meme_plan(g,volumes):
	for p in g.cartes.values():
		var ancien=p.get("volumes141",[])
		var minimum=ceili(.8*maxi(ancien.size(),volumes.size()))
		if ancien.size()<minimum or volumes.size()<minimum:continue
		var deplacements={}
		for a in ancien:
			var vus={}
			for b in volumes:
				if a[2]!=b[2] or a[3]!=b[3]:continue
				var diff=Vector2i(a[0]-b[0],a[1]-b[1])
				if vus.has(diff):continue
				vus[diff]=true
				deplacements[diff]=deplacements.get(diff,0)+1
				if deplacements[diff]>=minimum:return true
	return false

static func construire(g,v,origine,motif):
	var refus={"erreur":"géométrie ou mission invalide"}
	if not v is Dictionary or v.size()!=7 or not v.has_all(["nom","taille","depart","but","mode","ennemis","volumes"]):return refus
	if not v.nom is String or not RegEx.create_from_string("^[A-Za-zÀ-ÖØ-öø-ÿ0-9 '’-]{3,48}$").search(v.nom) or not Plan.texte(v.nom,48):return refus
	if not ligne(v.taille,2) or v.taille.min()<16 or v.taille.max()>48 or not v.mode is String or not MODES.has(v.mode):return refus
	if not v.ennemis is Array or not v.volumes is Array or v.ennemis.size()<1 or v.ennemis.size()>5 or v.volumes.size()<6 or v.volumes.size()>32:return refus
	var cases=[]
	for pos in [v.depart,v.but]+v.ennemis:
		if not ligne(pos,2) or not Plan.coord(pos,v.taille[0],v.taille[1]):return refus
		var c=Vector2i(pos[0],pos[1])
		if c in cases:return refus
		if cases and absi(c.x-cases[0].x)+absi(c.y-cases[0].y)<(6 if cases.size()==1 else 3):return refus
		cases.append(c)
	var numero=g.numero+1
	while g.cartes.has("monde_%d"%numero):numero+=1
	var actions=["carte|monde_%d|%s|vide"%[numero,v.nom],"taille|%d|%d"%v.taille,
		"depart|%d|%d"%v.depart,"mission|%s|%s"%[origine,MODES[v.mode]]]
	var boites=[]
	var hauteurs={}
	var sol=0
	var haut=0
	for i in v.volumes.size():
		var a=v.volumes[i]
		if not ligne(a,8) or a[0]+a[2]>v.taille[0] or a[1]+a[3]>v.taille[1]:return refus
		if a[2]<1 or a[2]>12 or a[3]<1 or a[3]>12 or a[4]<1 or a[4]>16 or a[6]>2:return refus
		if a[5]!=0 and (a[5]<3 or a[5]>12):return refus
		var boite=AABB(Vector3(a[0],a[5],a[1]),Vector3(a[2],a[4],a[3]))
		for autre in boites:
			if boite.intersects(autre):return refus
		boites.append(boite)
		if a[5]==0:sol+=1
		hauteurs[int(a[4]+a[5])]=true
		haut=maxi(haut,a[4])
		var id="v%d"%i
		var teinte="#"+Color.from_hsv(fposmod(a[7]/360.,1.),.54,.72+.22*a[4]/16.).to_html(false)
		# La projection tactique ne bloque que le sol. En immersion chaque
		# volume, même suspendu, conserve sa propre collision physique.
		var forme="mur" if a[5]==0 else "pont"
		actions.append("decor|%s|%s %d|%s|%d|%d|%d|%d|%s"%[id,FORMES[int(a[6])],i+1,forme,a[0],a[1],a[2],a[3],teinte])
		actions.append("volume|%s|%s|%d|%d|0"%[id,FORMES[int(a[6])],a[4],a[5]])
	if sol<4 or haut<3 or hauteurs.size()<2:return refus
	for i in v.ennemis.size():
		var a=v.ennemis[i]
		actions.append("groupe|e%d|Garde %d|ennemi|garde|%d|%d|1|0"%[i,i+1,a[0],a[1]])
	var nombre={"atteindre":1,"tenir":3,"eliminer":v.ennemis.size()}[v.mode]
	actions.append("but|fin|%s|%s|%d|%d|%d"%[MODES[v.mode],v.mode,v.but[0],v.but[1],nombre])
	var source=origine+(" • "+Sources.MOTIFS[motif] if motif else "")
	var r={"note":"Création 3D de zéro • "+source,"demandes":[],"attendre":90,"fini":true,"actions":actions}
	var resultat=g.construire(r,int(Time.get_unix_time_from_system()))
	if not resultat.has("plan"):return resultat
	if meme_plan(g,v.volumes):return {"erreur":"plan trop proche d’une carte existante"}
	var plan=resultat.plan
	plan.volumes141=v.volumes
	plan.origine141=origine
	plan.motif141=motif
	return {"type":"creation","auteur":origine,"motif141":motif,"plan":plan,"reponse":JSON.stringify(r),
		"contexte":{"carte141":true},"prochaine":plan.prochaine}

func lien(a):
	return is_instance_valid(a) and a.cle_i!="" and empreinte!="" and a.signature_i(ticket,a.cle_i)==empreinte

func annuler(s):
	if ticket and lien(s.a) and s.is_inside_tree():
		Serie.annulation(s.a,s.get_tree().root,ticket,empreinte,true)
	ticket=""
	local=false
	lecture=false

func finir(s,message,delai=PAUSE_MS):
	ticket=""
	local=false
	lecture=false
	dernier=message
	s.etat=message
	prochain=Time.get_ticks_msec()+delai

func attente(s):
	if not s.vue.visible or s.vue.partie or s.vue.immersion:return "Cartes 3D en pause"
	if not s.a.hors_combat.call():return "Priorité au combat"
	var raison=s.attente()
	if raison:return raison
	if not s.relais_serie():return "Cartes 3D • installe le relais 141 avec Copier 32B"
	return ""

func cycle(s):
	var raison=attente(s)
	if raison or (ticket and not lien(s.a)):
		if ticket:s.annuler()
		s.etat=raison if raison else "Association modifiée"
		return
	var maintenant=Time.get_ticks_msec()
	if ticket and maintenant-debut>2500000:
		s.annuler()
		finir(s,"Carte 3D • délai dépassé")
		return
	if is_instance_valid(s.req):return
	if maintenant<prochain:
		if not ticket:s.etat=dernier+" • prochaine carte dans %d s"%ceili((prochain-maintenant)/1000.)
		return
	if not ticket:
		var occupation=s.motif_occupation()
		if occupation:
			s.etat="Carte 3D • "+occupation
			return
		if not s.diag.verifier68():return
		ticket=Crypto.new().generate_random_bytes(16).hex_encode()
		empreinte=s.a.signature_i(ticket,s.a.cle_i)
		lecture=false
		incidents=0
		debut=maintenant
		s.etat="Alina • création 3D de zéro • relais 141"
	var envoi={"action":"lire" if lecture else "carte141","id":ticket,"nonce":Crypto.new().generate_random_bytes(16).hex_encode()}
	if not lecture:envoi.local=local
	var corps=JSON.stringify(envoi,"",false)
	s.req=s.a.requete_i(s)
	s.req.timeout=30
	s.req.use_threads=true
	s.req.request_completed.connect(recevoir.bind(s,s.req,corps),CONNECT_ONE_SHOT)
	if s.a.envoyer_i(s.req,corps,s.a.cle_i)!=OK:recevoir(-1,0,[],PackedByteArray(),s,s.req,corps)

func recevoir(code,http,headers,body,s,r,corps):
	if not is_instance_valid(r) or r!=s.req or not ticket:return
	r.queue_free()
	s.req=null
	if not s.autorise() or s.a!=s.diag.atelier109 or not lien(s.a) or attente(s) or not s.diag.verifier68():
		annuler(s)
		return
	var rep=s.a.verifier_i(headers,body,corps,s.a.cle_i) if code==OK and http==200 else {}
	if not rep:
		if s.a.transitoire137a(code,http) and incidents<4:
			incidents+=1
			s.etat="Carte 3D • reprise du même ticket"
			prochain=Time.get_ticks_msec()+2000*incidents
			return
		annuler(s)
		finir(s,"Relais 141 requis • Copier 32B puis relancer Termux" if http==400 else "Carte 3D • liaison ou signature invalide")
		return
	incidents=0
	if rep.get("id")!=ticket:
		finir(s,"Carte 3D • réponse ignorée")
		return
	if rep.get("etat")=="occupe":
		s.etat="Carte 3D • relais occupé"
		prochain=Time.get_ticks_msec()+4000
		return
	if rep.get("carte141")!=true:
		finir(s,"Carte 3D • ticket absent ou interrompu")
		return
	lecture=true
	if rep.get("etat")=="analyse":
		var info=Sources.suivi(rep,0).replace(" • essai 1/3","")
		s.etat="Carte 3D • "+(info if info else "création confirmée par Termux")
		prochain=Time.get_ticks_msec()+1200
		return
	if rep.get("etat")!="termine":
		finir(s,"Carte 3D • "+Serie.FIN.get(rep.get("etat"),"proposition refusée"))
		return
	var origine=rep.get("origine")
	var motif=rep.get("motif")
	if not ((origine=="Qwen 32B" and motif=="" and not local) or (origine=="Qwen 3B" and motif is String and Sources.MOTIFS.has(motif))):
		finir(s,"Carte 3D • origine incohérente")
		return
	if local:motif="invalide"
	var ev=construire(s.g,rep.get("plan"),origine,motif)
	if ev.has("erreur"):
		finir(s,"Carte refusée • "+ev.erreur.left(65),1000 if origine=="Qwen 32B" else PAUSE_MS)
		local=origine=="Qwen 32B"
		if local:dernier+=" • secours 3B"
		return
	if not s.g.noter(ev):
		finir(s,s.g.erreur)
		return
	finir(s,ev.plan.nom+" • "+origine+" • %d volumes"%ev.plan.volumes141.size())
	s.vue.ajout()
