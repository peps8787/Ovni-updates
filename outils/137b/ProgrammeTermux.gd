extends RefCounted
# Le relais 130i possède le calcul. Le jeu peut abandonner un échange HTTP
# sans perdre le travail ni créer une deuxième série après un accusé perdu.
const FIN={"interrompu":"relais redémarré","absent":"ticket absent du relais","annule":"calcul annulé","invalide":"réponse invalide ou tronquée","chaleur":"température élevée","modele":"erreur du modèle 18770","delai":"délai du modèle dépassé"}
var ticket=""
var empreinte=""
var nom=""
var modele=""
var question={}
var confirme=false
var recus=0
var retenus=0
var mouvement=false
var prochain=0
var etat=""

func meme_lien(a):
	return is_instance_valid(a) and a.cle_i!="" and a.signature_i(ticket,a.cle_i)==empreinte

func commencer(s,e):
	nom=e.cible_serie()
	var code=e.code(nom)
	if not code:
		s.echec(nom+" • premier programme local en attente")
		return
	mouvement=nom=="Ahsoka"
	if mouvement:
		question=e.Geste.demande(e.gestes,e.retour)
		e.priorite_geste=false
		e.reserver()
	else:
		question=e.demande()
		# Contrat du relais 117 inclus dans 130i.
		question.messages=[{"role":"user","content":question.messages[0].content+"\n"+question.messages[1].content}]
		question.max_tokens=230
	ticket=Crypto.new().generate_random_bytes(16).hex_encode()
	empreinte=s.a.signature_i(ticket,s.a.cle_i)
	confirme=false
	recus=0
	retenus=0
	prochain=0
	etat="envoi au relais • en attente de confirmation"
	s.annuler()
	cycle(s,e)

func arreter(s,a):
	if ticket=="":return
	if meme_lien(a) and s.is_inside_tree():
		var sortie=a.requete_i(s.get_tree().root)
		sortie.request_completed.connect(func(_r,_h,_entetes,_b):sortie.queue_free(),CONNECT_ONE_SHOT)
		if a.envoyer_i(sortie,JSON.stringify({"action":"annuler","id":ticket}),a.cle_i)!=OK:sortie.queue_free()
	effacer(s)

func effacer(s):
	ticket=""
	empreinte=""
	question={}
	s.annuler()

func depart(s,a):
	# L'atelier peut être détruit et recréé lors d'un aller-retour Android.
	if a.ferme and not a.fond121i and not s.diag.reprise65:arreter(s,a)

func motif(s,e):
	if not is_instance_valid(e):return "école indisponible"
	var cause=e.blocage()
	if cause:return cause
	if not s.a.hors_combat.call():return "combat en cours"
	if s.vue.visible:return "vue des cartes ouverte"
	return s.attente(true)

func cycle(s,e):
	if not meme_lien(s.a) or not s.a.auto121i or not is_instance_valid(e) or not e.actif:
		arreter(s,s.a)
		return
	var raison=motif(s,e)
	if raison:
		s.annuler()
		s.etat=raison
		return
	if is_instance_valid(s.req) or Time.get_ticks_msec()<prochain:return
	if not confirme and s.motif_occupation():
		etat=s.motif_occupation()
		return
	if not s.diag.verifier68():return
	var envoi={"action":"lire" if confirme else "creer117","id":ticket}
	if not confirme:envoi.requete=question
	# Une nouvelle signature à chaque lecture. L'identifiant de série ne change pas.
	envoi.nonce=Crypto.new().generate_random_bytes(16).hex_encode()
	var corps=JSON.stringify(envoi)
	s.requete_ecole=true
	s.req=s.a.requete_i(s)
	s.req.timeout=15
	s.req.request_completed.connect(recevoir.bind(s,e,s.req,corps),CONNECT_ONE_SHOT)
	if s.a.envoyer_i(s.req,corps,s.a.cle_i)!=OK:
		recevoir(-1,0,[],PackedByteArray(),s,e,s.req,corps)

func recevoir(resultat,http,headers,body,s,e,r,corps):
	if not is_instance_valid(r) or r!=s.req or ticket=="":return
	r.queue_free()
	s.req=null
	s.requete_ecole=false
	if not s.autorise() or s.a!=s.diag.atelier109 or not meme_lien(s.a) or motif(s,e) or not s.diag.verifier68():return
	var rep=s.a.verifier_i(headers,body,corps,s.a.cle_i) if resultat==OK and http==200 else {}
	if not rep:
		etat="relais 18771 • "+s.a.cause137a(resultat,http)
		if s.a.transitoire137a(resultat,http):
			s.a.incident_relais137a(resultat,http,true)
			prochain=Time.get_ticks_msec()+3000
		else:
			if http in [401,403] or http==200:s.a.incident_relais137a(resultat,http,true)
			finir(s,e,etat)
		return
	if rep.get("id")!=ticket:
		finir(s,e,"réponse pour une autre série • ignorée")
		return
	var phase=rep.get("etat")
	if phase=="occupe":
		etat="relais occupé • nouvel envoi dans 5 s"
		prochain=Time.get_ticks_msec()+5000
		return
	if phase not in ["analyse","termine"] and phase not in FIN:
		finir(s,e,"état de série inconnu")
		return
	var essais=rep.get("essais",[])
	if not essais is Array or essais.size()>3 or essais.size()<recus or (phase=="termine" and essais.size()!=3):
		finir(s,e,"série incomplète ou illisible")
		return
	if not confirme and phase in ["analyse","termine"]:
		confirme=true
		question={}
		e.noter(nom+" • "+modele+" • Termux a confirmé la série")
	for i in range(recus,essais.size()):
		if not essais[i] is String or essais[i].length()>2500:
			finir(s,e,"proposition illisible")
			return
		recus+=1
		if e.proposition(nom,essais[i],mouvement,modele):retenus+=1
	etat="ticket confirmé • propositions reçues %d/3 • retenues %d"%[recus,retenus]
	prochain=Time.get_ticks_msec()+2000
	if phase!="analyse":finir(s,e,FIN.get(phase,""))

func finir(s,e,raison):
	var bilan=modele+" • propositions reçues %d/3 • retenues %d"%[recus,retenus]
	if raison:bilan+=" • "+raison
	e.noter(nom+" • "+bilan)
	e.dernier[nom]=bilan+("\n"+e.dernier.get(nom,"") if recus else "")
	e.prochaine_idee=e.maintenant+30.
	e.sauver()
	effacer(s)
	s.etat=raison if raison else "Essai des compagnons terminé"
