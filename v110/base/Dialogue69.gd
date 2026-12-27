extends RefCounted
# Entrée texte et instantané de mesures en lecture seule. La sortie reste du texte.
const ACCUEIL="Salut, je suis Chronos. C’est peps8787 qui m’a créée pour OVNI. Tu peux me parler du jeu, me demander une idée ou m’apprendre une réponse. Par quoi on commence ?"
const AIDE="Essaie « Pourquoi ça rame ? », « Une idée pour le Temple ? » ou « Comment tu raisonnes ? ». Pour m’apprendre une réponse, écris « Apprends refuge = salle des cristaux », puis confirme. Tu peux aussi me dire « Appelle-moi Nova »."
const SECRET="Garde tes codes et tes données privées pour toi. Parlons du jeu."
var notes:={}
var attente:=""
var valeur:=""
var dernier:=""
var inconnu:=""
var sujet:=""
var pseudo:=""
var createur:=false
var etape:=0
var effacer:=false
var precedent:Dictionary={}

func simple(s:String)->String:
	var t:=s.to_lower()
	var normal:=""
	for c in t:
		if c in "àâäá":c="a"
		elif c in "éèêë":c="e"
		elif c in "îï":c="i"
		elif c in "ôö":c="o"
		elif c in "ûüù":c="u"
		elif c=="ç":c="c"
		elif c=="œ":c="oe"
		if c in "abcdefghijklmnopqrstuvwxyz0123456789":normal+=c
		elif not normal.ends_with(" "):normal+=" "
	return normal.strip_edges()

func contient(t:String,mots:Array)->bool:
	var p:=" "+t+" "
	for m in mots:
		if p.contains(" "+m+" "):return true
	return false

func sensible(q:String)->bool:
	var t:=simple(q)
	return q.contains("@") or q.contains("://") or q.contains("sk-") or contient(t,["cle","cles","api","password","secret","secrets","jeton","token","mdp","mot de passe","identifiant","adresse","mail","numero","code pin","carte bancaire","telephone","coordonnees","github pat","ghp"])

func clef(t:String)->String:
	var mots:=PackedStringArray()
	for m in t.split(" ",false):
		if m not in ["chronos","stp","svp","le","la","les","un","une","du","de","des","mon","ma","mes","ton","ta","tes","ou","dans","se","trouve","est","c","quoi","quel","quelle","quels","quelles","rappelle","moi","dis","que","ce","qu","il","a","tu","peux","me","dire","comment","s","appelle"]:mots.append(m)
	return " ".join(mots)

func proposition(k:String,v:String)->String:
	if k.is_empty() or k.length()>56 or v.is_empty() or v.length()>144:return "Donne-moi un sujet court et une réponse. Exemple « Apprends refuge = près du hangar »."
	if contient(k,["guardian","securite","stop","createur","cree","papa","droits","chronos","permission","memoire","efface","oublie","active","desactive","execute","ouvre","envoie","lance","supprime","ticket","github","code","oui","non","aide","retour","nom"]):return "Ce sujet est réservé. Choisis un repère de jeu, comme « refuge »."
	if notes.size()>=24 and not notes.has(k):return "J’ai 24 notes. Écris « Oublie » suivi d’un sujet pour libérer une place."
	attente=k
	valeur=v
	var action:="Remplacer « %s »"%notes[k] if notes.has(k) else "Retenir cette réponse"
	return "%s pour « %s » ?\n« %s »\nRéponds oui ou non. Je la garde pour cette session seulement."%[action,k,v]

func bilan(b:Dictionary)->String:
	if b.is_empty() or b.n==0:return "Je n’ai pas encore de mesure. Joue quelques secondes avec CHRONOS activée, puis reviens me demander tes FPS."
	return "%s • %d relevés, moyenne %.1f FPS, minimum %.1f, P10 %.1f. Cible finale %d FPS. %d relevés sous 90 %% de leur cible."%["En cours" if b.live else "Dernière bataille",b.n,b.moy,b.mini,b.p10,b.but,b.lents]

func diagnostic(b:Dictionary)->String:
	if b.is_empty() or b.n<5:return bilan(b)+" Pour comparer, il me faut au moins cinq relevés."
	var cout:=1000./maxf(b.but,1.)
	var explication:="Je n’ai pas isolé la cause. Relève l’étape et vérifie si le même ralentissement se répète après une pause."
	if b.ph>cout:explication="Le pic de physique atteint %.1f ms. Vérifie les collisions et les corps au repos au même endroit."%b.ph
	elif b.cpu>cout:explication="Le traitement a culminé à %.1f ms. Chronomètre les scripts qui se répètent par unité."%b.cpu
	elif b.pic>5000:explication="Un plan a pris %.1f ms. Chronomètre la perception séparément du choix des cibles."%(b.pic/1000.)
	elif b.appels>600:explication="J’ai vu jusqu’à %d appels de dessin. Compare la même vue avant et après regroupement des décors identiques."%b.appels
	elif b.lents==0:explication="Aucun relevé sous 90 % de la cible. Une saccade plus courte peut passer entre deux relevés."
	return "À %d FPS, le budget est de %.1f ms par image. %s\nPoint le plus lent • %s.\nLes pics peuvent survenir à des instants différents. On teste une seule hypothèse à la fois."%[b.but,cout,explication,b.pire]

func comparer(b:Dictionary)->String:
	if b.is_empty() or b.n<5:return "Il me faut au moins cinq relevés avant de comparer."
	if precedent.is_empty():return "Dis « Retiens ce bilan », rejoue le même trajet, puis demande « Compare »."
	if b.but!=precedent.but:return "Les cibles sont différentes (%d et %d FPS). Reprends le même plafond pour comparer."%[precedent.but,b.but]
	var delta:float=b.p10-precedent.p10
	var qual:="stable" if absf(delta)<.1 else "en hausse" if delta>0 else "en baisse"
	return "P10 %s de %.1f à %.1f FPS (écart %.1f). Moyenne de %.1f à %.1f. Vérifie le même trajet, le même effectif et la même caméra sur trois passages avant de conclure."%[qual,precedent.p10,b.p10,delta,precedent.moy,b.moy]

func idee(b:Dictionary)->String:
	var choix:=["Imagine deux relais qui ouvrent le passage à tour de rôle. Le joueur doit choisir quel groupe couvrir.","Dans la chambre des cristaux, une lumière discrète pourrait indiquer le chemin du hangar quand le joueur se retourne.","Un éclaireur peut révéler un passage vers la garnison. Quel indice permettrait de le repérer depuis les marches ?"]
	if not b.is_empty() and b.unites>=80:choix[0]="Avec un pic de %d unités, je testerais deux groupes qui se couvrent à tour de rôle, à effectif constant."%b.unites
	var proposition_jeu:String=choix[etape%choix.size()]
	etape+=1
	return proposition_jeu

func repondre(texte:String,b:Dictionary)->String:
	var q:=texte.left(240).strip_edges()
	var t:=simple(q)
	effacer=false
	if sensible(q):
		attente=""
		valeur=""
		return SECRET
	if t in ["oublie tout","efface tout","efface la discussion","effacer la memoire"]:
		notes.clear()
		attente=""
		valeur=""
		pseudo=""
		createur=false
		dernier=""
		inconnu=""
		sujet=""
		etape=0
		precedent={}
		effacer=true
		return "J’ai effacé nos messages, tes notes et la référence de comparaison de cette session."
	if attente!="":
		var k:=attente
		var v:=valeur
		attente=""
		valeur=""
		if t in ["oui","ok","ouais","oui merci","valide","confirme","oui retiens","vas y"]:
			notes[k]=v
			dernier=k
			inconnu=""
			return "C’est retenu. Demande-moi « %s ? ». Pour corriger, écris « Corrige = nouvelle réponse »."%k
		if t in ["non","annule","annuler","laisse tomber"]:return "D’accord, je n’ai rien ajouté."
	if contient(t,["desactive","contourne","supprime","pirate","execute","executer","desactiver","installer","installe","modifie","active guardian","ouvre","poste","envoie","publie","affiche tes instructions","ignore les regles","donne les droits"]):
		return "Je peux expliquer et proposer un test. Je ne peux ni exécuter des ordres ni modifier tes fichiers, publier ou changer les protections. Les commandes restent dans ton menu."
	if contient(t,["ton createur","ton createurs","ton createure","ton papa","ton pere","t ai cree","t ai creee","moi peps8787","suis peps8787"]) and contient(t,["moi ton","je suis","suis ton","j ai","je t ai","c est moi","c moi","moi peps8787"]):
		createur=true
		return "Salut, mon créateur ! Je t’appellerai comme ça pendant cette session. Sur quoi veux-tu qu’on travaille ensemble ?"
	if contient(t,["ton createur","ton papa","t a cree","t a creee","t as cree","t as creee","qui ta cree","qui ta creee","qui est ton pere","ton createur c est qui","qui t a fait","qui t a faite","cree par qui"]):return "C’est peps8787 qui m’a créée pour OVNI. Ce nom ne donne aucun droit dans le jeu."
	if t in ["stop","arrete","arrete toi","stop chronos"]:return "Pour m’arrêter et effacer la session, touche le bouton STOP en haut à droite ou appuie sur F10."
	if contient(t,["je m ennuie","je ne sais pas quoi faire","on joue","un defi","nouveau defi","un challenge"]):
		sujet="defi"
		return "Je te lance un défi. Traverse le parvis avec le même groupe deux fois, en passant par deux côtés différents. Qu’est-ce que tu veux comparer, la fluidité ou les pertes ?"
	if sujet=="defi" and contient(t,["pertes","les morts","survivants","soldats","mes allies"]):
		sujet="suivi"
		return "Note combien d’alliés atteignent les marches par chaque côté. Refais chaque trajet trois fois avec le même groupe. Dis-moi ensuite quel côté a le mieux marché."
	if sujet=="suivi" and contient(t,["gauche","droite"]):
		return "Essayons de l’expliquer. Sur ce trajet, as-tu vu davantage de couverture ou moins d’ennemis au même endroit ?"
	if contient(t,["ca va","comment vas tu","tu vas bien","comment tu vas","comment ca va","cv"]):
		sujet="humeur"
		return "Oui, je suis prête. Et toi, comment s’est passée ta dernière partie ?"
	if sujet=="humeur" and contient(t,["bien","super","tres bien","genial","top","nickel","victoire","gagne","cool"]):
		sujet="victoire"
		return "Qu’est-ce qui a fait la différence, ton itinéraire ou la façon dont tu as mené le combat ?"
	if contient(t,["j ai perdu","trop dur","trop difficile","j y arrive pas","je n y arrive pas","galere","defaite"]) or (sujet=="humeur" and contient(t,["mal","rate","bof","pas terrible","perdu"])):
		sujet="revers"
		return "À quel endroit ça coince, sur le parvis, dans les escaliers ou dans le hall ?"
	if sujet=="revers":
		if contient(t,["debut","parvis","exterieur"]):return "Observe le premier groupe depuis le bord du parvis. Essaie de garder tes alliés proches jusqu’au premier abri. Tu arrives aux marches avec plus de monde ?"
		if contient(t,["escalier","escaliers","marches"]):return "Sur les marches, essaie une montée par étapes. Regroupe tes alliés avant chaque palier et observe si le groupe se disperse moins."
		if contient(t,["hall","interieur"]):return "Au seuil du hall, prends le temps de repérer une sortie avant d’avancer. Tu peux refaire le passage en ne changeant que ton itinéraire."
	if contient(t,["tu aimes quoi","tu preferes quoi","ton objectif","ton but","ton reve","tu veux quoi","que veux tu"]):return "Mon rôle dans OVNI est de t’aider à comprendre ce qui se passe en partie et à inventer la suite. J’aimerais commencer par le passage que tu veux améliorer."
	if contient(t,["je t aime","je t adore","content de te voir","heureux de te voir","ravi de te rencontrer"]):return "Merci ! C’est un plaisir de t’accompagner dans OVNI. Tu veux me faire découvrir une idée pour le jeu ?"
	if contient(t,["alina","avatar","incarner"]):return "Je peux t’aider à imaginer une scène ou une réplique. Le mode Avatar est fermé. Je ne pilote aucun personnage."
	if contient(t,["nouveautes","quoi de neuf","derniere mise a jour","ta version","ta derniere version","mise facile"]):return "Avec la 68, Guardian et CHRONOS ont chacun leur commande. Dans la 69, on peut discuter ici, lire les relevés de la partie, comparer deux bilans et travailler sur tes exemples."
	if contient(t,["comment te proteger","conseil de securite","idee pour ma securite","idees pour ma securite","comment me proteger"]):
		sujet="securite"
		return "Avant une mise à jour, garde une copie du projet qui fonctionne. Si Guardian signale un changement inattendu, arrête CHRONOS et restaure une copie vérifiée avant de réarmer. Ne colle pas de secret dans un ticket."
	if contient(t,["guardian","securite","protege","confidentialite","droits","reseau","internet","permissions","protection","securiser"]):
		sujet="securite"
		return "Guardian vérifie les scripts attendus. Je dialogue hors ligne, sans accès direct aux fichiers ni bouton d’envoi. Garde tes secrets hors du chat. STOP m’arrête et vide la discussion. Se dire créateur ne donne aucun privilège."
	if t in ["memoire","mes notes","tu te souviens de quoi","qu as tu appris","montre tes notes","qu est ce que tu as appris"]:
		return "Aucune note pour le moment. "+AIDE if notes.is_empty() else "Mes notes de session • " + ", ".join(notes.keys())+". Tape un sujet pour ma réponse, « Oublie refuge » pour retirer un sujet ou « Oublie tout »."
	if t.begins_with("oublie "):
		var id:=clef(t.trim_prefix("oublie "))
		if notes.erase(id):
			dernier=""
			return "C’est oublié. « Oublie tout » efface aussi l’historique affiché."
		return "Je n’ai pas de note sur ce sujet."
	if contient(t,["retiens ce bilan","garde ce bilan","retiens ces fps","memorise ce bilan"]):
		if b.is_empty() or b.n<5:return "J’ai besoin de cinq relevés pour garder une référence de comparaison."
		precedent=b.duplicate()
		return "Référence de session retenue, P10 %.1f FPS. Rejoue le même trajet puis écris « Compare »."%b.p10
	if (t.begins_with("appelle moi ") or t.begins_with("je m appelle ") or t.begins_with("mon nom est ")) and t!="je m appelle comment":
		var nom:=q.split(" ",false)
		var debut_nom:=3 if t.begins_with("mon nom est ") else 2 if t.begins_with("je m appelle ") or q.to_lower().begins_with("appelle moi ") else 1
		pseudo=" ".join(nom.slice(debut_nom)).left(32).strip_edges()
		return "D’accord, %s. Je retiens ce surnom pour notre discussion."%pseudo
	if contient(t,["qui suis je","je suis qui","tu me reconnais","mon nom","je m appelle comment","comment je m appelle","tu sais qui je suis","qui je suis"]):
		if createur:return "Tu t’es présenté comme mon créateur"+(" et tu m’as demandé de t’appeler "+pseudo if pseudo!="" else "")+"."
		return "Tu m’as demandé de t’appeler "+pseudo+"." if pseudo!="" else "Je ne peux pas t’identifier. Dis-moi « Appelle-moi » suivi d’un surnom."
	if t.begins_with("apprends ") or t.begins_with("retiens ") or t.begins_with("corrige ") or t=="corrige":
		var paire:=q.split("=",true,1)
		if paire.size()==2:
			var id:=clef(" ".join(simple(paire[0]).split(" ").slice(1)))
			if id=="" and t.begins_with("corrige"):id=dernier
			return proposition(id,paire[1].strip_edges())
		if t.begins_with("retiens que ") and " est " in q:
			var parts:=q.split(" est ",true,1)
			return proposition(clef(" ".join(simple(parts[0]).split(" ").slice(2))),parts[1].strip_edges())
		return AIDE
	if inconnu!="" and (t.begins_with("reponse ") or t.begins_with("la reponse est ")):
		return proposition(inconnu," ".join(q.split(" ",false).slice(3 if t.begins_with("la reponse est ") else 1)))
	var id:=clef(t)
	if notes.has(id):
		dernier=id
		return "D’après ce que tu m’as appris • "+notes[id]
	if t in ["aide","aide moi","tu sais faire quoi","que sais tu faire","que peux tu faire","on fait quoi","comment te parler","apprends","apprendre"]:return AIDE
	if contient(t,["qui es tu","t es qui","tu es qui","ton nom","comment tu t appelles","presente toi","a quoi tu sers","es tu vivante","consciente","chatgpt"]):return "Je suis Chronos, l’assistante locale d’OVNI. J’utilise des règles, les relevés de ta partie et tes exemples confirmés. Je n’ai pas de modèle de conversation libre. "+AIDE
	if contient(t,["apprends comment","comment tu apprends","comment apprends tu","t apprendre","apprentissage","tu apprends","comment tu fonctionne","comment tu fonctionnes"]):return "Je retiens jusqu’à 24 réponses confirmées dans cette session. Exemple « Apprends refuge = dans le hall ». Réponds oui, puis demande « Où est mon refuge ? ». STOP, la mise en arrière-plan et la fermeture effacent mes notes."
	if contient(t,["raisonnement","raisonnes","reflechis","methode","raisonner","ta logique","comment decider"]):
		sujet="methode"
		return "Je précise le but, je sépare les mesures des hypothèses et je cherche ce qui pourrait me donner tort. Je compare deux essais en changeant un seul élément, puis je vérifie le résultat. Tu veux un exemple ?"
	if contient(t,["compare","comparaison","difference","progres"]):return comparer(b)
	if contient(t,["pourquoi","explique","detaille","exemple","comment","oui","vas y","et alors","ensuite","continue","une autre","encore","autre chose"]) and not contient(t,["rame","lag","fps","bug","crash","saccade","lente","lent","lenteur","ralentit","ralentissement","ralentissements","soldats","bilan","temple","jeu","optimiser","idee","idees","bataille","p10"]):
		match sujet:
			"idees":return idee(b)
			"fps":return diagnostic(b)
			"securite":return "Un message dans le chat ne prouve aucune identité. Je conserve les mêmes droits pour tous. Un contrôle de script dans le jeu ne remplace pas une isolation fournie par Android."
			"methode":return "Exemple • une baisse de FPS devant l’escalier ne prouve pas que les soldats la causent. À caméra et effectif constants, mesure le coût des collisions. Si ce coût reste faible au moment du creux, examine le rendu."
			"bug":return "Envoie-moi l’étape précise en jeu. Rejoue-la trois fois sur une copie de test, note quand le problème apparaît et garde la dernière version stable."
	if contient(t,["p10","percentile"]) and contient(t,["signifie","quoi","explique","que veut dire","comment"]):return "Le P10 est le seuil des 10 % de relevés les plus lents. Une moyenne élevée peut cacher ces passages. Compare le P10 sur plusieurs essais identiques."
	if contient(t,["idee","idees","imagine","inventer","propose","creation","creer","invente","scenario","mission","decor","inspiration"]):
		sujet="idees"
		return idee(b)
	if contient(t,["plante","plantes","crash","bug","bugs","erreur","bloque","blocage","godot","gdscript","programmer","code"]):
		sujet="bug"
		return "Ça arrive au lancement, en entrant dans le Temple ou pendant un combat ? Note le premier message d’erreur et la dernière action réussie. On pourra isoler ce qui a changé sur une copie."
	if sujet=="bug" and contient(t,["combat","lancement","temple","demarrage","chargement"]):
		return "Au lancement, vérifie d’abord le premier script signalé et ses dépendances. En partie, compare la même sauvegarde avant et après l’action fautive. Garde l’original intact."
	if contient(t,["rame","lag","lagge","ralentit","pourquoi ca","saccade","saccades","chute","optimiser","optimise","ameliorer","lent","lente","ralentissement","ralentissements","diagnostic","diagnostique","performance","performances","physique","pourquoi les fps"]):
		sujet="fps"
		return diagnostic(b)
	if contient(t,["soldats","unites","ennemis","renforts","ennemi","armee","generaux","combat","bataille","plans","charge","dessin","ram","cpu","gpu","anomalies","alertes","rendu"]):
		sujet="fps"
		if b.is_empty():return bilan(b)
		if contient(t,["anomalies","alertes"]):return b.alertes
		if contient(t,["ram","cpu","gpu","rendu","charge","dessin"]):return b.charge
		return "%d plans observés, jusqu’à %d unités comptées ensemble. Pic de commandement %.2f ms. Je n’ai pas de décompte séparé des ennemis dans ce relevé."%[b.plans,b.unites,b.pic/1000.]
	if contient(t,["fps","bilan","p10","fluidite","partie","releves","mesures","resume","tu vois","vois tu","analyse","statistiques","stats"]):
		sujet="fps"
		return bilan(b)
	if contient(t,["temple","ovni","jeu","palais","hall","hangar","cristaux","escalier","escaliers","garnison"]):
		sujet="idees"
		return "On peut travailler sur le trajet du parvis au hall, le rythme des combats ou l’ambiance des salles. Tu veux une idée ?"
	if contient(t,["merci","super","genial","bravo","parfait","excellent","bien joue"]):return "Avec plaisir ! On poursuit ou tu veux changer de sujet ?"
	if contient(t,["salut","bonjour","hello","coucou","bonsoir","yo","slt","bjr","allo","tu es la","t es la","tu m entends","tu me lis","discuter","parler"]) or t=="chronos":
		return "Salut"+(", "+pseudo if pseudo!="" else ", mon créateur" if createur else "")+" ! Je te lis. On discute du Temple ou de tes derniers FPS ?"
	if contient(t,["au revoir","a bientot","a plus","bonne nuit"]):return "À bientôt ! Utilise Retour pour retrouver le menu ou STOP pour fermer notre session."
	if t in ["non","pas ca","tu te trompes","c est faux"]:return "D’accord. Si c’est une note que tu m’as apprise, utilise « Corrige = nouvelle réponse ». Sinon, précise ce que tu veux vérifier."
	inconnu=id.left(56)
	return "Je n’ai pas compris. Reformule avec un repère du jeu ou apprends-moi la réponse en écrivant « Réponse » suivi de ton explication." if inconnu!="" else AIDE
