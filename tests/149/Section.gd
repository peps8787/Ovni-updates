extends SceneTree
# Un profil temporaire distinct par exécution. La simulation ne fait aucun appel distant.
var p
var m
var cfg=ConfigFile.new()
var empreinte
var deploiement
func _initialize():run.call_deferred()

func ouvrir():
	change_scene_to_file("res://iska/Plage.tscn")
	for i in 7:await process_frame
	p=current_scene
	p.set_process(false)
	assert(p.name=="Iska" and p.plan147==deploiement and not p.variante149)
	for taille in [Vector2i(1280,720),Vector2i(1920,864)]:
		root.size=taille
		await process_frame
		var vus=[]
		for b in p.interface.get_children():
			if not b is Button or not b.visible:continue
			var rect=b.get_global_rect()
			assert(p.interface.get_global_rect().encloses(rect))
			for autre in vus:assert(not rect.intersects(autre),b.text)
			vus.append(rect)
	p.bouton149.pressed.emit()
	assert(p.variante149 and p.plan147.vagues==deploiement.vagues and p.plan147.renfort==deploiement.renfort)
	assert(p.rapport148a().effectifs_adverses==[120,115,115] and p.valide147(p.plan147))
	assert(p.relief148 and p.relief148.multimesh.instance_count>50)
	var f=preload("res://iska/Front146.gd").new()
	f.reunir(p.armee)
	assert(p.placer148(p.plan147.abris.duplicate(true),f.obstacles) and p.deplaces148==0)
	p.bouton149.pressed.emit()
	assert(p.plan147==deploiement and p.rapport148a().test_3d.duree_s==52)
	p.bouton149.pressed.emit()

func toucher(point,etat,id=2):
	var e=InputEventScreenTouch.new()
	e.position=point
	e.pressed=etat
	e.index=id
	p._input(e)

func clic(nom):
	var xy=m.hud.boite(nom).get_center()
	toucher(xy,true)
	toucher(xy,false)

func jouer():
	p.essai.pressed.emit()
	m=p.bataille
	await process_frame
	assert(m.equipe.active and m.equipe.membres.size()==4 and m.equipe.membres.all(func(n):return n.visible))
	assert(m.front.obstacles.size()==29 and m.front.plan==p.plan147)

func run():
	if OS.get_environment("TEST_DUO")!="1" or FileAccess.file_exists("user://iska147.cfg"):
		quit(2)
		return
	await process_frame
	await ouvrir_initial()
	await ouvrir()
	await jouer()
	# Ni les frappes à plusieurs doigts, ni un toucher au sol en vue externe
	# ne doivent réorienter la canonnière.
	for exterieure in [false,true]:
		if exterieure:clic("vue")
		var cap=m.lacet
		var inclinaison=m.inclinaison
		var point=m.hud.boite("tir").get_center()
		toucher(point,true)
		var deux=m.hud.size*Vector2(.6,.58)
		toucher(deux,true,3)
		toucher(deux,false,3)
		for j in 5:m.avancer(.1)
		toucher(point,false)
		for j in 4:m.avancer(.1)
		toucher(deux,true)
		toucher(deux,false)
		assert(m.lacet==cap and m.inclinaison==inclinaison and not m.hud.feu)
	assert(m.tirs>=5)
	m.lacet=PI
	m.guider()
	assert(is_equal_approx(m.lacet,PI))
	m.lacet=0.
	m.position_pilote=Vector3(5,8.5,2)
	m.positionner()
	clic("rappel")
	assert(m.mode==m.Mode.DESCENTE and m.front.libre(m.arrivee-Vector3.UP*1.65,.8))
	for i in 33:m.avancer(.1)
	assert(m.mode==m.Mode.SOL and m.pouvoirs.corps.visible and not m.decor.canon.visible)
	print("VISEE_OK • deux vues, multitouch, cible arrière ignorée et descente au-dessus du blindé")
	await ouvrir()
	p.choix149.pressed.emit()
	await jouer()
	assert(m.mode==m.Mode.SOL and m.equipe.sessions==0 and m.equipe.style==0)
	var h=m.hud
	var k=m.pouvoirs
	clic("arme")
	assert(k.sabres)
	clic("tir")
	m.avancer(.1)
	assert(k.lames[0].visible and k.lames[1].visible)
	clic("arme")
	assert(not k.sabres)
	h.axe=Vector2.UP
	for j in 200:
		if j==36:h.axe=Vector2.ZERO
		m.avancer(.1)
	assert(m.equipe.impacts.all(func(v):return v>0) and m.equipe.essais>=m.equipe.impacts[1])
	print("EQUIPE_OK • impacts ",m.equipe.impacts," • tentatives sabre ",m.equipe.essais)
	# Ressources et cibles contrôlées dans ce banc d'effets uniquement.
	for i in [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14]:
		m.position_pilote=Vector3(0,1.65+k.hauteur,6)
		m.lacet=0.
		m.inclinaison=-.08
		m.vie=60
		for j in 6:m.front.rouges[j].pos=Vector3(.1*j,0,1-j*.5)
		k.recharge=0.
		k.energie=100.
		clic("pouvoirs")
		var t=m.front.tick
		m.avancer(.2)
		assert(h.palette and m.front.tick==t)
		var pos=h.case149(i).get_center()
		toucher(pos,true)
		toucher(pos,false)
		assert(k.utilisations==i+1 and not h.palette,k.NOMS[i])
		match i:
			3:assert(k.tenu.size()==1)
			4:assert(k.tenu.size()>=5)
			5:assert(m.vie==82.)
			6:assert(k.encaisser(7)==0 and k.bulle>0.)
			7:assert(k.vol>0.)
			8:assert(k.controle in k.allies)
			10:assert(k.allies.size()==5)
			11:assert(k.vitesse>0.)
			12:assert(k.vitesse<0.)
			13:assert(k.confus.size()==3)
			14:
				k.bulle=0.
				assert(k.encaisser(7)==0 and k.energie==100.)
		m.avancer(.1)
	for j in 25:m.avancer(.1)
	assert(k.vol==0. and k.hauteur==0. and k.tenu.is_empty())
	print("POUVOIRS_OK • 15 choix tactiles, ouverture suspendue, armes et retour du sabre")
	m.finir("Temps écoulé")
	assert(m.sauve149)
	clic("rejouer")
	for j in 7:await process_frame
	p=current_scene
	assert(p.variante149 and p.depart149==1)
	var doc=p.rapport148a()
	assert(doc.test_3d.details.pouvoirs==15 and doc.test_3d.details.sessions_equipe==1)
	assert(doc.test_3d.details.impacts.Ahsoka>0 and doc.base=="Assaut Bleu")
	assert(FileAccess.get_sha256(p.FICHIER)==empreinte)
	p.bouton149.pressed.emit()
	assert(p.plan147==deploiement and p.rapport148a().test_3d.duree_s==52)
	p.bouton149.pressed.emit()
	p.set_process(false)
	await jouer()
	assert(m.equipe.style==1 and m.equipe.sessions==1)
	print("MEMOIRE_OK • apprentissage et bilan séparés du projet d’origine")
	quit()

func ouvrir_initial():
	deploiement={"nom":"Assaut Bleu","renfort":30,"vagues":[[[2,80,5,9,2,1],[-3,95,2,7,3,2]],[[1,70,3,8,3,2],[0,100,4,8,4,3]],[[3,85,6,10,1,0],[-2,110,5,9,5,4]]]}
	for cle in ["plan","meilleur","teste"]:cfg.set_value("iska",cle,deploiement)
	cfg.set_value("iska","bilan",[112,33,52,16,5,0])
	assert(cfg.save("user://iska147.cfg")==OK)
	empreinte=FileAccess.get_sha256("user://iska147.cfg")
	await process_frame
