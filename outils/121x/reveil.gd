var prochain_reveil121x:=0
func reveil121x():
	if not auto121i or not reprise121h or ferme or fond121i or cle_i=="" or get_parent().prive79 or not verifier.call():return
	if Time.get_ticks_msec()<prochain_reveil121x:return
	prochain_reveil121x=Time.get_ticks_msec()+8000
	var jeton:=str(int(Time.get_unix_time_from_system()))+"-"+Crypto.new().generate_random_bytes(16).hex_encode()
	var r:=HTTPRequest.new()
	add_child(r)
	r.timeout=2.
	r.max_redirects=0
	r.body_size_limit=128
	r.request_completed.connect(func(_resultat,code,_headers,_body):
		r.queue_free()
		if code==204 and auto121i and not ferme and not termux121h:lien121i("réveil demandé")
	,CONNECT_ONE_SHOT)
	if r.request("http://127.0.0.1:18772/wake",["X-Alina: "+jeton,"X-Sign: "+signature_i("wake121x/"+jeton,cle_i)],HTTPClient.METHOD_POST)!=OK:r.queue_free()

func copier121x():
	if ferme or page!=16 or not verifier.call():return
	DisplayServer.clipboard_set(COMMANDE121X)
	statut="Colle dans une nouvelle session Termux. Garde la veille ouverte."
	actualiser()
