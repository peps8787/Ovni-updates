extends RefCounted
const REV=preload("res://ovni/Revision109.gd")
const OBS=preload("res://ovni/Observation109.gd")
const URL="http://127.0.0.1:18770/v1/chat/completions"

static func regex(pattern:String)->RegEx:
	var r:=RegEx.new()
	r.compile(pattern)
	return r

static func lignes()->Dictionary:
	var source:=FileAccess.get_file_as_string(REV.SOURCE)
	var choix:={}
	if source.sha256_text()!=REV.EMPREINTE:return choix
	var fonction:=""
	var numero:=0
	var test:=regex("^(if|elif) .*?[<>]=?[ ]*[0-9.]+.*:")
	for ligne in source.split("\n"):
		numero+=1
		if ligne.begins_with("func "):fonction=ligne.substr(5).get_slice("(",0)
		if test.search(ligne.strip_edges()) and not "#" in ligne and not "is_instance_valid" in ligne:
			choix[numero]=[fonction,ligne]
	return choix

# Seules les constantes numériques après une comparaison et un filtre
# supplémentaire sur l'état du personnage peuvent différer du code vérifié.
static func valide(a:String,b:String)->bool:
	if a==b or b.length()>a.length()+90 or b.contains("\n") or b.contains("\r"):return false
	var garde:=regex("^(if |elif )((?:vie|energie|blocage|detour|touche_depuis|degats_recents|effectif108) *[<>]=? *[0-9]{1,3}(?:[.][0-9]{1,3})? and )")
	var m:=garde.search(b)
	var simple:=b
	if m and not a.begins_with(m.get_string()):
		simple=m.get_string(1)+b.substr(m.get_end())
	var nombre:=regex("([<>]=? *)([0-9]{1,5}[.]?[0-9]{0,4}|[.][0-9]{1,4})(?![a-zA-Z0-9_.])")
	var avant:=nombre.search_all(a)
	var apres:=nombre.search_all(simple)
	if avant.size()!=apres.size() or avant.is_empty():return false
	var reconstruit:=a
	var change:=simple!=b
	for i in range(avant.size()-1,-1,-1):
		var x:String=avant[i].get_string(2)
		var y:String=apres[i].get_string(2)
		if x==y:continue
		if absf(y.to_float()-x.to_float())>maxf(1.,x.to_float()*.5):return false
		if x.to_float()!=y.to_float():change=true
		reconstruit=reconstruit.left(avant[i].get_start(2))+y+reconstruit.substr(avant[i].get_end(2))
	return change and reconstruit==simple

static func identifiant(f:Dictionary)->String:
	return ("109c/"+REV.EMPREINTE+"/"+str(int(f.ligne))+"/"+f.propose).sha256_text()

static func conforme(f:Dictionary,source:Dictionary)->bool:
	if not source.has(int(f.ligne)) or not f.propose is String or not f.original is String:return false
	var a:String=source[int(f.ligne)][1]
	var indent:=a.left(a.length()-a.strip_edges().length())
	return a==f.original and f.propose.begins_with(indent) and valide(a.strip_edges(),f.propose.substr(indent.length())) and f.id==identifiant(f)

static func compiler(journal:Array)->GDScript:
	var anciens:=[]
	var actifs:=[]
	for f in journal:
		if f.statut!="acceptée":continue
		if f.has("raison"):actifs.append(f)
		else:anciens.append(f.id)
	var base:=REV.compiler(anciens)
	if not base or actifs.is_empty():return base
	var source:=lignes()
	var code:=base.source_code.split("\n")
	for f in actifs:
		if not conforme(f,source) or code[int(f.ligne)-1]!=f.original:return null
		code[int(f.ligne)-1]=f.propose
	var script:=GDScript.new()
	script.source_code="\n".join(code)
	if script.reload()!=OK or not script.can_instantiate():return null
	return script

static func requete(d:Dictionary)->String:
	var b:Dictionary=d.combats.back()
	var incidents:={}
	for cle in b.erreurs:
		incidents[cle]=[b.compte.get(cle,0),b.erreurs[cle].details]
	var occupe:={}
	var historique:=[]
	for f in d.journal:
		if f.statut=="acceptée":occupe[int(f.ligne)]=true
		if f.has("raison") and f.statut in ["acceptée","retirée","brouillon"]:
			historique.append([f.statut,f.ligne,f.propose,f.avant,f.apres])
	var msg:="Combat (victoire, PV, durée ms, incidents avec nombre et détails) "+JSON.stringify([b.victoire,b.pv,b.ms,incidents])
	msg+="\nEssais locaux (statut, ligne, code, avant, après) "+JSON.stringify(historique.slice(-4))
	var source:=lignes()
	var fn:=""
	for n in source:
		if occupe.has(n):continue
		if fn!=source[n][0]:
			fn=source[n][0]
			msg+="\nFonction "+fn
		msg+="\n%d %s"%[n,source[n][1].strip_edges()]
	var systeme:="Tu es Alina. Analyse les incidents, les essais et le code GDScript. Trouve toi-même la ligne la plus pertinente. Écris toute la ligne corrigée en conservant exactement sa syntaxe et ses espaces. Modifie seulement des seuils numériques après <, >, <= ou >= (écart maximum 50 % ou 1). Tu peux aussi ajouter juste après if ou elif une comparaison de vie, energie, blocage, detour, touche_depuis, degats_recents ou effectif108 à un nombre positif suivie de ' and '. Aucun autre changement. Réponds uniquement en JSON avec incident (clé observée), ligne (numéro entier), code (ligne complète sans indentation), raison et risque (textes français courts). Si rien ne convient, réponds {}."
	return JSON.stringify({"model":"local","stream":false,"temperature":0.2,"max_tokens":350,"response_format":{"type":"json_object"},"messages":[{"role":"system","content":systeme},{"role":"user","content":msg}]})

static func lire(body:PackedByteArray,d:Dictionary)->Dictionary:
	var rep=JSON.parse_string(body.get_string_from_utf8())
	if not rep is Dictionary or not rep.get("choices") is Array or rep.choices.is_empty():return {}
	var item=rep.choices[0]
	if not item is Dictionary or not item.get("message") is Dictionary or not item.message.get("content") is String:return {}
	var x=JSON.parse_string(item.message.content)
	if not x is Dictionary or not x.has_all(["incident","ligne","code","raison","risque"]):return {}
	for k in ["incident","code","raison","risque"]:
		if not x[k] is String or x[k].strip_edges()=="" or x[k].length()>480:return {}
	if typeof(x.ligne) not in [TYPE_INT,TYPE_FLOAT] or x.ligne!=int(x.ligne):return {}
	var n:=int(x.ligne)
	var src:=lignes()
	var b:Dictionary=d.combats.back()
	if not b.erreurs.has(x.incident) or not src.has(n):return {}
	var a:String=src[n][1]
	var fait:Dictionary=b.erreurs[x.incident]
	var vide:={"combats":0,"victoires":0,"pv":0,"ms":0,"cas":0}
	var f:={"cle":x.incident,"ligne":n,"original":a,"propose":a.left(a.length()-a.strip_edges().length())+x.code.strip_edges(),
		"raison":x.raison,"risque":x.risque,"combat":b.id,"ms":fait.ms,"zone":fait.zone,"occurrences":b.compte[x.incident],
		"statut":"proposée","debut":0,"avant":vide,"apres":vide.duplicate()}
	f.id=identifiant(f)
	if not conforme(f,src):return {}
	for h in d.journal:
		if h.statut=="acceptée" and h.ligne==n:return {}
		if h.id==f.id and h.statut in ["brouillon","retirée"]:return {}
	return f
