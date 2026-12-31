extends "res://examen127/Vue.gd"
const Session=preload("res://atelier128/Partie.gd")
const Scene=preload("res://atelier128/Relief.gd")
const Plan128=preload("res://atelier128/Plan.gd")
var bibliotheque
var zoom
var favori

func initialiser(s):
	super.initialiser(s)
	var entete=suspendre.get_parent()
	bibliotheque=Button.new()
	bibliotheque.text="Bibliothèque 3D"
	bibliotheque.add_theme_font_size_override("font_size",18)
	bibliotheque.add_theme_stylebox_override("normal",style("087460",10))
	entete.add_child(bibliotheque)
	entete.move_child(bibliotheque,1)
	favori=bouton(entete,"Garder",retenir)
	entete.move_child(favori,2)
	zoom=bouton(mode.get_parent(),"Zoom",zoomer)
	zoom.hide()

func retenir():
	if version and version.version:
		var oui=not g.favoris.get(g.mesures.cle(version),false)
		if g.noter({"type":"favori","carte":version.id,"version":version.version,"garder":oui}):
			menu()
			rafraichir()

func menu():
	super.menu()
	for i in g.liste.size():
		if g.favoris.get(g.mesures.cle(g.liste[-1-i]),false):
			choix.set_item_text(i,"★ "+choix.get_item_text(i))

func zoomer():
	if relief is Scene:
		relief.zoom=not relief.zoom
		zoom.text="Ensemble" if relief.zoom else "Zoom"
		relief.cadrer()

func basculer_vue():
	if relief or not version.get("extension128"):
		super.basculer_vue()
		if not relief:g.bib.liberer()
		return
	relief=Scene.new()
	relief.modeles.bib=g.bib
	carte.add_child(relief)
	mode.text="Plan"
	tourner.show()
	rafraichir()

func fermer():
	super.fermer()
	g.bib.liberer()

func actualiser_etat():
	super.actualiser_etat()
	if relief is Scene:
		var libre=not service.suspendu and not service.a.surchauffe()
		if libre!=relief.libre:
			relief.libre=libre
			relief.actualiser()

func changer_version(p):
	if relief and bool(p.get("extension128",false))!=(relief is Scene):
		carte.remove_child(relief)
		relief.queue_free()
		relief=null
		mode.text="3D"
		tourner.hide()
		g.bib.liberer()
	super.changer_version(p)

func basculer():
	if partie or not version.get("extension128"):
		super.basculer()
		return
	if test.disabled or not service.autorise() or not service.diag.verifier68():return
	session=Crypto.new().generate_random_bytes(8).hex_encode()
	partie=Session.new(version)
	suivi=false
	if not relief:basculer_vue()
	trace("debut",{"visite":partie.visite,"depart_test":partie.p.depart})
	section(0)

func trace(type,extra={}):
	if relief is Scene and relief.modeles.messages:extra.rendu=relief.modeles.messages.duplicate()
	if partie and partie.fin and type=="tour":extra.retour=partie.fin
	return super.trace(type,extra)

func rafraichir():
	super.rafraichir()
	var p=carte.p
	favori.visible=p.version>0
	favori.text="★ Gardée" if g.favoris.get(g.mesures.cle(p),false) else "Garder"
	bibliotheque.disabled=partie!=null
	zoom.visible=relief is Scene and partie!=null
	if relief is Scene:
		zoom.text="Ensemble" if relief.zoom else "Zoom"
		if relief.modeles.messages:alerte.text=relief.modeles.messages[0]
	if not partie and p.get("extension128"):
		test.disabled=Session.entree(p).is_empty()
		var raison=Plan128.bilan(p,true)
		if raison:alerte.text="Test en visite libre • "+raison
		else:alerte.text="Touche le terrain pour avancer ou un adversaire pour tirer."
	if onglet==1 and not partie and g.cartes.has(p.id) and p!=g.cartes[p.id]:
		var choix_retour=bouton(pouvoirs,"Repartir de cette version",restaurer.bind(p))
		pouvoirs.move_child(choix_retour,0)
	if onglet==2:
		texte(pouvoirs,g.mesures.resume(p),17,"7be5bc")
		for c in g.mesures.corrections(g.journal):
			if c.carte!=p.id or c.version!=p.version:continue
			texte(pouvoirs,"Objectif • "+c.objectif+"\nRisque • "+c.risque,17,"ffcf7e")
			var m=c.mesure_du_lot
			texte(pouvoirs,m.get("resultat","Rejeu en attente"))
			if m.has("apres"):
				texte(pouvoirs,"Lot • %d → %d PV, %d → %d blocages, %d → %d refus"%[m.avant.pv,m.apres.pv,m.avant.blocages,m.apres.blocages,m.avant.actions_refusees,m.apres.actions_refusees],16)
	if onglet!=0 or partie or not p.version:return
	var noms=[]
	for id in p.get("ressources",[]):noms.append(g.bib.fiches.get(id,{}).get("nom",id))
	if p.has("temple"):noms.append("Temple • copie du rez-de-chaussée")
	var resume=("Mission rendue" if p.fini else "En construction")+"   ·   "+p.date+" UTC\n"+p.note+"\nRessources • "+(", ".join(noms) if noms else "Formes du jeu")
	for o in p.objets.values():
		if o.has("talent"):resume+="\n"+o.nom+" • "+o.talent.nom+" • "+" ".join(o.talent.programme)
		if o.has("programme"):resume+="\n"+Plan128.decrire(o)
	for idee in p.get("idees",[]):resume+="\nÀ développer • "+idee.intention+" • "+idee.manque
	pouvoirs.move_child(texte(pouvoirs,resume,17,"90ebd1"),0)


func restaurer(p):
	if partie or not service.autorise() or not service.diag.verifier68():return
	service.annuler()
	if g.reprendre_version(p):derniere()

func _process(dt):
	if not partie or not version.get("extension128"):
		super._process(dt)
		return
	if service.autorise() and not service.a.surchauffe():super._process(dt)

func toucher(c,pouvoir=""):
	if not service.autorise() or service.suspendu or not service.diag.verifier68():return
	super.toucher(c,pouvoir)
