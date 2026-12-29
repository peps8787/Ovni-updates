extends SceneTree
# Copie jetable du jeu importée. Aucun appel de réseau ni profil du joueur.
# Les voisins et la pose au sol sont imposés. Le pas, les os, recover et
# l'interpolation sont ceux du projet de test.
const SOLDAT=preload("res://characters/Clone.gd")
const ACTIONS=preload("res://powers/Actions.gd")
const CORPS=preload("res://physics/Pantin.gd")
const DT=1./60.

class Voisin extends RefCounted:
	var position:Vector3
	var ragdoll
	func _init(p):position=p

class Monde extends Node3D:
	var guards=[]
	var actions
	var manual
	var walker=Node3D.new()
	var obo=self
	var crowd=self
	var scratch=[]
	var voisins=[]
	func query_radius(_p,_r,_s):return voisins
	func approach(_jeu,_g,direction):return direction

func _initialize():run.call_deferred()

func point(g,i):
	return g.parts[i].global_transform*CORPS.LIMBS[i][0]

func preparer(_jeu,_g,_d):pass
func observer(_etape:String):pass
func verifier(_jeu,_g,_d):pass

func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	var jeu=Monde.new()
	root.add_child(jeu)
	var projection=Node.new()
	projection.name="Projection"
	jeu.add_child(projection)
	jeu.add_child(jeu.walker)
	var a=ACTIONS.new()
	jeu.actions=a
	a.game=jeu
	a.spectator=true
	a.moving=true
	var g=SOLDAT.new()
	jeu.add_child(g)
	jeu.guards.append(g)
	g.position=a.command_ai.constrain(Vector3(0,0,85))
	g.setup(7)
	var ici:Vector3=g.position
	var objectif:=ici+Vector3.RIGHT*8.
	var trace=[]
	var mesures={"pas_us":0,"pas":0,"bloques":0,"evitements":0}
	a.mesure116=mesures
	preparer(jeu,g,d)
	for cas in ["poste","bloque","marche"]:
		jeu.voisins=[]
		if cas=="bloque":
			for dir in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
				jeu.voisins.append(Voisin.new(ici+dir*.85))
		var avant:Vector3=g.position
		var essais:int=mesures.pas
		var refus:int=mesures.bloques
		for i in 150:
			g.walking=false
			if cas!="poste":a.move_guard(g,objectif-g.position,DT)
			trace.append([g.position,g.walking])
			a.age+=DT
			observer(cas)
		var trajet:=avant.distance_to(g.position)
		print(cas," tentatives=",mesures.pas-essais," refus=",mesures.bloques-refus," trajet_m=",trajet," marche=",g.walking)
		assert((cas=="marche")==g.walking and (cas=="marche")== (trajet>1.))
		assert(mesures.bloques-refus==(150 if cas=="bloque" else 0))
	g.walking=false
	g.launch(Vector3.ZERO,Vector3.ZERO)
	# Position couchée contrôlée, sans conclure sur la chute qui y mène.
	var bascule:=Basis(Vector3.RIGHT,PI*.5)
	var sol:Vector3=g.position+Vector3.UP*.24
	for i in g.ragdoll.bones:
		var b=g.ragdoll.bones[i]
		b.global_transform=Transform3D(bascule,sol)*Transform3D(g.global_basis,b.global_position-g.global_position)
	var tete:Vector3=point(g,1)
	var bassin:Vector3=point(g,12)
	var racine:Vector3=g.global_position
	for i in 12:observer("sol")
	g.recover()
	observer("rattache")
	assert(g.rising==1. and g.ragdoll==null)
	var saut:=racine.distance_to(g.global_position)
	var pic:=tete.distance_to(point(g,1))
	var depart:=tete.y
	var duree:=0
	while g.rising>0. and duree<100:
		g._process(DT)
		observer("interpolation")
		var actuel:Vector3=point(g,1)
		pic=maxf(pic,tete.distance_to(actuel))
		tete=actuel
		trace.append([tete,point(g,12),point(g,0),point(g,3),point(g,5),g.rising])
		duree+=1
	print("releve images=",duree," racine_m=",saut," tete_delta_y_m=",tete.y-depart," tete_pic_m=",pic," bassin_m=",bassin.distance_to(point(g,12)))
	assert(duree>30 and g.rising==0. and tete.y-depart>1.)
	print("TEMOIN_OK ",JSON.stringify(trace).sha256_text())
	verifier(jeu,g,d)
	for n in [a.fx.output,a.fx,a.saber.arm,a.saber.flash,a.saber.rod,a.left_saber.arm,a.left_saber.flash,a.left_saber.rod,a.saber,a.left_saber,a]:
		if n is Node and not n.get_parent():n.free()
	jeu.free()
	quit()
