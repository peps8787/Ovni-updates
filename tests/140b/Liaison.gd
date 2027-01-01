extends SceneTree
# Ce test tourne sur les fichiers installés. Seul l'atelier hôte est réduit.
const Client=preload("res://auto134/ProgrammeTermux.gd")
const M=preload("res://auto134/Modeles.gd")
class Service extends Node:
	var a
	var diag
	var atelier109
	var vue={"visible":false}
	var serie=Client.new()
	var req
	var requete_ecole=false
	var etat=""
	var retour=""
	var actif=true
	var pending=false
	var reprise_serie={}
	var suivant=0
	var maintenant=0.
	var prochaine_idee=0.
	var dernier={}
	var bilan140=[]
	var origines=[]
	var ecrits=0
	var incidents=0
	var tentatives=0
	var annulations=0
	var cle_i=""
	var auto121i=true
	var envois=[]
	func _ready():
		a=self
		atelier109=self
		diag=self
		cle_i=FileAccess.get_file_as_string(OS.get_environment("CLE_BANC"))
	func signature_i(texte,cle):
		var h=HMACContext.new()
		assert(h.start(HashingContext.HASH_SHA256,cle.to_utf8_buffer())==OK)
		h.update(texte.to_utf8_buffer())
		return h.finish().hex_encode()
	func requete_i(parent):
		var r=HTTPRequest.new()
		r.max_redirects=0
		parent.add_child(r)
		return r
	func envoyer_i(r,texte,cle):
		assert(r.use_threads)
		var envoi=JSON.parse_string(texte)
		envois.append(envoi)
		if envoi.action=="annuler":
			annulations+=1
			if annulations==1:return FAILED
		elif envoi.action=="lire":
			tentatives+=1
			assert(r.timeout>=30)
			if tentatives<=2:return FAILED
		return r.request(OS.get_environment("URL_BANC"),["Content-Type: application/json","X-Alina: "+signature_i(texte,cle)],HTTPClient.METHOD_POST,texte)
	func verifier_i(headers,body,texte,cle):
		var recu=body.get_string_from_utf8()
		var signature=signature_i(texte+"\n"+recu,cle)
		for ligne in headers:
			if ligne.to_lower().begins_with("x-alina:") and ligne.substr(8).strip_edges()==signature:
				return JSON.parse_string(recu)
		return {}
	func transitoire137a(res,http):return res!=OK and http==0
	func cause137a(_res,_http):return "délai"
	func incident_relais137a(_res,_http,_meme):incidents+=1
	func blocage():return ""
	func attente(_ecole):return ""
	func motif_occupation():return ""
	func hors_combat():return true
	func autorise():return true
	func verifier68():return true
	func annuler():
		if is_instance_valid(req):req.queue_free()
		req=null
	func noter(_texte):pass
	func sauver():
		ecrits+=1
		pending=false
	func proposition(_nom,texte,_mouvement,origine,_serie):
		assert(texte!="")
		origines.append(origine)
		return true

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or not OS.get_environment("URL_BANC").begins_with("http://127.0.0.1:"):
		quit(2)
		return
	var s=Service.new()
	root.add_child(s)
	var c=s.serie
	c.ticket=Crypto.new().generate_random_bytes(16).hex_encode()
	var id=c.ticket
	c.empreinte=s.signature_i(id,s.cle_i)
	c.modele="Qwen 3B"
	c.nom="Ahsoka"
	c.mouvement=true
	c.question=preload("res://auto134/PartitionLibre.gd").demande([],"")
	c.question.merge({"cloudflare140":true,"diagnostic140a":true,"suivi140b":true})
	var vu32=false
	var vu3=false
	var fin=Time.get_ticks_msec()+10000
	while c.ticket and Time.get_ticks_msec()<fin:
		c.prochain=0
		c.cycle(s,s)
		await create_timer(.05).timeout
		if "32B • demande en cours" in c.etat:vu32=true
		if "Secours 3B • quota atteint" in c.etat:vu3=true
		if c.incidents>0:assert(c.ticket==id and c.confirme and s.incidents==0)
	assert(not c.ticket and c.recus==3 and c.retenus==2 and vu32 and vu3)
	assert(s.incidents==0 and s.tentatives>=5 and not s.reprise_serie)
	assert(s.origines==["Qwen 32B","Qwen 3B"] and "délai du 3B" in s.bilan140[1])
	for i in s.envois.size():
		assert(s.envois[i].id==id and s.envois[i].action==("creer117" if i==0 else "lire"))
	print("CLIENT_OK • 2 pertes, même série, 32B puis secours 3B, 2/3 retenus")
	var inconnu={"etat":"analyse","en_cours":{"moteur":"SENTINELLE","motif":"local","secondes":1}}
	assert(not M.suivi(inconnu,0) and not M.suivi({},0))
	assert(not M.valider140({"essais":["abc"],"origines":["Qwen 3B"],"motifs":["delai3b"]},true,1))
	c.ticket=Crypto.new().generate_random_bytes(16).hex_encode()
	c.empreinte=s.signature_i(c.ticket,s.cle_i)
	c.arreter(s,s)
	await create_timer(.3).timeout
	assert(s.annulations==2 and not c.ticket and s.envois[-1].id==s.envois[-2].id)
	print("ARRET_OK • nouvelle tentative sur le même ticket")
	quit()
