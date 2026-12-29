extends "res://Temoin.gd"

class Operation extends RefCounted:
	var finished=false
	var frozen=false
	var visite92=false
	var temple_v9=true
	var units=[]

class Pilote extends RefCounted:
	var alina
	var rendu=false
	var jeu
	var observation109=preload("res://ovni/Observation109.gd").new()

var diagnostic
var labo
var o
var avant_poids:String
var avant_memoire:String
var avant_permis:Array

func preparer(jeu,g,d):
	diagnostic=d
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	labo=d.atelier109
	o=labo.observation121i
	assert(o.actif and o.fiches.is_empty())
	avant_poids=JSON.stringify(labo.neurones120.cerveau)
	avant_memoire=JSON.stringify(labo.memoire.d)
	avant_permis=labo.permis_w.duplicate()
	jeu.manual=Operation.new()
	d.corps70=Pilote.new()
	d.corps70.alina=g
	d.cible=weakref(jeu)
	set_meta("operation","ztt")
	labo.observer_s(d.corps70.observation109)
	assert(d.presence70() and o.session!="")

func observer(etape:String):
	diagnostic._physics_process(DT)
	if etape=="poste":assert(o.fiches.is_empty() and o.compte.refus==0)
	if etape=="marche":
		assert(o.fiches.size()==1)
		assert(o.fiches[0].indices.tentatives_refusees==150)
		assert(o.fiches[0].indices.refus_avec_voisins==150)

func verifier(jeu,g,d):
	print("BILAN_PHYSIQUE ",o.compte," ",o.fiches.size())
	assert(o.fiches.size()==2 and o.fiches[0].type=="blocage" and o.fiches[1].type=="relevé")
	var pose=o.fiches[1].indices
	assert(pose.brusque and pose.pic_m>.95 and pose.avant.has_all(["bassin","torse","tete","jambe_g","jambe_d"]))
	var u=SOLDAT.new()
	jeu.add_child(u)
	jeu.guards.append(u)
	u.setup(10)
	for cas in ["proximité","étage","passage","séparés","collision"]:
		u.position=g.position+{"proximité":Vector3(.58,0,0),"étage":Vector3(0,3,0),"passage":Vector3(.2,0,0),
			"séparés":Vector3(4,0,0),"collision":Vector3(.24,0,0)}[cas]
		for i in (15 if cas=="passage" else 85):observer("contacts")
		if cas!="collision":assert(o.fiches.size()==2)
	assert(o.fiches.size()==3 and o.fiches[2].type=="collision")
	print("COLLISION_OK ",o.fiches[2].indices)
	jeu.guards.erase(u)
	u.free()
	var a=jeu.actions
	var but:Vector3=g.position+Vector3.RIGHT*8.
	for cas in ["changement","pause","contrôle","atteint","mort","suspendu","déploiement","chaleur","délai"]:
		for i in 125:
			if cas=="pause" and i==61:
				paused=true
				d.mesurer121i(DT)
				assert(not o.actif_en_jeu)
				paused=false
			if cas=="contrôle":a.controlled=g
			if cas=="mort":g.health=0.
			if cas=="suspendu":g.suspended=true
			if cas=="déploiement":g.deploying=true
			if cas=="chaleur" and i==10:
				o.seconde_sonde=0.
				labo.thermique=func():return 2
			if cas=="délai" and i==60:d.mesurer121i(.5)
			observer("exclusion")
			var cible:Vector3=g.position if cas=="atteint" else but
			if cas=="changement" and i>=60:cible+=Vector3.FORWARD*5.
			a.pas_refuse121i.emit(g,cible,0)
		if cas=="chaleur":
			assert(not o.actif_en_jeu and o.etat.begins_with("Pause thermique"))
			labo.thermique=d.niveau109
		o.couper("Entre témoins")
		a.controlled=null
		g.health=g.max_health
		g.suspended=false
		g.deploying=false
		assert(o.fiches.size()==3,cas)
	print("EXCLUSIONS_OK")
	assert(avant_poids==JSON.stringify(labo.neurones120.cerveau))
	assert(avant_memoire==JSON.stringify(labo.memoire.d) and avant_permis==labo.permis_w)
	d.corps70=null
	d.cible=null
	labo.ouvrir()
	labo.afficher(22)
	assert(labo.texte.text.contains("blocage") and labo.texte.text.contains("collision"))
	labo.actions.get_child(0).pressed.emit()
	assert(not o.actif and not o.actif_en_jeu and o.generation==1,o.alerte)
	labo.actions.get_child(0).pressed.emit()
	assert(o.actif and o.generation==2)
	labo.afficher(14)
	labo.agir("export")
	var local=JSON.parse_string(FileAccess.get_file_as_string(labo.memoire.EXPORT))
	labo.exporter_vers121c(ProjectSettings.globalize_path("user://"))
	var tel=JSON.parse_string(FileAccess.get_file_as_string(labo.texte.text.split("\n")[1]))
	assert(local.cerveau121c.observation121i.fiches.size()==3)
	assert(JSON.stringify(local.cerveau121c.observation121i)==JSON.stringify(tel.cerveau121c.observation121i))
	assert(local.cerveau121c.has_all(["direct121e","innovation121f"]))
	var net=labo.neurones120
	labo.neurones120=null
	assert(JSON.parse_string(labo.donnees_tel()).cerveau121c.observation121i.fiches.size()==3)
	labo.neurones120=net
	print("EXPORTS_OK ",labo.statut)
	o.suivre(jeu,jeu.manual,DT,labo.surchauffe,false)
	assert(o.actif_en_jeu)
	d.urgence()
	assert(not o.actif_en_jeu and not d.ouvert60() and a.get_signal_connection_list("pas_refuse121i").is_empty())
	print("PHYSIQUE_OK")
