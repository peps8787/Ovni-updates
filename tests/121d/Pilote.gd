extends SceneTree
# Profil jetable. Tester la lecture, puis la persistance dans un second processus.
func _initialize():run.call_deferred()
func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	var args=OS.get_cmdline_user_args()
	var x=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var path="user://alina109.dat"
	if args[1]=="avant":
		assert(not FileAccess.file_exists(path))
		var texte=JSON.stringify(x.memoire)
		var f=FileAccess.open(path,FileAccess.WRITE)
		f.store_string(texte.sha256_text()+"\n"+texte)
		f.close()
	var h=FileAccess.get_sha256(path)
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var a=d.atelier109
	var n=a.neurones120
	assert(a.memoire.d==x.memoire)
	var exp=n.experience
	assert(exp.consultations==x.cerveau121c.experience.observations)
	assert(exp.effectifs.size()==x.cerveau121c.experience.effectifs.size())
	for k in exp.effectifs:assert(exp.effectifs[k]==x.cerveau121c.experience.effectifs[k])
	assert(n.consultations==(0 if args[1]=="avant" else 3))
	if args[1]=="avant":
		var c=d.script70("res://ovni/Autonomie107.gd")
		c.neurones120=n
		c.choisir120({"garde":0,"assaut":0},Vector2i(3,5))
		assert(n.consultations==1)
		c.choisir120({"halte":0},Vector2i(3,5))
		n.decider("Arme",{"sabre":0.,"pistolet":0.})
		assert(n.consultations==3)
		for enfant in [c.lame.rod,c.lame.flash,c.lame.arm,c.lame,c.pistolet]:
			if is_instance_valid(enfant) and not enfant.get_parent():enfant.free()
		c.free()
		assert(n.sauver())
	var j=JSON.parse_string(a.donnees_tel())
	assert(j.cerveau121c.reseau.consultations==3 and j.cerveau121c.reseau.observations==0)
	assert(j.cerveau121c.experience.consultations==exp.consultations)
	assert(j.memoire==x.memoire and h==FileAccess.get_sha256(path))
	print("PILOTE_OK ",args[1]," ",n.bilan().left(310))
	d.urgence()
	quit()
