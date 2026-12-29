extends SceneTree
# Profil jetable. Le contrôleur réel traite des choix et résultats contrôlés.
class Terrain extends "res://ovni/Autonomie107.gd":
	func _exit_tree():pass
	func autorise(_p:Vector3)->bool:return true

func _initialize():run.call_deferred()
func run():
	await process_frame
	var d=root.get_node("DiagnosticTemple47")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60())
	var a=d.atelier109
	var n=a.neurones120
	var c=Terrain.new()
	root.add_child(c)
	c.set_physics_process(false)
	c.neurones120=n
	c.jeu={"manual":{"frozen":false},"duo":{"actif":false}}
	c.action="trajet"
	c.autonomie="Libre"
	c.position=Vector3(0,0,50)
	n.commencer121e(1)
	c.percevoir121(Vector2i(3,8),3.)
	var b=n.innovation
	assert(c.marche121f({"direct":.2})=="direct" and b.idees.is_empty())
	var reference=n.empreinte121e()
	var cible=Vector3(0,0,46)
	var but=c.deplacer121(cible,.5)
	assert(c.choix_marche121 in ["direct","deborder","prudent"])
	assert(b.idees.size()==1)
	var f=b.idees[0]
	assert(f.observe==c.choix_marche121 and f.variante!=f.observe and f.variante!="tenir")
	assert(n.empreinte121e()==reference and b.resultats==0)
	assert(but==cible or c.choix_marche121=="deborder")
	c.conserver_traces121e(["trajet"])
	c.issue120(false)
	assert(b.resultats==0 and b.poids.is_empty())
	c.deplacer121(cible,.5)
	var m=c.choix_marche121
	var x=n.pilote.trace(m)[1]
	var avant=b.score(m,x)
	c.issue120(false)
	assert(b.resultats==1 and b.score(m,x)>avant)
	var apres=b.score(m,x)
	c.deplacer121(cible,.5)
	c.issue120(true)
	assert(b.resultats==2 and b.score(m,x)<apres)
	c.deplacer121(cible,.5)
	c.jeu.manual.frozen=true
	c.issue120(true)
	assert(b.resultats==2)
	var avant_lecture=b.comparaisons
	n.lecture_seule=true
	c.marche121f({"direct":0.,"prudent":0.})
	n.lecture_seule=false
	assert(b.comparaisons==avant_lecture)
	a.ouvrir()
	a.afficher(21)
	assert(a.titre.text=="Innovation" and "Variante" in a.texte.text)
	assert(a.actions.get_child(0).text=="Retenir n°1")
	a.actions.get_child(0).pressed.emit()
	assert(f.avis=="retenue")
	b.avis(1,f.id,false)
	assert(f.avis=="retenue")
	for zone in b.ZONES:
		for action in b.ACTIONS:
			b.proposer(zone,action,"tenir",["tenir","deborder"],n.pilote)
	assert(b.idees.size()==6 and b.idees.has(f))
	a.afficher(21)
	a.actions.get_child(1).pressed.emit()
	assert(b.idees[1].avis=="écartée")
	var ecartee=b.idees[1]
	var compteur=b.comparaisons
	b.proposer(ecartee.zone,ecartee.action,ecartee.observe,[ecartee.observe,ecartee.variante],n.pilote)
	assert(b.comparaisons==compteur)
	var rapport=JSON.parse_string(a.donnees_tel()).cerveau121c.innovation121f
	assert(rapport.consultatif and rapport.propositions.size()==6 and rapport.resultats_observes==2)
	assert(rapport.propositions[0].avis=="retenue" and rapport.propositions[1].avis=="écartée")
	print("INNOVATION_OK ",rapport.comparaisons," ",rapport.resultats_observes," ",rapport.propositions[0])
	b.proposer("hall","assaut","tenir",["tenir","deborder"],n.pilote,false,true)
	assert(b.idees.back().signal_jeu=="tir gêné" and "tirs" in b.idees.back().critere)
	n.commencer121e(2)
	assert(b.idees.is_empty() and b.poids.is_empty() and b.resultats==0)
	b.proposer("parvis","trajet","direct",["direct","prudent"],n.pilote)
	b.avis(1,b.idees[0].id,true)
	assert(b.idees[0].avis=="à examiner")
	for enfant in [c.lame.rod,c.lame.flash,c.lame.arm,c.lame,c.pistolet]:
		if is_instance_valid(enfant) and not enfant.get_parent():enfant.free()
	c.free()
	d.urgence()
	assert(not d.ouvert60())
	print("STOP_INNOVATION_OK")
	quit()
