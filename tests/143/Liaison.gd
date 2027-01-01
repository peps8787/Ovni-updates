extends SceneTree
# Ce test tourne sur les fichiers installés. Seul l'atelier hôte est réduit.
const Client=preload("res://auto134/ProgrammeTermux.gd")
const M=preload("res://auto134/Modeles.gd")
class EcoleBanc extends "res://auto134/Ecole.gd":
	# L'hôte de test remplace uniquement les conditions d'ouverture du studio.
	func blocage():return ""

class Service extends Node:
	var a
	var diag
	var atelier109
	var vue={"visible":false}
	var serie=Client.new()
	var req
	var requete_ecole=false
	var etat=""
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

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_DUO")!="1" or not OS.get_environment("URL_BANC").begins_with("http://127.0.0.1:"):
		quit(2)
		return
	var s=Service.new()
	root.add_child(s)
	var c=s.serie
	var e=EcoleBanc.new()
	root.add_child(e)
	e.set_process(false)
	e.set_physics_process(false)
	e.s=s
	e.rng.seed=177
	e.chercher("Ahsoka")
	e.priorite_geste=true
	c.modele="Qwen 3B"
	c.commencer(s,e)
	var id=c.ticket
	assert(id and e.reprise_serie)
	var vu32=false
	var vu3=false
	var fin=Time.get_ticks_msec()+10000
	while c.ticket and Time.get_ticks_msec()<fin:
		c.prochain=0
		c.cycle(s,e)
		await create_timer(.05).timeout
		if "120B • demande en cours" in c.etat:vu32=true
		if "Secours 3B • quota atteint" in c.etat:vu3=true
		if c.incidents>0:assert(c.ticket==id and c.confirme and s.incidents==0)
	assert(not c.ticket and c.recus==3 and c.retenus==1 and vu32 and vu3)
	assert(s.incidents==0 and s.tentatives>=5 and not e.reprise_serie)
	assert(e.bilan140[0]=="GPT-OSS 120B" and "délai du 3B" in e.bilan140[1] and "quota" in e.bilan140[2])
	assert(e.gestes.size()==1 and e.gestes[0].modele=="GPT-OSS 120B")
	var g=e.gestes[0]
	assert(g.poses.duree==12.75 and is_equal_approx(e.Libre.horloge(g.poses).duree,12.75))
	assert(not g.contact and g.idee=="DUALSPINBLADETWIST" and g.poses.saut==2 and g.poses.rythme=="35746")
	assert(e.faits.any(func(f):return "variante du geste 1" in f))
	var relu=EcoleBanc.new()
	relu.charger()
	assert(not relu.verrou and relu.gestes==e.gestes and relu.bilan140==e.bilan140)
	relu.free()
	print("CLIENT_OK • essai 1 signé, GPT-OSS 120B simulé, durée 12,75 s au banc 3D, hors combat, geste et bilan relus")
	for i in s.envois.size():
		assert(s.envois[i].id==id and s.envois[i].action==("creer117" if i==0 else "lire"))
	print("SECOURS_OK • même ticket après 2 pertes, quota au 2e essai, délai local puis doublon refusé")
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
