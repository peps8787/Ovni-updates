extends SceneTree

# Cas contrôlés, profil de test vierge, hors partie du joueur.
class Terrain extends "res://ovni/Autonomie107.gd":
	func sol(_p:Vector3)->float:return 0.
	func autorise(_p:Vector3)->bool:return true
	func voie(v:Vector3)->Vector3:return v.normalized()
	func _exit_tree():pass

class Mur:
	var ferme:=false
	func blocked(_a:Vector3,b:Vector3)->bool:return ferme or absf(b.x)>1.8

func _initialize():run.call_deferred()

func run():
	await process_frame
	var n=preload("res://ovni/NeuronesAlina.gd").new()
	n.commencer121e(1)
	n.percevoir121e({"zone":"hall","pv":92,"energie":80,"amis":4,"ennemis":8,"groupe":5},3.,true,0.)
	assert(n.decider("Action",{"garde":.19,"assaut":0.})=="garde")
	assert(n.pilote.dernier_ecart121e.sans_risques=="assaut")
	assert(n.pilote.influences121e==1 and n.observations==0)
	print("ECART_OK ",n.pilote.dernier_ecart121e)
	var c=Terrain.new()
	root.add_child(c)
	c.set_physics_process(false)
	c.jeu={"manual":Mur.new()}
	c.position=Vector3(0,0,60)
	c.classe_r[0]={"murs":0,"replis":0}
	for i in 3:
		c.observation109.temps+=.2
		var pos=c.placer_r(0,Vector3(2.4,0,57),Vector3.FORWARD)
		assert(pos.is_finite()==(i==2))
		if i==2:assert(not c.jeu.manual.blocked(c.position,pos))
	c.jeu.manual.ferme=true
	assert(not c.placer_r(0,Vector3(2.4,0,57),Vector3.FORWARD).is_finite())
	c.action="trajet"
	c.latere=Vector3.RIGHT
	c.detour=2.
	c.essais={"k":"detour","p":Vector3(0,0,50)}
	c.mesure_detour121e(-.3)
	assert(c.tangente121e(Vector3.BACK)==Vector3.RIGHT)
	c.observation109.temps+=1.
	c.mesure_detour121e(-.15)
	assert(c.tangente121e(Vector3.BACK)==Vector3.LEFT)
	for enfant in [c.lame.rod,c.lame.flash,c.lame.arm,c.lame,c.pistolet]:
		if is_instance_valid(enfant) and not enfant.get_parent():enfant.free()
	c.free()
	print("TRAJET_OK")
	var p=preload("res://ovni/Performances116.gd").new()
	p.precedent={"zone":"hall","segment":0,"fps":40.,"image_ms":25.,"pic_image_ms":30.}
	var x=p.precedent.duplicate()
	x.charge=1
	p.comparer_arrivees121e(x)
	assert(not x.chute_arrivee)
	x.fps=18.
	x.image_ms=55.
	p.comparer_arrivees121e(x)
	assert(x.chute_arrivee)
	print("PERF_OK")
	var d=root.get_node("DiagnosticTemple47")
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	var a=d.atelier109
	var m=a.memoire
	m.d.nombre=1
	var src=a.IA.lignes()
	var f={"cle":"trajet","ligne":437,"original":src[437][1],"propose":src[437][1].replace("45.","40.5"),
		"raison":"Calcul vérifié • 45.0 → 40.5 (-10 %)\nTester une récupération plus rapide.","risque":"fatigue",
		"ms":30,"combat":1,"zone":"hall","occurrences":1,"statut":"brouillon","debut":0,
		"avant":a.SUIVI.bilan(),"apres":a.SUIVI.bilan()}
	f.id=a.IA.identifiant(f)
	m.d.journal.append(f)
	assert(m.sauver(),m.alerte)
	a.ouvrir()
	a.afficher(15)
	a.prochain_brouillon121e()
	assert(f.statut=="brouillon")
	a.decision_code(f,"refusée")
	assert(m.lire(m.FICHIER).journal[0].statut=="classée",a.statut)
	d.urgence()
	print("CONTROLES_OK")
	quit()
