extends Node
# Une instance par passe, sans redirection ni lecture bloquante.
signal fragment(texte:String, stats:String)
signal fin(texte:String, coupe:bool, stats:String, erreur:String)

var client:=HTTPClient.new()
var corps:=PackedByteArray()
var tampon:=PackedByteArray()
var lignes:=PackedStringArray()
var texte:=""
var envoye:=false
var termine:=false
var coupe:=false
var taille:=0
var debut:=0
var limite:=0
var dernier:=0
var premier:=-1
var prochain:=0
var change:=false
var vitesse:=0.
var jetons:=0
var fragments:=0
var accepte:=false
var prompt72:=-1.
var cache72:=-1
var lus72:=-1
var connexion72:=-1

func lancer(paquet:Dictionary, code:bool):
	process_mode=Node.PROCESS_MODE_ALWAYS
	debut=Time.get_ticks_msec()
	dernier=debut
	limite=debut+(540000 if code else 180000)
	corps=JSON.stringify(paquet).to_utf8_buffer()
	client.blocking_mode_enabled=false
	client.read_chunk_size=8192
	if client.connect_to_host("127.0.0.1",18770)!=OK:
		clore("Serveur local indisponible.")
	else:
		_process(0.)

func cancel_request():
	termine=true
	set_process(false)
	client.close()
	corps.clear()
	tampon.clear()
	lignes.clear()
	texte=""

func stats()->String:
	if premier<0:
		var phase72:="Connexion locale" if not envoye else ("Attente du serveur" if not accepte else "Premier texte en attente")
		return phase72+" • %.1f s"%((Time.get_ticks_msec()-debut)*.001)
	var metrique:="débit en attente"
	if vitesse>0.:
		metrique="%.1f tokens/s"%vitesse
	elif jetons>1 and dernier>premier:
		metrique="≈ %.1f tokens/s"%((jetons-1)*1000./(dernier-premier))
	elif fragments>1 and dernier>premier:
		metrique="%.1f fragments/s • tokens non fournis"%((fragments-1)*1000./(dernier-premier))
	var detail72:="  •  connexion %d ms"%connexion72
	if prompt72>=0.:detail72+="  •  lecture %.2f s"%(prompt72*.001)
	if lus72>=0 and cache72>=0:detail72+="  •  %d lus / %d en cache"%[lus72,cache72]
	return "Premier mot %.2f s  •  "%((premier-debut)*.001)+metrique+detail72

func clore(erreur:String=""):
	if termine:return
	termine=true
	client.close()
	set_process(false)
	fin.emit(texte,coupe,stats(),erreur)

func evenement():
	if lignes.is_empty():return
	var donnees:="\n".join(lignes).strip_edges()
	lignes.clear()
	if donnees=="[DONE]":
		clore("" if not texte.strip_edges().is_empty() else "Réponse vide.")
		return
	var json:=JSON.new()
	if json.parse(donnees)!=OK or not json.data is Dictionary:
		clore("Événement SSE invalide.")
		return
	var obj:Dictionary=json.data
	if obj.has("error"):
		clore("Erreur du modèle local.")
		return
	var temps=obj.get("timings")
	if temps is Dictionary:
		if temps.get("prompt_ms") is float:prompt72=temps.prompt_ms
		if temps.get("cache_n") is float:cache72=int(temps.cache_n)
		if temps.get("prompt_n") is float:lus72=int(temps.prompt_n)
		if temps.get("predicted_per_second") is float:vitesse=temps.predicted_per_second
		if temps.get("predicted_n") is float:jetons=int(temps.predicted_n)
	var usage=obj.get("usage")
	if usage is Dictionary and usage.get("completion_tokens") is float:jetons=int(usage.completion_tokens)
	var choix=obj.get("choices")
	if not choix is Array or choix.is_empty() or not choix[0] is Dictionary:return
	var c:Dictionary=choix[0]
	if c.get("finish_reason")=="length":coupe=true
	var delta=c.get("delta")
	if not delta is Dictionary or not delta.get("content") is String or delta.content.is_empty():return
	texte+=delta.content
	dernier=Time.get_ticks_msec()
	if premier<0 and not texte.strip_edges().is_empty():
		premier=dernier
		prochain=0
	fragments+=1
	change=true

func recevoir(bloc:PackedByteArray):
	taille+=bloc.size()
	if taille>4194304:
		clore("Flux trop volumineux.")
		return
	# Ne décoder qu'après réception du LF. Un caractère peut occuper quatre octets.
	tampon.append_array(bloc)
	var pos:=0
	while not termine:
		var sep:=tampon.find(10,pos)
		if sep<0:break
		var l:=tampon.slice(pos,sep).get_string_from_utf8().trim_suffix("\r")
		pos=sep+1
		if l.is_empty():evenement()
		elif l.begins_with("data:"):lignes.append(l.substr(5).trim_prefix(" "))
	if pos>0:tampon=tampon.slice(pos)
	if tampon.size()>262144:clore("Ligne SSE trop longue.")

func _process(_dt):
	if termine:return
	var t:=Time.get_ticks_msec()
	if t>=limite or (not envoye and t-debut>4000) or (premier>=0 and t-dernier>90000):
		clore("Délai dépassé.")
		return
	var debut_trame:=Time.get_ticks_usec()
	for i in 12:
		if client.poll()!=OK:
			clore("Serveur local indisponible • connexion interrompue.")
			return
		match client.get_status():
			HTTPClient.STATUS_CONNECTING,HTTPClient.STATUS_RESOLVING,HTTPClient.STATUS_REQUESTING:break
			HTTPClient.STATUS_CONNECTED:
				if envoye:
					clore("Flux interrompu avant la fin.")
					return
				envoye=true
				connexion72=Time.get_ticks_msec()-debut
				var entetes:=PackedStringArray(["Content-Type: application/json","Accept: text/event-stream"])
				if client.request_raw(HTTPClient.METHOD_POST,"/v1/chat/completions",entetes,corps)!=OK:
					clore("Serveur local indisponible.")
					return
				corps.clear()
			HTTPClient.STATUS_BODY:
				if not accepte:
					var code:=client.get_response_code()
					if code!=200:
						clore("HTTP %d • "%code+("réduis le contexte." if code in [400,413] else "modèle indisponible."))
						return
					accepte=true
				var bloc:=client.read_response_body_chunk()
				if bloc.is_empty():break
				recevoir(bloc)
				if termine:return
				if change and prochain==0:break
			_:
				clore("Serveur local indisponible • flux arrêté.")
				return
		if Time.get_ticks_usec()-debut_trame>=1800:break
	if t>=prochain and (change or premier<0):
		prochain=t+(65 if premier>=0 else 250)
		change=false
		fragment.emit(texte,stats())
