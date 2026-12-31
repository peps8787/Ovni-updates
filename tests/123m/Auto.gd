extends SceneTree
# Scénarios synthétiques sur les véritables observation, mémoire et compilateur.
var d
var a
var m
var auto
var j
func _initialize():run.call_deferred()

func jouer(cle: String, pv:=60, repetitions:=3, victoire:=true):
	var o=a.OBS.new()
	o.temps=30.
	o.choix=12
	o.minimum=pv
	o.ennemis=2
	var corps={"savoir":{"zone":"nef"},"vie":pv,"cahier":{"pic108":2},
		"action":"assaut","energie":60,"effectif108":3}
	if cle!="":
		for i in repetitions:o.noter(cle,corps)
	a.observer_s(o)
	var n=m.d.nombre
	o.finir(corps,victoire)
	assert(m.d.nombre==n+1)
	for i in 3:await process_frame
	print("Combat ",m.d.nombre," ",auto.etat," ",auto.bilans.size())

func attendre():
	for i in 94:await process_frame
	print(auto.etat)

func run():
	await process_frame
	d=root.get_node("DiagnosticTemple47")
	j=root.get_node("AlinaJournal123h")
	auto=root.get_node("AnalyseCombat123m")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	a=d.atelier109
	m=a.memoire
	for i in 4:await process_frame
	assert(auto.bouton and auto.bouton.visible and d.ouvert60())
	var source="res://ovni/Autonomie107.gd"
	var sha=FileAccess.get_sha256(source)
	var mode=OS.get_cmdline_user_args()[0]
	if mode=="protection":
		await jouer("ordre")
		await jouer("ordre")
		await attendre()
		assert(auto.bilans.back().simulation.favorable==false and m.d.journal.is_empty())
		await jouer("blocage")
		a.thermique=func():return 3
		await jouer("blocage")
		assert(auto.tache and auto.tache.serie.index==0)
		var offre=a.SUIVI.idee_r(m.d,m.d.combats.back(),"blocage")
		m.d.journal.append(offre)
		a.SUIVI.decider(m,offre,"refusée")
		assert(offre.statut=="classée")
		a.thermique=func():return 0
		auto.prochain_controle=0
		await attendre()
		assert(not auto.essai and m.d.journal.size()==1 and m.d.journal[0].statut=="classée")
		await jouer("blocage")
		assert(not auto.tache)
		var n=auto.bilans.size()
		d.prive79=true
		await jouer("defense")
		assert(auto.bilans.size()==n)
		d.prive79=false
		await process_frame
		await process_frame
		assert(auto.bilans.size()==n)
		print("OK simulation défavorable, chaleur, refus manuel et confidentialité")
	elif mode=="off":
		assert(not auto.actif)
		var total=auto.bilans.size()
		await jouer("blocage")
		assert(auto.bilans.size()==total and not auto.tache)
		print("OK préférence OFF conservée")
	elif mode=="reprise":
		assert(auto.actif and auto.essai and m.d.journal.back().statut=="acceptée")
		await jouer("blocage",20,7,false)
		assert(auto.essai and auto.essai.apres.n==1)
		await jouer("blocage",20,7,false)
		assert(not auto.essai and m.d.journal.back().statut=="retirée")
		assert(m.lire(m.FICHIER).journal.back().statut=="retirée")
		auto.bouton.pressed.emit()
		assert(not auto.actif)
		print("OK reprise et retrait après régression")
	else:
		assert(auto.actif and m.d.nombre==0)
		await jouer("blocage")
		assert(auto.bilans.size()==1 and not auto.tache and m.d.journal.is_empty())
		await jouer("blocage")
		await attendre()
		print("SIM ",auto.bilans.back())
		assert(auto.essai and m.d.journal.size()==1)
		var f=m.d.journal.back()
		assert(f.statut=="acceptée" and m.lire(m.FICHIER).journal.back().statut=="acceptée")
		var acteur=d.script70(source)
		assert(acteur.get_script().source_code.split("\n")[f.ligne-1]==f.propose)
		for piece in [acteur.lame.arm,acteur.lame.flash,acteur.lame.rod,acteur.lame,acteur.pistolet]:piece.free()
		acteur.free()
		print("OK correction compilée L",f.ligne)
		if mode!="initial":
			for i in 5:await jouer("",80)
			assert(auto.essai.is_empty() and m.d.journal.back().statut=="acceptée")
			var n=auto.bilans.size()
			j.stop_local=true
			await process_frame
			await jouer("defense")
			j.stop_local=false
			for i in 2:await process_frame
			assert(auto.bilans.size()==n)
			j.signaler("Bug signalé par le joueur")
			await jouer("defense")
			assert(auto.bilans.back().bug and not auto.tache)
			await jouer("defense")
			assert(not auto.tache)
			await jouer("defense")
			assert(auto.tache)
			d.stop()
			await process_frame
			await process_frame
			assert(not auto.tache and not d.ouvert60())
			print("OK maintien, suspension, bug, STOP")
	assert(FileAccess.get_sha256(source)==sha and d.integre())
	print("OK intégrité ",sha.left(10))
	quit()
