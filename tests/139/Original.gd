extends SceneTree
# Toutes les valeurs de pose ci-dessous appartiennent uniquement au test.
const Exemple=preload("../138/Libre.gd")
const Libre=preload("res://auto134/PartitionLibre.gd")
const I=preload("res://auto134/Invention.gd")

func _initialize():run.call_deferred()

func transformer(p,miroir,inverse):
	var autre=p.duplicate()
	for k in Libre.PISTES.size():
		var a=p[Libre.PISTES[I.MIROIR[k] if miroir else k]]
		var b=""
		for i in a.length():
			var n=int(a[a.length()-1-i if inverse else i])
			b+=str(8-n if miroir and I.INVERSION[k]<0 else n)
		autre[Libre.PISTES[k]]=b
	return autre

func run():
	if OS.get_environment("TEST_DUO")!="1":
		quit(2)
		return
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.verifier68())
	var e=root.get_node("BibliothequeAlina128/Ecole134")
	for i in 35:await process_frame
	var p=Exemple.ATTAQUE.duplicate()
	assert(e.autorise() and e.programmes.has("Ahsoka") and not e.gestes)
	var premier=p.merged({"idee":"Onde libre"})
	for nom in ["","  ","script()","Un nom beaucoup trop long",null,3]:
		assert(not e.proposition("Ahsoka",JSON.stringify(p.merged({"idee":nom})),true,"Qwen 3B"))
	assert(e.proposition("Ahsoka",JSON.stringify(premier),true,"Qwen 3B"),e.retour)
	assert("De zéro • Onde libre" in Libre.source(e.gestes[0]))
	var demande=Libre.demande(e.gestes,e.retour)
	assert(demande.pistes_vierges and demande.messages.size()==1)
	assert("Onde libre" not in JSON.stringify(demande) and p.orientation not in JSON.stringify(demande))
	assert(demande.response_format.schema.properties.size()==17)
	assert(JSON.stringify(demande).to_utf8_buffer().size()<8192)
	var bouge=p.merged({"brasG":"0526","hautG":"2244","lameG":"4242","coudeG":"0526"},true)
	var decale=p.duplicate()
	for k in Libre.PISTES:
		decale[k]=""
		for n in p[k]:decale[k]+=str(int(n)+1)
	var v=e.programmes.Ahsoka.version
	for proche in [p,p.merged({"rythme":"18","saut":4},true),decale,bouge,
			transformer(p,false,true),transformer(p,true,false),transformer(p,true,true)]:
		assert(not e.proposition("Ahsoka",JSON.stringify(proche.merged({"idee":"Autre nom"})),true,"Qwen 3B"))
		assert("variante du geste 1" in e.retour,e.retour)
	assert(e.programmes.Ahsoka.version==v and e.gestes.size()==1)
	# Une même courbe recopiée partout ne suffit pas, même s'il y a un saut.
	var copie=p.duplicate()
	for k in Libre.PISTES:copie[k]="345656"
	copie.saut=3
	assert("six articulations" in I.verifier(e,copie))
	# Les trois réponses du journal 138 reproduisaient la même courbe sur
	# onze, neuf puis huit articulations. Aucune ne doit passer comme inédit.
	for i in 3:
		var ancien=copie.duplicate()
		ancien.merge({"orientation":["236236","236236","123662"][i],"buste":["345656","345656","45656"][i],
			"tete":["45656","45656","345656"][i],"pas":"123456" if i==0 else "23456"},true)
		if i>0:
			for k in Libre.PISTES.slice(6):ancien[k]="23456"
		if i==2:
			ancien.genouG="45656"
			ancien.genouD="45656"
			ancien.lameG="123456"
		assert("six articulations" in I.verifier(e,ancien))
	print("REPETITIONS_OK • les trois jeux de pistes du journal 138 écartés")
	print("VARIANTES_OK • titre, tempo, saut, décalage, un bras, miroir, lecture inversée, courbe recopiée")
	var autre=p.merged({"orientation":"00","saut":2,"brasG":"4862","brasD":"223","idee":"Orbite"},true)
	# Remplir les autres cases par l'ancien format pour tester l'éviction.
	for i in range(2,13):
		e.gestes.append({"modele":"Qwen 1,5B","id":i,"poses":Exemple.ANCIEN,"departs":0,"impacts":0})
	assert(e.proposition("Ahsoka",JSON.stringify(autre),true,"Qwen 3B"),e.retour)
	e.gestes.clear()
	e.archives_libres.clear()
	e.charger()
	assert(not e.verrou and e.gestes.size()==12 and e.gestes.back().idee=="Orbite")
	assert(e.archives_libres.size()==1 and e.archives_libres[0]==p)
	assert(not e.proposition("Ahsoka",JSON.stringify(premier),true,"Qwen 3B"))
	assert("archivé" in e.retour,e.retour)
	print("ARCHIVE_OK • ancien format, titre et détection après sortie des 12 cases puis relance")
	d.stop()
	print("ORIGINAL_OK")
	quit()
