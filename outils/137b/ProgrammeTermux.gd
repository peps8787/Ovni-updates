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
var relecture=false
var recus=0
var retenus=0
var mouvement=false
var prochain=0
var etat=""

func meme_lien(a):
	return is_instance_valid(a) and a.cle_i!="" and a.signature_i(ticket,a.cle_i)==empreinte

# Même fichier atomique que les gestes. Aucune clé ni consigne sauvegardée.
func memoriser(a,e):
	var contenu=JSON.stringify({"id":ticket,"nom":nom,"modele":modele,"recus":recus,"retenus":retenus,"suivant":e.suivant})
	var sceau=a.signature_i("ecole137b:"+contenu,a.cle_i)
	if sceau=="":return false
	e.reprise_serie={"contenu":contenu,"sceau":sceau}
	e.pending=true
	e.sauver()
	return not e.pending

func verifier_reprise(a,e):
	var contenu=e.reprise_serie.get("contenu")
	if not contenu is String or contenu.length()>512 or not a.auto121i or not a.cle_i or not e.actif:return {}
	var sceau=a.signature_i("ecole137b:"+contenu,a.cle_i)
	if not sceau or sceau!=e.reprise_serie.get("sceau"):return {}
	var x=JSON.parse_string(contenu)
	if not x is Dictionary or not x.get("id") is String or x.id.length()!=32 or not x.id.is_valid_hex_number(false):return {}
	if x.get("nom") not in e.P.NOMS or not e.programmes.has(x.nom) or x.get("modele") not in ["Qwen 1,5B","Qwen 3B"]:return {}
	for k in ["recus","retenus","suivant"]:
		var v=x.get(k)
		if not v is float or not is_finite(v) or v<0 or v>2147483647 or floor(v)!=v:return {}
	if x.retenus>x.recus or x.recus>3:return {}
	return x

func reprendre(s,e):
	var x=verifier_reprise(s.a,e)
	if not x:
		e.reprise_serie={}
		e.noter("Termux • reprise ignorée • série invalide, désactivée ou association différente")
		e.sauver()
		return
	ticket=x.id
	empreinte=s.a.signature_i(ticket,s.a.cle_i)
	nom=x.nom
	modele=x.modele
	mouvement=nom=="Ahsoka"
	recus=int(x.recus)
	retenus=int(x.retenus)
	e.suivant=int(x.suivant)
	# Même si le premier accusé a été perdu, ne jamais recréer une demande au redémarrage.
	relecture=true
	confirme=false
	prochain=0
	etat="reprise de la série • vérification auprès de Termux"
	e.noter(nom+" • "+modele+" • reprise après fermeture • %d/3 déjà examinées"%recus)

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
	relecture=false
	recus=0
	retenus=0
	prochain=0
	etat="envoi au relais • en attente de confirmation"
	s.annuler()
	if not memoriser(s.a,e):
		e.reprise_serie={}
		effacer(s)
		s.echec("Sauvegarde impossible • aucune demande envoyée")
		return
	cycle(s,e)

func arreter(s,a):
	var e=s.get_node_or_null("/root/BibliothequeAlina128/Ecole134") if s.is_inside_tree() else null
	if is_instance_valid(e) and e.reprise_serie:
		e.reprise_serie={}
		e.pending=true
		e.sauver()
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
	var lecture=confirme or relecture
	if not lecture and s.motif_occupation():
		etat=s.motif_occupation()
		return
	if not s.diag.verifier68():return
	var envoi={"action":"lire" if lecture else "creer117","id":ticket}
	if not lecture:envoi.requete=question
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
	if phase in ["absent","annule"]:
		finir(s,e,FIN[phase])
		return
	var essais=rep.get("essais",[])
	if not essais is Array or essais.size()>3 or essais.size()<recus or (phase=="termine" and essais.size()!=3):
		finir(s,e,"série incomplète ou illisible")
		return
	if not confirme and phase in ["analyse","termine"]:
		confirme=true
		question={}
		e.noter(nom+" • "+modele+" • Termux a confirmé la série")
	var avant=recus
	for i in range(recus,essais.size()):
		if not essais[i] is String or essais[i].length()>2500:
			finir(s,e,"proposition illisible")
			return
		recus+=1
		if e.proposition(nom,essais[i],mouvement,modele,true):retenus+=1
	etat="ticket confirmé • propositions reçues %d/3 • retenues %d"%[recus,retenus]
	prochain=Time.get_ticks_msec()+2000
	if phase!="analyse":finir(s,e,FIN.get(phase,""))
	elif recus!=avant and not memoriser(s.a,e):etat+=" • sauvegarde en attente"

func finir(s,e,raison):
	var bilan=modele+" • propositions reçues %d/3 • retenues %d"%[recus,retenus]
	if raison:bilan+=" • "+raison
	e.noter(nom+" • "+bilan)
	e.dernier[nom]=bilan+("\n"+e.dernier.get(nom,"") if recus else "")
	e.prochaine_idee=e.maintenant+30.
	e.reprise_serie={}
	e.sauver()
	if e.pending:e.dernier[nom]+=" • sauvegarde en attente"
	effacer(s)
	s.etat=raison if raison else "Essai des compagnons terminé"
