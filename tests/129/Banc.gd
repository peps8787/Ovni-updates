extends SceneTree
# Un profil temporaire distinct par invocation. Les exports éventuels restent locaux.
const M=preload("res://ovni/Memoire109.gd")
const H=preload("res://memoire129/Historique.gd")
const J=preload("res://ovni/Journal109s.gd")
const F=preload("res://ovni/Fiche109p.gd")
const R=preload("res://memoire129/Revision.gd")
var d
var a
var m
var ext
var suivi

func _initialize():run.call_deferred()

func session(n,faits,bilan):
	var id="%d-%020x"%[n,n]
	var lot={"version":1,"combat":n,"session":id,"faits":[]}
	for e in faits:
		var p=e.duplicate()
		p.rang=lot.faits.size()+1
		lot.faits.append(p)
	if bilan:lot.fin=bilan
	else:lot.point={"ms":100}
	assert(J.ecrire(J.DOSSIER+id+".lots",J.sceller(lot)+"\n"))

func jouer(cle:="",gagne:=true):
	var o=a.OBS.new()
	o.temps=30.
	o.choix=12
	o.minimum=60 if gagne else 0
	o.ennemis=2
	var corps={"savoir":{"zone":"hall"},"vie":o.minimum,"cahier":{"pic108":2},
		"action":"assaut","energie":60,"effectif108":3}
	if cle!="":
		for i in 3:
			o.temps+=.3
			o.noter(cle,corps,{"blocage_ms":520,"detour_ms":5500})
	var n=m.d.nombre
	a.observer_s(o)
	o.finir(corps,gagne)
	assert(m.d.nombre==n+1)

func attendre(n:=20):
	for i in n:await process_frame

func ouvrir():
	d.ouvrir109()
	a.afficher(15)
	await attendre()
	assert(ext.entree.visible and ext.raccourci.visible)
	ext.raccourci.pressed.emit()
	await attendre(3)
	var v=a.vue_s
	assert(is_instance_valid(v) and v.charge)
	print("DIMENSIONS ",v.size," / ",v.lancer.get_global_rect()," / ",root.get_visible_rect().size)
	assert(v.lancer.get_global_rect().end.x<=root.get_visible_rect().end.x and v.lancer.get_global_rect().end.y<=root.get_visible_rect().end.y)
	print("VUE ",v.resume.text," / ",v.h.retrouves," détails", " | ",v.h.remarques.slice(0,2))
	return v

func lancer(v):
	v.lancer.pressed.emit()
	assert(v.r!=null,v.message.text)
	var r=v.r
	for i in 1750:
		await process_frame
		if not v.r:break
	print(v.message.text," | ",r.simulations," simulations")
	assert(r.termine and r.valide and not v.r)
	return r

func run():
	if OS.get_environment("ALINA_TEST_129")!="1" or not OS.has_feature("linux") or OS.has_feature("android") or FileAccess.file_exists(M.FICHIER) or FileAccess.file_exists(M.FICHIER+".bak"):
		quit(2)
		return
	await attendre(2)
	var args=OS.get_cmdline_user_args()
	var prive=args.size()>1
	var data
	if prive:
		data=JSON.parse_string(FileAccess.get_file_as_string(args[1]))
		assert(data.format=="Alina-115-Tel-1")
		var base=M.new()
		base.d=data.memoire
		assert(base.valide(base.d) and base.sauver())
		if args[0]=="lots":
			for c in data.incidents.combats:session(int(c.combat),c.faits,c.bilan)
			session(int(base.d.nombre)+1,[{"type":"ordre","ms":10}],{})
	d=root.get_node("DiagnosticTemple47")
	ext=root.get_node("MemoireAlina129")
	suivi=root.get_node("AnalyseCombat123m")
	assert(d.integre())
	if d.verrou:d.activer68(d.raison!=d.OFF)
	if not d.actif:d.bascule()
	assert(d.ouvert60() and d.verifier68())
	a=d.atelier109
	m=a.memoire
	await attendre(50)
	assert(root.get_node("BibliothequeAlina128").rayon!=null)
	if not prive:
		var depot=load("res://atelier128/Depot.gd").new()
		assert(depot.preparer("res://models/Gant.glb","fichier")=="" and depot.total==1)
		var ref=depot.copier("Gant.glb")
		assert(ref and depot.lire(ref)==FileAccess.get_file_as_bytes("res://models/Gant.glb"))
		var vide=await ouvrir()
		assert(vide.h.ids.is_empty() and vide.lancer.disabled)
		vide.fermer()
		a.fermer()
		for i in 150:
			jouer("blocage" if i in [3,20,45,56,83,115,133] else "")
			if i%10==0:await attendre(4)
		await attendre(80)
	var avant=m.d.duplicate(true)
	var v=await ouvrir()
	if args[0]=="import":
		assert(v.h.ids.size()==16)
		v.relire(args[1])
		print("IMPORT ",v.message.text)
	if prive and args.size()>2:
		v.relire(args[2])
		print("PLUS ",v.message.text)
	if args[0]=="lots":assert(v.h.interrompus==1)
	if prive:
		var test=data.incidents.combats.duplicate(true)
		test[0].bilan.pv+=1
		assert(H.filtrer_lot(test,v.h.parties,int(m.d.nombre)).is_empty())
		test=data.incidents.combats.duplicate()
		test.append(test[0])
		assert(H.filtrer_lot(test,v.h.parties,int(m.d.nombre)).is_empty())
	assert(not v.h.conflit and v.h.ids.size()==m.d.nombre and v.choix.item_count==m.d.nombre)
	assert(v.h.ids.back()==1 and v.h.ids.front()==m.d.nombre)
	v.montrer(v.h.ids.size()-1)
	assert(v.precedent.disabled and v.choix.selected==m.d.nombre-1)
	v.suivant.pressed.emit()
	assert(v.choix.selected==m.d.nombre-2)
	assert(m.d==avant)
	suivi.basculer()
	v.basculer()
	assert(not v.r and not suivi.actif)
	suivi.basculer()
	var thermique=a.thermique
	a.thermique=func():return 3
	v.basculer()
	assert(not v.r)
	a.thermique=thermique
	v.lancer.pressed.emit()
	await attendre(2)
	assert(v.r!=null)
	v.lancer.pressed.emit()
	assert(not v.r and m.d==avant)
	var r=await lancer(v)
	for champ in avant:
		if champ!="journal":assert(avant[champ]==m.d[champ],champ)
	for i in avant.journal.size():assert(avant.journal[i]==m.d.journal[i])
	print("REVUE ",r.actives.size()," activation(s) / ",r.ajouts.size()," nouvelles fiches")
	var apres=m.d.journal.duplicate(true)
	var bis=await lancer(v)
	assert(bis.ajouts.is_empty() and m.d.journal==apres)
	var copie=M.new()
	for fiche in copie.d.journal:
		if fiche.id in r.actives:assert(FileAccess.file_exists("user://suivi129-"+R.marque(fiche)+".dat"))
	assert(not copie.bloque and copie.d.nombre==avant.nombre and copie.d.journal==JSON.parse_string(JSON.stringify(apres)))
	var h=H.new()
	h.charger(copie)
	assert(h.ids==v.h.ids and h.traces.size()>=v.h.traces.size())
	assert(a.IA.compiler(copie.d.journal)!=null)
	v.revoir()
	await attendre(12)
	assert(not is_instance_valid(a.vue_s) and a.colonne_s.visible and a.page==15)
	a.fermer()
	if not prive:
		assert(r.actives and r.simulations>0)
		jouer("blocage",false)
		jouer("blocage",false)
		await attendre(60)
		var cible=m.d.journal.filter(func(f):return f.id==r.actives[0])
		assert(cible[0].statut=="retirée",str(cible[0].apres))
		print("RETRAIT après régression confirmé")
		var etendu=H.new()
		etendu.charger(m)
		assert(etendu.ids.size()==152 and etendu.traces.has(150))
	var reprise=await ouvrir()
	reprise.lancer.pressed.emit()
	assert(reprise.r)
	var sauvegarde=m.d.journal.duplicate(true)
	var stop=reprise.get_child(0).get_child(2)
	stop.pressed.emit()
	await attendre(10)
	assert(not d.actif and not is_instance_valid(d.atelier109) and d.integre())
	assert(M.new().d.journal==JSON.parse_string(JSON.stringify(sauvegarde)))
	print("BANC_OK 129 ",args[0]," • relecture, double lancement, STOP et Guardian")
	d.fin()
	quit()
