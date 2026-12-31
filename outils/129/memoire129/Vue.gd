extends VBoxContainer
const H=preload("res://memoire129/Historique.gd")
const R=preload("res://memoire129/Revision.gd")
const F=preload("res://ovni/Fiche109p.gd")
var service
var a
var h=H.new()
var r
var lancer:Button
var importer:Button
var choix:OptionButton
var precedent:Button
var suivant:Button
var resume:Label
var message:Label
var detail:Label
var resultats:Label
var infos:Label
var barre:ProgressBar
var dialogue:FileDialog
var retour:=0
var charge:=false
var abandon:=false
var defilement:ScrollContainer
var prochain:=0

func ligne(parent,texte,taille:=21,couleur:="d2e3f0")->Label:
	var t=a.label(parent,taille,couleur)
	t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	t.text=texte
	return t

func initialiser(s):
	service=s
	a=s.a
	retour=a.page
	process_mode=Node.PROCESS_MODE_ALWAYS
	add_theme_constant_override("separation",12)
	var haut=HBoxContainer.new()
	add_child(haut)
	ligne(haut,"ALINA     /     Mémoire complète",28,"66e4c4")
	a.bouton(haut,"Retour",fermer)
	var stop=a.bouton(haut,"STOP immédiat",a.arret.pressed.emit,"a13442")
	stop.action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS
	resume=ligne(self,"Lecture des archives locales…",24,"f0f7ff")
	var actions=HFlowContainer.new()
	add_child(actions)
	lancer=a.bouton(actions,"Tout autocorriger",basculer,"09685e")
	lancer.disabled=true
	importer=a.bouton(actions,"Lire un export JSON",choisir)
	importer.disabled=true
	a.bouton(actions,"Mes corrections",revoir)
	barre=ProgressBar.new()
	barre.custom_minimum_size.y=22
	barre.hide()
	add_child(barre)
	message=ligne(self,"",20,"ffda9d")
	defilement=ScrollContainer.new()
	defilement.size_flags_vertical=Control.SIZE_EXPAND_FILL
	defilement.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(defilement)
	var corps=VBoxContainer.new()
	corps.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	corps.add_theme_constant_override("separation",14)
	defilement.add_child(corps)
	resultats=ligne(corps,"",21,"66e4c4")
	resultats.hide()
	var nav=HBoxContainer.new()
	corps.add_child(nav)
	precedent=a.bouton(nav,"Plus ancien",decaler.bind(1))
	choix=OptionButton.new()
	choix.custom_minimum_size.y=54
	choix.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	choix.fit_to_longest_item=false
	choix.add_theme_font_size_override("font_size",21)
	choix.item_selected.connect(montrer)
	nav.add_child(choix)
	suivant=a.bouton(nav,"Plus récent",decaler.bind(-1))
	detail=ligne(corps,"")
	infos=ligne(corps,"",19,"a9c5db")
	charger.call_deferred()

func pret()->bool:
	return not abandon and is_instance_valid(a) and service.autorise() and a.vue_s==self and a.is_visible_in_tree() and a.hors_combat.call()

func charger():
	if charge or not pret():return
	h.charger(a.memoire)
	charge=true
	actualiser()
	message.text="Alina teste les règles locales et garde les pistes incertaines en brouillon. Tu peux annuler pendant les essais."
	if h.ids.is_empty():message.text="Aucun bilan complet disponible sur ce profil."
	if h.conflit:message.text="Bilans contradictoires. Autocorrection suspendue."

func actualiser():
	resume.text="%d / %d combats retrouvés    •    %d avec incidents    •    %d victoires au compteur"%[h.ids.size(),h.nombre,h.concernes,h.victoires]
	lancer.disabled=h.ids.is_empty() or h.conflit
	lancer.text="Tout autocorriger  ·  %d"%h.ids.size()
	importer.disabled=h.conflit or not h.nombre
	choix.clear()
	for n in h.ids:
		var c=h.parties[n]
		choix.add_item("Combat %d    •    %s    •    %d incident%s"%[n,"Victoire" if c.bilan.victoire else "Défaite",c.total,"s" if c.total>1 else ""])
	montrer(0)
	var lignes=["%d incidents retrouvés sur %d    •    %d parties interrompues hors total"%[h.retrouves,h.total,h.interrompus],
		"%d fiches détaillées conservées. Les %d combats récents restent disponibles pour l’analyse individuelle."%[h.traces.size(),h.derniers.size()]]
	if service.avertissement:lignes.append(service.avertissement)
	lignes.append_array(h.remarques.slice(0,5))
	infos.text="\n".join(lignes)
	resultats.hide()
	defilement.scroll_vertical=0

func decaler(sens):
	montrer(choix.selected+sens)

func montrer(i):
	precedent.disabled=i>=h.ids.size()-1
	suivant.disabled=i<=0
	if i<0 or i>=h.ids.size():
		detail.text="Les bilans apparaîtront ici dès la fin d’un combat avec Alina."
		return
	choix.select(i)
	var n=h.ids[i]
	var c=h.parties[n]
	var b=c.bilan
	var lignes=["%.1f s    •    %d PV    •    %d pertes    •    %s"%[b.ms*.001,b.pv,b.pertes,"Fiche détaillée" if h.traces.has(n) else "Bilan archivé"]]
	if h.traces.has(n):
		var fiche=h.traces[n]
		lignes.append("%d décisions    •    %d PV minimum"%[fiche.choix,fiche.minimum])
	if c.total==0:lignes.append("Aucun incident enregistré.")
	for k in c.categories:
		var cat=c.categories[k]
		var ex=c.erreurs.get(k,{})
		lignes.append("%s    ·    %d sur %d retrouvés"%[F.ALERTES[k],cat.retrouves,cat.total]+("    ·    %s à %.1f s"%[ex.zone,ex.ms*.001] if ex else ""))
	detail.text="\n".join(lignes)

func choisir():
	if not pret() or r or not charge or not service.collecte() or not a.verifier.call():
		message.text="Import suspendu. Vérifie le suivi et la mémoire."
		return
	if not is_instance_valid(dialogue):
		dialogue=FileDialog.new()
		dialogue.access=FileDialog.ACCESS_FILESYSTEM
		dialogue.file_mode=FileDialog.FILE_MODE_OPEN_FILE
		dialogue.filters=PackedStringArray(["*.json ; Export Alina"])
		dialogue.title="Relire un export Alina"
		dialogue.file_selected.connect(relire)
		add_child(dialogue)
		var telechargements=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if DirAccess.dir_exists_absolute(telechargements):dialogue.current_dir=telechargements
	dialogue.popup_centered_ratio(.88)

func relire(path):
	if not pret() or r or not charge or not service.collecte() or not a.verifier.call():return
	message.text=h.relire_export(a.memoire,path)
	actualiser()

func raison()->String:
	if not pret() or h.nombre!=a.memoire.d.nombre:return "La mémoire a changé. Rouvre cette page."
	var motif=service.indisponible()
	if motif!="":return motif
	if not a.ticket_disque_i().is_empty():return "Termine l’analyse en attente dans Mes corrections."
	if not a.verifier.call():return "Guardian a suspendu l’analyse."
	return ""

func basculer():
	if r:
		annuler()
		return
	if not charge or h.conflit or h.ids.is_empty():return
	var refus=raison()
	if refus:
		message.text=refus
		return
	r=R.new()
	r.commencer(h,a.memoire,service.suivi.bilans)
	barre.max_value=h.ids.size()+r.scores.size()+1
	barre.value=0
	barre.show()
	message.text="Préparation des essais…"
	importer.disabled=true
	lancer.text="Annuler l’analyse"
	resultats.hide()
	prochain=0

func _process(_dt):
	if not is_instance_valid(a) or not is_inside_tree() or abandon:return
	if not pret():
		annuler()
		if not service.veille and a.vue_s==self:fermer()
		return
	if not charge:charger()
	if not r:return
	if Time.get_ticks_msec()>=prochain:
		prochain=Time.get_ticks_msec()+500
		var motif=service.indisponible()
		if motif:
			annuler()
			message.text=motif
			return
	var debut=Time.get_ticks_usec()
	for i in 12:
		r.pas(a.memoire)
		if r.termine or Time.get_ticks_usec()-debut>=3200:break
	barre.value=r.cursor
	message.text="%d / %d combats parcourus    •    %d simulations locales"%[mini(r.cursor,h.ids.size()),h.ids.size(),r.simulations]
	if not r.termine:return
	var refus=raison()
	if refus:
		annuler()
		message.text=refus
		return
	message.text=r.enregistrer(a.memoire)
	var lignes=["%d simulations locales    •    %d combats écartés par le suivi"%[r.simulations,r.exclusions.size()]]
	if r.valide:
		for k in r.resultat:lignes.append("%s    ·    %s"%[F.ALERTES[k],r.resultat[k]])
	resultats.text="\n".join(lignes)
	resultats.show()
	defilement.scroll_vertical=0
	terminer()

func terminer():
	r=null
	barre.hide()
	importer.disabled=h.conflit or not h.nombre
	lancer.text="Tout autocorriger  ·  %d"%h.ids.size()

func annuler():
	if not r:return
	r.annule=true
	terminer()
	message.text="Analyse annulée. Aucune correction enregistrée."

func revoir():
	retour=15
	a.index_fiche=-1
	fermer()

func fermer():
	annuler()
	abandon=true
	if is_instance_valid(dialogue):dialogue.hide()
	if not is_instance_valid(a) or a.vue_s!=self:return
	a.vue_s=null
	a.colonne_s.show()
	queue_free()
	if service.autorise() and a.visible:a.afficher(retour)
