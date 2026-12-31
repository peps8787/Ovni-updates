extends RefCounted

# Le contrôleur signé reste seul juge de la validité tactique. Une réponse
# arrivée après un changement de situation ne sert que de bilan à l'écran.
var suivie:=0
var dernier:=""
var depuis:=0
var session:=0

func afficher(s,p):
	var bouton=s.diag.get("bouton_tactique121i")
	if not is_instance_valid(bouton):return
	var message:String=p.etat
	var t=s.a.tentative121i
	if is_instance_valid(s.req):message="carte en cours • reprise automatique"
	elif t and is_instance_valid(s.a.requete121i):
		message+=" • %d s"%floori((Time.get_ticks_msec()-t.envoi)/1000.)
	elif not p.bataille:message="en attente de combat"
	if dernier and Time.get_ticks_msec()-depuis<60000:message+=" • "+dernier
	bouton.text="Réflexion Termux · ON · "+message

func observer(s,p):
	if not p or not p.actif or not s.a.auto121i or s.a.cle_i=="" or s.suspendu:
		oublier()
		return
	if session!=s.a.get_instance_id():
		oublier()
		session=s.a.get_instance_id()
	var a=s.a
	var r=a.requete121i
	if is_instance_valid(s.req):a.prochaine121i=maxi(a.prochaine121i,Time.get_ticks_msec()+750)
	if is_instance_valid(r) and a.tentative121i and p.etat=="avis en attente" and suivie!=r.get_instance_id():
		suivie=r.get_instance_id()
		r.request_completed.connect(recevoir.bind(weakref(s),suivie,a.tentative121i),CONNECT_ONE_SHOT)
	afficher(s,p)

func oublier():
	suivie=0
	dernier=""
	session=0

func recevoir(resultat,http,_entetes,corps,lien,id,t):
	var s=lien.get_ref()
	if not is_instance_valid(s) or not s.autorise() or s.suspendu or suivie!=id or s.a.get_instance_id()!=session:return
	var a=s.a
	if not a.auto121i or not a.parcours.actif or not a.parcours.bataille or a.cle_i=="" or a.garde121i()!="":return
	if resultat!=OK or http!=200 or corps.size()>8192:return
	if t.motif not in ["reçu","avis périmé","avis invalide"]:return
	var j=JSON.new()
	if j.parse(corps.get_string_from_utf8())!=OK or not j.data is Dictionary:return
	var choix=j.data.get("choices")
	if not choix is Array or not choix or not choix[0] is Dictionary or not choix[0].get("message") is Dictionary:return
	var brut=choix[0].message.get("content")
	if not brut is String or j.parse(brut.strip_edges().trim_prefix("```json").trim_suffix("```").strip_edges())!=OK:return
	var avis=j.data
	if not avis is Dictionary or avis.get("avis") not in ["garde","assaut","repli","trajet","veille"]:return
	if avis.get("raison") not in ["danger","énergie","objectif","distance","santé","incertitude"]:return
	depuis=Time.get_ticks_msec()
	dernier=("Avis reçu" if t.motif=="reçu" else "Bilan différé, hors combat direct")+" • "+avis.avis+" ("+avis.raison+")"
