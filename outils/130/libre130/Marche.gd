extends "res://atelier128/Partie.gd"
# Les décisions tactiques et les programmes sont identiques, les déplacements sont physiques.
var monde
var destinations={}
var marche=false
var cible_tir
var traversees=[]

func index(u):
	return "joueur" if u==heros else u.id+"#"+str(u.rang)

func avancer(u,c):
	destinations[index(u)]=c
	return true

func peut_tirer(u,cible):
	return monde.ligne(u,cible)

func tirer(u,cible):
	super.tirer(u,cible)
	monde.rayon(u,cible)

func placer():
	# La position réelle est résolue par les capsules au moment de l'apparition.
	pass

func activer(quand,choisi=""):
	if quand=="attente":
		if cible_tir:
			if peut_tirer(heros,cible_tir):
				tirer(heros,cible_tir)
				quand="tir"
			else:info="Tir refusé • obstacle ou portée"
		elif marche:quand="marche"
	if quand=="case" and traversees:
		var actuelle=heros.case
		var vues=[]
		for c in traversees:
			if c in vues or c==actuelle:continue
			heros.case=c
			super.activer("case")
			vues.append(c)
			if heros.case!=c:return
		heros.case=actuelle
	super.activer(quand,choisi)

func pas_libre(tir,pouvoir):
	cible_tir=tir
	destinations.clear()
	# Éviter de confondre deux corps distincts occupant la même case projetée.
	return jouer(heros.case,pouvoir)
