extends Node

# Un avis du pilote reste soumis aux contrôles de fraîcheur de l'atelier 109.
# Un essai créatif séparé utilise le modèle local de la même association.
const PREF="user://avis150.cfg"
var choix=ConfigFile.new()
var actif=true
var lie=0
var essai=0
var requete
var id_atelier=0
var vague=0
var derniere_vague=0
var ile=0
var entree=0
var statut=""

func _ready():
	var erreur=choix.load(PREF)
	actif=erreur in [OK,ERR_FILE_NOT_FOUND] and choix.get_value("combat","avis",true)==true

func preference():
	var s=get_parent().s
	if not is_instance_valid(s) or not s.autorise():return
	actif=s.a.parcours.actif
	choix.set_value("combat","avis",actif)
	if choix.save(PREF)!=OK:statut="Préférence valable pour cette session"
	if not actif:annuler()

func annuler():
	statut=""
	if is_instance_valid(requete):
		requete.cancel_request()
		requete.queue_free()
	requete=null

func _notification(quoi):
	if quoi==NOTIFICATION_APPLICATION_PAUSED or quoi==NOTIFICATION_EXIT_TREE:annuler()

func plage(s):
	var p=s.get_tree().get_first_node_in_group("iska147")
	if not p or not p.bataille or p.bataille.fin or p.pause:return null
	if not p.bataille.equipe.active or not p.bataille.front.plan.has("regles"):return null
	return p.bataille

func lire(s,e):
	if not is_instance_valid(s) or not s.autorise():
		annuler()
		lie=0
		return
	var a=s.a
	var b=s.diag.bouton_tactique121i
	if is_instance_valid(b) and not b.pressed.is_connected(preference):
		b.pressed.connect(preference)
	if not a.auto121i or a.cle_i=="" or not a.termux121h:
		lie=0
		annuler()
		return
	if lie!=a.get_instance_id():
		lie=a.get_instance_id()
		if actif and not a.parcours.actif:a.mode121i(true)
	if not actif or not a.parcours.actif or s.suspendu or get_tree().paused or a.surchauffe() or s.g.pause:
		annuler()
		return
	var m=plage(s)
	var c=s.diag.corps70
	var temple=not m and is_instance_valid(c) and not a.hors_combat.call() and a.parcours.bataille and is_instance_valid(e) and e.en_combat()
	if not m and not temple:
		annuler()
		return
	if is_instance_valid(requete):
		a.prochaine121i=maxi(a.prochaine121i,Time.get_ticks_msec()+800)
		if a.get_instance_id()!=id_atelier or (vague>0 and (not m or m.get_instance_id()!=ile or m.front.numero!=vague)) or (vague==0 and (not temple or c.get_instance_id()!=essai)):
			annuler()
		return
	if s.attente(true) or s.motif_occupation() or is_instance_valid(s.req) or s.serie.ticket or not s.relais_serie():return
	if Engine.get_frames_per_second()<10:return
	var demande
	if m:
		if m.get_instance_id()!=ile:
			ile=m.get_instance_id()
			derniere_vague=0
		var f=m.front
		if f.numero==derniere_vague or f.horloge-f.dernier<3. or not s.diag.verifier68():return
		derniere_vague=f.numero
		vague=f.numero
		var texte="Alina, propose un ordre inédit pour les alliés dans cette simulation de plage. Seulement du JSON entier. Axe de -9 à 9, avance de -6 à 9, écart de 0 à 7. Vague %d, pertes %d, adversaires %d, axe %d, avance %d, écart %d."%[vague,f.pertes,f.rouges.size(),f.ordres[0][0],f.ordres[0][2],f.ordres[0][4]]
		var props={}
		for k in ["axe","avance","ecart"]:props[k]={"type":"integer"}
		var schema={"type":"object","properties":props,"required":props.keys(),"additionalProperties":false}
		demande={"model":"local","stream":false,"max_tokens":40,"messages":[{"role":"user","content":texte}],"response_format":{"type":"json_object","schema":schema}}
		m.annoncer("Alina • je consulte Termux pour la vague %d"%vague)
	else:
		if c.get_instance_id()==essai or a.parcours.bataille.ms<6500 or not e.code("Ahsoka"):return
		if not s.diag.verifier68():return
		vague=0
		essai=c.get_instance_id()
		demande=e.Libre.demande(e.gestes,e.retour)
		for k in ["pistes_vierges","duree143"]:demande.erase(k)
		e.noter("Combat • demande de création locale")
	id_atelier=a.get_instance_id()
	a.prochaine121i=maxi(a.prochaine121i,Time.get_ticks_msec()+800)
	requete=a.requete_i(self)
	requete.use_threads=true
	requete.timeout=18. if m else 45.
	requete.body_size_limit=8192
	requete.request_completed.connect(recevoir.bind(requete,a.signature_i("combat150",a.cle_i)),CONNECT_ONE_SHOT)
	statut="Création locale en cours"
	if requete.request("http://127.0.0.1:18770/v1/chat/completions",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(demande))!=OK:
		annuler()
		statut="Termux indisponible"

func recevoir(resultat,http,_h,corps,r,sceau):
	if not is_instance_valid(r) or r!=requete:return
	requete=null
	r.queue_free()
	var s=get_parent().s
	if not actif or not is_instance_valid(s) or not s.autorise() or s.attente(true) or s.g.pause or get_tree().paused:return
	var a=s.a
	if not a.auto121i or not a.termux121h or s.suspendu or a.surchauffe() or not a.parcours.actif or a.get_instance_id()!=id_atelier or a.signature_i("combat150",a.cle_i)!=sceau or not s.diag.verifier68():return
	var j=JSON.new()
	var texte=""
	if resultat==OK and http==200 and j.parse(corps.get_string_from_utf8())==OK and j.data is Dictionary:
		var reponses=j.data.get("choices")
		if reponses is Array and reponses.size()==1 and reponses[0] is Dictionary and reponses[0].get("finish_reason","stop")=="stop":
			var msg=reponses[0].get("message")
			if msg is Dictionary and msg.get("content") is String and msg.content.length()<=2500:texte=msg.content
	statut="Création • réponse refusée" if http==200 else "Création • Termux indisponible"
	if vague:
		var m=plage(s)
		if not m or m.get_instance_id()!=ile or m.front.numero!=vague:return
		if j.parse(texte)==OK and j.data is Dictionary and j.data.size()==3:
			var x=[j.data.get("axe"),j.data.get("avance"),j.data.get("ecart")]
			if m.plage.ligne148(x,[-9,-6,0],[9,9,7]):
				var mesures=m.plage.entiers148(x)
				var ordre=m.front.plan.vagues[vague-1][0]
				ordre[0]=mesures[0]
				ordre[2]=mesures[1]
				ordre[4]=mesures[2]
				m.ordres150.append([vague,m.front.tick]+mesures)
				statut="Termux • ordre de base • axe %d, avance %d, écart %d"%mesures
		m.annoncer("Alina • "+statut,4.)
	else:
		var e=get_parent().get_node("Ecole134")
		if not e.en_combat() or not is_instance_valid(s.diag.corps70) or s.diag.corps70.get_instance_id()!=essai or not e.code("Ahsoka"):return
		if texte and e.proposition("Ahsoka",texte,true,"Qwen 3B"):statut="Création • geste retenu"
		e.noter(statut)
		e.prochaine_idee=e.maintenant+30.
