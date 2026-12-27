extends PanelContainer
# Le pont de Diagnostic47 fournit des opérations fermées, jamais une commande du modèle.
const LAB := preload("res://ovni/Simulation109.gd")
const IA=preload("res://ovni/Recherche109c.gd")
const REV := preload("res://ovni/Revision109.gd")
const OBS := preload("res://ovni/Observation109.gd")
const CAT := preload("res://ovni/Catalogue109.gd")
const SUIVI := preload("res://ovni/Suivi109b.gd")
var demande_c: HTTPRequest
var hors_combat: Callable
var depuis_fin := false
var retour109: Button
var index_fiche := -1
var fiche_code: VBoxContainer
const MENU := ["Mes progrès","Mes connaissances","Mes erreurs","Mes apprentissages",
	"Mes simulations","Mes créations","Analyser un combat","Lancer un entraînement",
	"Réviser mes leçons","Recherche IA","Comparer les solutions",
	"Code proposé","Décisions","Restaurer une version","Exporter mon travail","Mes corrections"]
var memoire = preload("res://ovni/Memoire109.gd").new()
var verifier: Callable
var disponible: Callable
var thermique: Callable
var quitter: Callable
var acquis: Callable
var actif := false
var ferme := false
var delai := 0.0
var controle := 0.0
var statut := ""
var proposition := {}
var selection := 0
var page := 0
var indice := 0
var titre: Label
var texte: Label
var stats: Label
var etat: Label
var actions: HBoxContainer
var liste: VBoxContainer
var lecture: ScrollContainer
var arret: Button
var graine: SpinBox

func configurer(g: Callable, libre: Callable, sonde: Callable, stop: Callable, retour: Callable, recherche: Callable, entre_parties: Callable) -> void:
	verifier=g
	disponible=libre
	thermique=sonde
	quitter=retour
	acquis=recherche
	hors_combat=entre_parties
	hide()
	set_process(false)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel",fond("091625",20))
	var colonne := VBoxContainer.new()
	add_child(colonne)
	colonne.add_theme_constant_override("separation",12)
	var haut := HBoxContainer.new()
	colonne.add_child(haut)
	var nom := label(haut,29,"66e4c4")
	nom.text="ALINA     /     Laboratoire 109c"
	nom.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	retour109=bouton(haut,"Retour",fermer)
	arret=bouton(haut,"STOP immédiat",stop,"a13442")
	arret.action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS
	stats=label(colonne,20,"b7cde0")
	var corps := HBoxContainer.new()
	colonne.add_child(corps)
	corps.size_flags_vertical=Control.SIZE_EXPAND_FILL
	corps.add_theme_constant_override("separation",18)
	var defilement := ScrollContainer.new()
	defilement.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	defilement.custom_minimum_size.x=344
	corps.add_child(defilement)
	liste=VBoxContainer.new()
	defilement.add_child(liste)
	liste.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for i in MENU.size():
		var b := bouton(liste,MENU[i],afficher.bind(i))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	liste.move_child(liste.get_child(15),1)
	var cadre := PanelContainer.new()
	cadre.add_theme_stylebox_override("panel",fond("12263a",18))
	corps.add_child(cadre)
	cadre.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var contenu := VBoxContainer.new()
	cadre.add_child(contenu)
	contenu.add_theme_constant_override("separation",12)
	titre=label(contenu,27,"f0f7ff")
	lecture=ScrollContainer.new()
	lecture.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	lecture.size_flags_vertical=Control.SIZE_EXPAND_FILL
	contenu.add_child(lecture)
	texte=label(lecture,21,"d2e3f0")
	texte.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	texte.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	texte.add_theme_constant_override("line_spacing",5)
	fiche_code=VBoxContainer.new()
	fiche_code.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	fiche_code.add_theme_constant_override("separation",12)
	lecture.add_child(fiche_code)
	actions=HBoxContainer.new()
	contenu.add_child(actions)
	etat=label(colonne,18,"ffcf89")
	etat.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func fond(couleur: String, marge: int) -> StyleBoxFlat:
	var f := StyleBoxFlat.new()
	f.bg_color=Color(couleur)
	f.set_corner_radius_all(10)
	f.set_content_margin_all(marge)
	return f

func label(parent: Node, taille: int, couleur: String) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size",taille)
	l.add_theme_color_override("font_color",Color(couleur))
	parent.add_child(l)
	return l

func bouton(parent: Node, nom: String, fonction: Callable, couleur := "1c354c") -> Button:
	var b := Button.new()
	b.text=nom
	b.custom_minimum_size=Vector2(120,54)
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",fond(couleur,12))
	b.add_theme_stylebox_override("hover",fond("28536a",12))
	b.add_theme_stylebox_override("pressed",fond("087765",12))
	parent.add_child(b)
	b.pressed.connect(fonction)
	return b

func ouvrir() -> void:
	if ferme or not verifier.call(): return
	depuis_fin=false
	retour109.text="Retour"
	index_fiche=-1
	move_to_front()
	show()
	afficher(0)

func fermer() -> void:
	if ferme: return
	suspendre("Entraînement suspendu. Reprise manuelle.")
	hide()
	if not depuis_fin: quitter.call()
	depuis_fin=false

func arreter() -> void:
	# La dernière tranche non enregistrée peut être abandonnée. STOP ne lance aucune E/S.
	annuler_c()
	ferme=true
	actif=false
	set_process(false)
	hide()
	proposition={}

func conclure(b: Dictionary) -> void:
	if ferme or not verifier.call(): return
	annuler_c()
	var ok: bool = memoire.ajouter(b)
	index_fiche=-1
	if ok and not b.erreurs.is_empty(): chercher_c.call_deferred(int(b.id))
	selection=0
	indice=0
	proposition={}
	if visible: afficher(6)

func suspendre(message: String) -> void:
	var en_cours := actif
	actif=false
	set_process(false)
	if en_cours and not ferme: memoire.sauver()
	statut=message
	if visible: actualiser()

func surchauffe() -> bool:
	var niveau := int(thermique.call())
	return niveau>=2 or (OS.has_feature("android") and niveau<0)

func combat() -> Dictionary:
	if memoire.d.combats.is_empty(): return {}
	return memoire.d.combats[-1-clampi(selection,0,memoire.d.combats.size()-1)]

func erreur(b: Dictionary) -> String:
	var cles := []
	for cle in OBS.INDICES:
		if b.get("erreurs",{}).has(cle): cles.append(cle)
	return "" if cles.is_empty() else cles[indice%cles.size()]

func lancer(reps: int, seed109: int, reprendre := false) -> bool:
	if ferme or actif or not verifier.call() or memoire.bloque: return false
	if not disponible.call():
		suspendre("Attends la fin du combat ou mets le jeu en pause.")
		return false
	if surchauffe():
		suspendre("Suspension thermique. Laisse refroidir le téléphone ou vérifie la sonde Android.")
		return false
	if reprendre:
		if memoire.d.travail.is_empty(): return false
	else:
		if not memoire.d.travail.is_empty(): return false
		var b := combat()
		var cle := erreur(b)
		var cas := LAB.extraire(b.erreurs[cle]) if cle!="" else {}
		memoire.d.travail=LAB.serie(seed109,reps,cas,int(b.id) if not cas.is_empty() else 0)
		if not memoire.sauver(): return false
	delai=0.0
	controle=0.0
	actif=true
	set_process(true)
	return true

func _process(dt: float) -> void:
	if ferme or not actif: return
	delai-=dt
	controle-=dt
	if delai>0.0: return
	delai=0.10
	if not visible or not disponible.call():
		suspendre("Entraînement suspendu pendant le jeu.")
		return
	if controle<=0.0:
		controle=1.0
		if surchauffe():
			suspendre("Pause thermique. Reprise manuelle après refroidissement.")
			return
	var t: Dictionary = memoire.d.travail
	var depart := Time.get_ticks_usec()
	var avant: int = t.index
	var lot: Dictionary = t.lots[int(avant>=t.reps*8)]
	var succes := int(lot.succes[0]+lot.succes[1]+lot.succes[2]+lot.succes[3])
	LAB.avancer(t)
	var duree := Time.get_ticks_usec()-depart
	t.us+=duree
	t.max_us=maxi(t.max_us,duree)
	memoire.d.us+=duree
	memoire.d.essais+=4
	memoire.d.succes+=int(lot.succes[0]+lot.succes[1]+lot.succes[2]+lot.succes[3])-succes
	statut="En cours   •   %d / %d simulations   •   graine %d"%[t.index*4,t.reps*64,t.graine]
	if duree>2000: delai=0.5
	if t.index>=t.reps*16:
		memoire.d.series.append(t)
		if memoire.d.series.size()>8: memoire.d.series.pop_front()
		memoire.d.travail={}
		proposition={}
		suspendre("Série terminée. Aucun changement dans le jeu.")
		afficher(10)
		return
	if int(t.index)%32==0 and not memoire.sauver():
		suspendre("Travail suspendu. Vérifie le stockage.")
		return
	actualiser()

func actualiser() -> void:
	var d: Dictionary = memoire.d
	var taux := "%.1f %%"%(100.0*d.succes/d.essais) if d.essais else "—"
	stats.text="%d combats   /   %d victoires      •      %d simulations   /   %s de réussite      •      %.2f s de calcul"%[d.nombre,d.victoires,d.essais,taux,d.us/1e6]
	etat.text=memoire.alerte if memoire.alerte!="" else (statut if statut!="" else "Local   •   Guardian actif   •   Aucune intégration automatique")

func bilan(b: Dictionary) -> String:
	if b.is_empty(): return "Termine d’abord un combat avec Alina."
	var s := "Combat %d   /   %s   •   %.1f s   •   %d décisions\n"%[b.id,"Victoire" if b.victoire else "Défaite",b.ms/1000.0,b.choix]
	s+="Alina %d PV, minimum %d   •   escouade max %d/5   •   %d pertes confirmées\n"%[b.pv,b.minimum,b.max_groupe,b.pertes]
	s+="%d relevés moteur   •   %d FPS moyens relevés   •   physique max %.2f ms   •   %d Mio\n"%[b.mesures,b.fps,b.phys_us/1000.0,b.mio] if b.mesures else "Aucun relevé moteur.\n"
	for k in ["pistolet","frappe"]:
		s+="%s   •   %d touches, %d sans confirmation\n"%[k,b.compte.get(k+"_ok",0),b.compte.get(k,0)]
	var cle := erreur(b)
	if cle!="":
		var f: Dictionary = b.erreurs[cle]
		s+="\nObservation   /   %s   •   %.3f s   •   %s   •   %s\n%s\n%s\n"%[cle,f.ms/1000.0,f.zone,f.action,OBS.MOTIFS[cle],JSON.stringify(f.details)]
	else: s+="\nAucun indice enregistré.\n"
	s+="\nDerniers événements\n"
	for f in b.faits.slice(-8): s+="%.2f s   •   %s   •   %s   •   %d PV   •   énergie %d\n"%[f.ms/1000.0,f.action,f.type,f.pv,f.energie]
	return s

func serie() -> Dictionary:
	if memoire.d.travail: return memoire.d.travail
	return {} if memoire.d.series.is_empty() else memoire.d.series.back()

func commande(t: String) -> String:
	if ferme: return ""
	if t in ["etudie tes dix derniers combats et identifie tes principales erreurs","etudie tes dix derniers combats","analyse tes 10 derniers combats","mes erreurs"]: return memoire.analyser()
	if t in ["mes simulations","compare les solutions"]: return LAB.comparer(serie())
	if t in ["recherche une solution pour ameliorer les fps","analyse les fps"]: return profiler()
	if t in ["analyse cette map et propose une amelioration","analyse la map"]: return navigation()
	return ""

func profiler() -> String:
	var b := combat()
	if b.is_empty() or not b.mesures: return "Aucun relevé de combat."
	return "Combat %d • %d FPS sur %d relevés, physique max %.2f ms. "%[b.id,b.fps,b.mesures,b.phys_us/1000.0]+("Profiler les collisions et la fréquence des décisions." if b.phys_us>16667 else "Comparer appels de rendu et ombres avec Optimiser OFF puis ON.")+" Hypothèse à vérifier sur un trajet identique."

func navigation() -> String:
	var zones := {}
	for b in memoire.d.combats.slice(-10):
		for f in b.faits:
			if f.type=="blocage": zones[f.zone]=int(zones.get(f.zone,0))+1
	if zones.is_empty(): return "Aucun blocage dans les événements récents. Pas de diagnostic de carte."
	return "Blocages observés par zone • "+JSON.stringify(zones)+". Vérifier les dégagements de la zone la plus touchée. La géométrie reste à contrôler."

func progression() -> String:
	var d: Dictionary = memoire.d
	var acceptes := 0
	for v in d.decisions.values(): acceptes+=int(v.statut=="validée")
	var s := SUIVI.progres(d)
	s+="Avis pour examen externe   •   %d validés, %d refusés\n\n"%[acceptes,d.decisions.size()-acceptes]
	s+=profiler()+"\n\nRévisions d’API   /   exercices vérifiés par domaine\n"
	for k in d.lecons:
		var l: Dictionary = d.lecons[k]
		s+="%s   %d / %d   •   série %d\n"%[k,l.ok,l.essais,l.suite]
	if d.lecons.is_empty(): s+="Aucune révision.\n"
	s+="\n"+memoire.analyser()
	return s

func afficher(i: int) -> void:
	if ferme or not verifier.call(): return
	page=i
	texte.visible=i!=15
	fiche_code.visible=i==15
	titre.text=MENU[i]
	for n in liste.get_child_count():
		liste.get_child(n).add_theme_stylebox_override("normal",fond("09685e" if liste.get_child(n).text==MENU[i] else "1c354c",12))
	for b in actions.get_children():
		actions.remove_child(b)
		b.queue_free()
	lecture.scroll_vertical=0
	var d: Dictionary = memoire.d
	var b := combat()
	var cle := erreur(b)
	match i:
		0:
			texte.text=progression()
			bouton(actions,"Mes corrections",afficher.bind(15),"09685e")
		15: afficher_fiche()
		1:
			texte.text="Carnet GDScript 107–108   /   références pertinentes\n"
			var refs: String = acquis.call("navigation combat obstacle optimisation physique personnage")
			texte.text+=refs if refs!="" else "Aucune référence associée."
			texte.text+="\n\nExercices Godot 4.8\n"
			for c in CAT.COURS: texte.text+="%s   •   %s.%s\n%s\n"%[c[0],c[1],c[2],c[4]]
		2: texte.text=memoire.analyser()+"\n\n"+navigation()
		3:
			texte.text="Résultats distincts des combats et des simulations. Les reculs restent visibles.\n"
			for t in d.series:
				texte.text+="\nGraine %d   •   %d essais   •   "%[t.graine,t.index*4]+("aucun gain confirmé" if not t.retenu else LAB.POLITIQUES[int(t.retenu)])
			for j in range(1,4):
				var r := LAB.consolider(d.series,j)
				texte.text+="\n%s   •   %s   •   %d favorables, %d défavorables"%[LAB.POLITIQUES[j],r.avis,r.favorables,r.defavorables]
			for id in d.pistes:
				var p: Dictionary = d.pistes[id]
				texte.text+="\n%s  L%d   •   combat %d   •   %s"%[p.fonction,p.ligne,p.combat,d.decisions.get(id,{}).get("statut","à examiner")]
		4,10:
			texte.text=LAB.comparer(serie())
			if serie(): texte.text+="\nTranche maximale • %d µs\n"%serie().max_us
			texte.text+="\n"+"   /   ".join(LAB.NIVEAUX)
			bouton(actions,"Entraînement",afficher.bind(7),"09685e")
		5:
			texte.text="Bibliothèque locale   •   fiches de conception\n"
			for c in CAT.bibliotheque(d): texte.text+="\n"+"\n".join(c)+"\n"
			texte.text+="\nPour utiliser la palette d’une référence PNG ou JPEG, joins-la dans le studio existant."
			bouton(actions,"Combiner",agir.bind("fiche"))
			bouton(actions,"Créer une sentinelle 3D",agir.bind("robot"),"09685e")
		6:
			texte.text=bilan(b)
			if not b.is_empty():
				bouton(actions,"Autre combat",agir.bind("combat"))
				bouton(actions,"Autre indice",agir.bind("indice"))
				bouton(actions,"Simuler",afficher.bind(7),"09685e")
		7:
			texte.text="Quatre stratégies sur les mêmes tirages. Huit niveaux, puis contrôle sur des graines distinctes. Entraînement suspendu en combat actif.\n\n"
			if actif:
				texte.text+=LAB.comparer(serie())
				bouton(actions,"Suspendre",agir.bind("pause"))
			elif d.travail:
				texte.text+=LAB.comparer(serie())
				bouton(actions,"Reprendre",agir.bind("reprise"),"09685e")
				bouton(actions,"Abandonner la série",agir.bind("abandon"))
			else:
				texte.text+="Départ • "+("situations de référence" if cle=="" else "approximation de l’indice %s du combat %d"%[cle,b.id])+"\n\nGraine contrôlée   /   série courte ou longue"
				graine=SpinBox.new()
				graine.min_value=1
				graine.max_value=99999999
				graine.value=(109 if d.series.is_empty() else (int(d.series.back().graine)+101)%99999999+1)
				graine.custom_minimum_size.x=180
				actions.add_child(graine)
				bouton(actions,"192 essais",agir.bind("court"),"09685e")
				bouton(actions,"12 288 essais",agir.bind("long"))
		8:
			texte.text="Vérifie une paire de méthodes sur le moteur local. Les erreurs sont prioritaires lors des prochaines révisions. Aucun entraînement des poids de Qwen."
			bouton(actions,"Faire un exercice",agir.bind("revision"),"09685e")
		9,11,12:
			afficher(15)
			return
		13:
			texte.text="Restaurer la génération précédente de la mémoire 109. Tes combats, brouillons et décisions restent en vigueur. Les scripts et les journaux antérieurs sont inchangés."
			if not actif: bouton(actions,"Confirmer la restauration",agir.bind("restaurer"))
		14:
			texte.text="Le relais JSON inclut la mémoire 109, le journal des corrections avant et après, les séries, la tâche en cours et la proposition affichée. Les messages, clés et fichiers personnels sont exclus. L’export remplace le précédent."
			bouton(actions,"Exporter localement",agir.bind("export"),"09685e")
	actualiser()

func agir(nom: String) -> void:
	if ferme or not visible or not verifier.call(): return
	match nom:
		"pause": suspendre("Suspendu.")
		"court","long": lancer(3 if nom=="court" else 192,int(graine.value))
		"reprise": lancer(0,0,true)
		"abandon":
			if actif or page!=7: return
			memoire.d.travail={}
			memoire.sauver()
			statut="Série abandonnée. Les essais réalisés restent comptés."
		"combat","indice":
			if nom=="combat":
				selection=(selection+1)%maxi(1,memoire.d.combats.size())
				indice=0
			else: indice+=1
			proposition={}
		"fiche": statut=CAT.combiner(memoire)
		"robot": statut=CAT.personnage() if disponible.call() and not actif else "Termine le combat et suspends les essais."
		"revision":
			texte.text=CAT.reviser(memoire)
			actualiser()
			return
		"oui","non":
			if not proposition or page!=12: return
			statut="Décision enregistrée. Aucun code installé." if REV.decider(memoire,proposition,nom=="oui") else "Décision refusée ou déjà enregistrée."
		"restaurer":
			if actif: return
			statut="Mémoire restaurée." if memoire.restaurer() else "Aucune version restaurable."
			proposition={}
			selection=0
			indice=0
		"export":
			var copie := proposition.duplicate(true)
			copie.erase("references")
			statut="Export enregistré • "+memoire.EXPORT if memoire.exporter(copie,CAT.bibliotheque(memoire.d)) else "Échec de l’export."
	afficher(page)

# Écran partagé entre la fin de partie et le journal du laboratoire.
func ouvrir_fin(numero: int) -> void:
	if ferme or not hors_combat.call() or not verifier.call(): return
	if numero!=memoire.d.nombre or memoire.offre.is_empty(): return
	suspendre("")
	depuis_fin=true
	retour109.text="Voir le bilan"
	index_fiche=memoire.d.journal.find(memoire.offre)
	move_to_front()
	show()
	afficher(15)

func choisir_fiche(i: int) -> void:
	if ferme or not visible or page!=15: return
	index_fiche=memoire.d.journal.size()-1-i
	statut=""
	afficher(15)

func detail(parent: Node, message: String, taille: int, couleur: String) -> void:
	var l := label(parent,taille,couleur)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	l.text=message

func code(message: String, couleur: String, arriere: String) -> void:
	var boite := PanelContainer.new()
	boite.add_theme_stylebox_override("panel",fond(arriere,12))
	fiche_code.add_child(boite)
	detail(boite,message,19,couleur)

func afficher_fiche() -> void:
	for enfant in fiche_code.get_children():
		fiche_code.remove_child(enfant)
		enfant.queue_free()
	var d: Dictionary = memoire.d
	var journal: Array = d.journal
	if not d.combats.is_empty() and not d.combats.back().erreurs.is_empty() and hors_combat.call() and not demande_c:
		bouton(actions,"Relancer l’IA",chercher_c.bind(int(d.nombre)))
	titre.text="Alina   /   Proposition de fin de combat" if depuis_fin else "Mes corrections"
	if journal.is_empty():
		detail(fiche_code,"Aucune proposition enregistrée. Termine un combat avec Alina et démarre le modèle local dans Termux.",21,"d2e3f0")
		return
	if index_fiche<0 or index_fiche>=journal.size(): index_fiche=journal.size()-1
	var f: Dictionary = journal[index_fiche]
	var p := REV.modele(f.cle) if not f.has("raison") else {"fonction":IA.lignes()[int(f.ligne)][0],"fichier":REV.SOURCE,"ligne":f.ligne,"raison":f.raison,"risque":f.risque}
	if depuis_fin and f.statut=="brouillon" and f.combat!=d.nombre:
		titre.text="Alina   /   Un incident se répète"
	var historique := OptionButton.new()
	historique.custom_minimum_size.y=50
	historique.add_theme_font_size_override("font_size",20)
	historique.fit_to_longest_item=false
	historique.clip_text=true
	fiche_code.add_child(historique)
	for j in range(journal.size()-1,-1,-1):
		var h: Dictionary = journal[j]
		historique.add_item("Combat %d    /    %s    •    %s    ·    Ligne %d"%[h.combat,("IA • " if h.has("raison") else "109b • ")+SUIVI.NOMS[h.cle],h.statut,h.ligne])
	historique.select(journal.size()-1-index_fiche)
	historique.item_selected.connect(choisir_fiche)
	if p.is_empty():
		detail(fiche_code,"Version du script incompatible. Aucune modification.",20,"ffcf89")
		return
	detail(fiche_code,"%s   ·   %.1f s   ·   %d occurrence%s\n%s"%[f.zone,f.ms/1000.,f.occurrences,"s" if f.occurrences>1 else "",OBS.MOTIFS[f.cle]],20,"d2e3f0")
	detail(fiche_code,"%s   /   %s()   /   L%d"%[p.fichier.get_file(),p.fonction,p.ligne],18,"8cbbd6")
	code("Avant     "+f.original.strip_edges(),"ffc8bb","38242c")
	code("Après     "+f.propose.strip_edges(),"98f4d0","103d3b")
	detail(fiche_code,p.raison+"\nRisque possible • "+p.risque,19,"ffda9d")
	if f.statut in ["acceptée","retirée"]:
		detail(fiche_code,SUIVI.resultats(f),19,"d2e3f0")
	if demande_c:return
	if f.statut=="classée" or not SUIVI.conforme(f,d):
		detail(fiche_code,"Archive ou ligne déjà modifiée. Aucune action disponible.",19,"b7cde0")
		return
	if not hors_combat.call() or actif:
		detail(fiche_code,"Termine la partie et suspends l’entraînement pour modifier une ligne.",19,"ffcf89")
		return
	if f.statut in ["proposée","brouillon"]:
		# Garder la position des deux actions après la sauvegarde, même en cas de double appui.
		var brouillon := bouton(actions,"Enregistrer le brouillon",decision_code.bind(f,"brouillon"))
		if f.statut=="brouillon":
			brouillon.custom_minimum_size.x=brouillon.get_combined_minimum_size().x
			brouillon.text="Brouillon enregistré"
			brouillon.disabled=true
		bouton(actions,"Accepter et appliquer",decision_code.bind(f,"acceptée"),"09685e")
		detail(fiche_code,"La ligne acceptée sera utilisée dès le prochain combat. Tu pourras rétablir l’original ici.",18,"b7cde0")
	elif f.statut=="acceptée":
		bouton(actions,"Rétablir la ligne d’origine",decision_code.bind(f,"retirée"),"913d49")
	bouton(actions,"Mes progrès",afficher.bind(0))

func decision_code(f: Dictionary, choix: String) -> void:
	if demande_c or ferme or not visible or page!=15 or actif or not hors_combat.call() or not verifier.call(): return
	var journal: Array = memoire.d.journal
	if index_fiche<0 or index_fiche>=journal.size() or not is_same(f,journal[index_fiche]): return
	statut=SUIVI.decider(memoire,f,choix)
	afficher(15)

func annuler_c():
	if is_instance_valid(demande_c):
		demande_c.cancel_request()
		demande_c.queue_free()
	demande_c=null

func chercher_c(numero:int):
	if ferme or demande_c or actif or not hors_combat.call() or not verifier.call() or numero!=memoire.d.nombre:return
	if int(thermique.call())>=2:
		statut="Analyse suspendue • vérifie la température et la sonde."
		actualiser()
		return
	demande_c=HTTPRequest.new()
	add_child(demande_c)
	demande_c.max_redirects=0
	demande_c.timeout=120
	demande_c.body_size_limit=32768
	demande_c.request_completed.connect(reponse_c.bind(numero,demande_c),CONNECT_ONE_SHOT)
	statut="Alina analyse le combat %d avec le modèle local…"%numero
	if visible:afficher(15)
	if demande_c.request(IA.URL,["Content-Type: application/json"],HTTPClient.METHOD_POST,IA.requete(memoire.d))!=OK:
		reponse_c(-1,0,[],PackedByteArray(),numero,demande_c)

func reponse_c(resultat,code_http,_headers,body,numero,r):
	if r!=demande_c:return
	annuler_c()
	if ferme or not hors_combat.call() or not verifier.call() or numero!=memoire.d.nombre:return
	var d:Dictionary=memoire.d
	statut="Modèle local indisponible. Démarre Termux et touche Relancer l’IA."
	if resultat==OK and code_http==200:
		var f:=IA.lire(body,d)
		statut="Aucune nouvelle ligne conforme. Tu peux relancer l’analyse."
		if not f.is_empty():
			var ancien:Array=d.journal.duplicate(true)
			if d.journal.size()>=SUIVI.MAX_FICHES:
				for i in d.journal.size():
					if d.journal[i].statut in ["proposée","classée","retirée"]:
						d.journal.remove_at(i)
						break
			d.journal.append(f)
			if memoire.sauver():
				memoire.offre=f
				index_fiche=d.journal.size()-1
				statut="Proposition du modèle local • combat %d"%numero
				if not visible:ouvrir_fin(numero)
			else:d.journal=ancien
	if visible:afficher(15)
	else:
		var parent=get_parent()
		if parent.fiche.visible:parent.texte.text="ALINA • "+statut+"\n"+parent.texte.text
