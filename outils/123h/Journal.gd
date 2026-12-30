extends CanvasLayer
# Diagnostic local uniquement. Aucune commande du joueur ou de l'IA n'est modifiée.
const CACHE := "user://alina-partie-123h.json"
const ANCIEN := "user://alina-precedente-123h.json"
const MAX_TYPES := 240
const MAX_ETAPES := 150
const MAX_ALERTES := 80
# Compilation conditionnelle car Godot 4.4 ne connaît pas la classe Logger.
const ADAPTATEUR := """
extends Logger
var verrou := Mutex.new()
var file := []
var ignores := 0
func _log_error(fonction:String, fichier:String, ligne:int, code:String, motif:String, _editeur:bool, genre:int, traces:Array[ScriptBacktrace]) -> void:
	verrou.lock()
	if file.size()>=256:
		ignores+=1
		verrou.unlock()
		return
	var pile:=[]
	for trace in traces:
		for i in mini(8,trace.get_frame_count()):
			pile.append([trace.get_frame_file(i),trace.get_frame_line(i),trace.get_frame_function(i)])
		if not pile.is_empty():break
	file.append([genre,fichier,ligne,fonction,(motif if not motif.is_empty() else code).left(600),pile,Time.get_ticks_msec()])
	verrou.unlock()
func prendre():
	verrou.lock()
	var lot=[file,ignores]
	file=[]
	ignores=0
	verrou.unlock()
	return lot
"""
var ecoute
var journal := ""
var curseur := 0
var attente := ""
var mode := "Journal moteur indisponible"
var erreurs := {}
var etapes := []
var alertes := []
var fiches := {}
var compte := 0
var ignores := 0
var debut := Time.get_datetime_string_from_system(false)
var dernier := {}
var derniere_scene := ""
var sonde
var sonde_id := 0
var etat_sonde := "En attente"
var prochain := 0
var prochain_lot := 0
var sauvegarde := 0
var derniere_image := 0
var marque := 0
var partie := false
var autorise := false
var deja_active := false
var dernier_op := 0
var stop_local := false
var panneau := VBoxContainer.new()
var titre := Label.new()
var info := Label.new()
var precedent:Button
var bouton_stop:Button
var bouton_bug:Button
var bouton_log:Button
var menu_alina:=Button.new()
var ouvert:=false
var statut_capture:=Label.new()
var confidentialite := RegEx.new()
var chemin_prive := RegEx.new()
var commun := RegEx.new()

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=112
	confidentialite.compile("(?i)(authorization|bearer|token|password|passwd|secret|api[_-]?key|x-alina|mot de passe|https?://|@.+[.]|[a-z0-9_-]{36,})")
	chemin_prive.compile("(?i)(?:(?<![a-z])[A-Z]:[\\\\/]|/(?:storage|data|home|Users|private|sdcard)/)[^\\n]+")
	commun.compile("([^ ()]+\\.(?:gd|cpp|h|cs|tscn|gdshader)):(\\d+)")
	interface()
	brancher()
	set_physics_process(true)

func brancher():
	if ClassDB.class_exists("Logger") and OS.has_method("add_logger"):
		var adaptateur:=GDScript.new()
		adaptateur.source_code=ADAPTATEUR
		if adaptateur.reload()==OK:
			ecoute=adaptateur.new()
			OS.call("add_logger",ecoute)
			mode="Erreurs Godot en direct"
			return
	var chemin:=str(ProjectSettings.get_setting("debug/file_logging/log_path",""))
	if ProjectSettings.get_setting_with_override("debug/file_logging/enable_file_logging") and chemin.begins_with("user://") and not ".." in chemin:
		journal=chemin
		mode="Journal Godot en attente"

func _exit_tree():
	if ecoute:
		OS.call("remove_logger",ecoute)
	if autorise:
		lire()
		sauver()
	detacher()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and autorise:
		lire()
		sauver()

func net(s:String)->String:
	var t:=s.left(480).strip_edges()
	if confidentialite.search(t):return "[contenu masqué]"
	return chemin_prive.sub(t,"[chemin masqué]",true)

func ajouter(genre:int,fichier:String,ligne:int,fonction:String,message:String,pile:Array,ms:int):
	var frames:=[]
	for p in pile:
		frames.append({"fichier":net(str(p[0])),"ligne":p[1],"fonction":net(str(p[2]))})
	var f:=net(fichier)
	var fn:=net(fonction)
	var msg:=net(message)
	var cle:=str([genre,f,ligne,fn,msg,frames.front() if frames else null])
	compte+=1
	if erreurs.has(cle):
		var e:Dictionary=erreurs[cle]
		e.nombre+=1
		e.fin_ms=ms
		return
	if erreurs.size()>=MAX_TYPES:
		ignores+=1
		return
	erreurs[cle]={"type":["erreur","avertissement","script","shader"][clampi(genre,0,3)],
		"fichier":f,"ligne":ligne,"fonction":fn,"message":msg,"pile":frames,
		"debut_ms":ms,"fin_ms":ms,"nombre":1,"contexte":dernier}

func ligne_log(s:String):
	var l:=s.strip_edges()
	if l.begins_with("ERROR:") or l.begins_with("WARNING:") or l.begins_with("SCRIPT ERROR:") or l.begins_with("SHADER ERROR:"):
		vider_attente()
		attente=l.left(600)
	elif not attente.is_empty() and (l.begins_with("at:") or l.begins_with("at ") or l.begins_with("[0]")):
		vider_attente(l)

func vider_attente(l:=""):
	if attente.is_empty():return
	var m:=commun.search(l)
	var genre:=2 if attente.begins_with("SCRIPT") else 1 if attente.begins_with("WARNING") else 3 if attente.begins_with("SHADER") else 0
	ajouter(genre,m.get_string(1) if m else "",int(m.get_string(2)) if m else 0,l.get_slice("(",0).trim_prefix("at: "),attente,[],Time.get_ticks_msec())
	attente=""

func lire():
	if ecoute:
		var lot:Array=ecoute.prendre()
		if not autorise:return
		ignores+=int(lot[1])
		for a in lot[0]:ajouter(a[0],a[1],a[2],a[3],a[4],a[5],a[6])
	elif journal!="" and FileAccess.file_exists(journal):
		var f:=FileAccess.open(journal,FileAccess.READ)
		if f==null:return
		mode="Journal Godot sur disque"
		if curseur>f.get_length():curseur=0
		if not autorise:
			curseur=f.get_length()
			attente=""
			return
		if f.get_length()-curseur>524288:
			curseur=f.get_length()-524288
			ignores+=1
		f.seek(curseur)
		for i in 500:
			if f.get_position()>=f.get_length():break
			ligne_log(f.get_line())
		curseur=f.get_position()
		f.close()

func detacher():
	if sonde:
		sonde.couper("Hors combat")
		sonde=null
	sonde_id=0

func alina():
	return get_node_or_null("/root/DiagnosticTemple47")

func permis()->bool:
	var d=alina()
	return not stop_local and (not d or (d.get("actif")==true and not d.get("verrou") and not d.get("prive79")))

func _physics_process(dt):
	if not autorise or not is_inside_tree():return
	var j=get_tree().current_scene
	var op=j.get("manual") if j else null
	var d=alina()
	var a=d.get("atelier109") if d else null
	var o=a.get("observation121i") if is_instance_valid(a) else null
	if not is_instance_valid(op) or not o or not o.actif or not op.get("temple_v9") or op.get("visite92") or not permis():
		detacher()
		etat_sonde="Contexte de jeu"
		return
	if sonde_id!=op.get_instance_id():
		detacher()
		sonde_id=op.get_instance_id()
	# Utiliser les fiches du suivi existant. Si Alina n'est pas incarnée,
	# une sonde de la même classe travaille en mémoire, sans sauvegarde IA.
	var active:bool=o.actif and o.session!="" and d.presence70() and get_tree().get_meta("operation","")=="ztt"
	if active or o.lecture_seule:
		if sonde:detacher()
	elif not sonde:
		sonde=o.get_script().new()
		sonde.fiches.clear()
		sonde.actif=true
		sonde.session="123h-"+str(sonde_id)
	if sonde:
		o=sonde
		if get_tree().paused or op.frozen or op.finished:
			o.couper("Pause")
		else:
			o.suivre(j,op,dt,a.surchauffe,false)
	etat_sonde=o.etat
	if Time.get_ticks_msec()<prochain_lot:return
	prochain_lot=Time.get_ticks_msec()+300
	for item in o.fiches:
		if item.get("session","")!=o.session or o.session=="":continue
		fiches[item.id]=item
		if fiches.size()>64:fiches.erase(fiches.keys()[0])

func signaler(nom:String):
	if alertes.size()>=MAX_ALERTES:alertes.pop_front()
	alertes.append({"ms":Time.get_ticks_msec(),"motif":nom,"contexte":dernier})

func contexte(j,op,ms:int):
	var s:={"ms":ms,"scene":net(j.scene_file_path),"ips":Engine.get_frames_per_second(),
		"memoire_mio":int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.),"pause":get_tree().paused}
	if is_instance_valid(op):
		s["objectif"]=net(str(op.get("objective")))
		s["etape"]=op.get("stage")
		s["fini"]=op.get("finished")
		s["jetpack"]=j.get("jet_on")
		s["pv"]=j.get("pro_hp")
		var w=j.get("walker")
		if is_instance_valid(w) and w is Node3D:
			s["position"]=str(w.global_position.snapped(Vector3.ONE*.01))
		var pilote=j.get("pilot")
		if is_instance_valid(pilote) and pilote.get("cabine123e"):
			s["embarquement"]=pilote.cabine123e.etape
			s["a_bord"]=pilote.cabine123e.dedans
		for duel in ["parvis123g","duel121l"]:
			var v=op.get(duel)
			if is_instance_valid(v) and is_instance_valid(v.get("boss")):s[duel]=v.boss.health
		var vols:=[]
		for v in get_tree().get_nodes_in_group("rear_transports"):
			if not v is Node3D or not v.get("passengers") is Array:continue
			vols.append({"position":str(v.global_position.snapped(Vector3.ONE*.1)),"passagers":v.passengers.size(),"en_attente":v.manifest.size()})
			if vols.size()>=8:break
		s["navettes"]=vols
	var ancien:=dernier
	dernier=s
	if not ancien.is_empty() and ancien.scene==s.scene and not s.pause and not ancien.pause:
		if ancien.get("jetpack")==true and s.get("jetpack")==false and not s.get("a_bord",false) and ancien.get("embarquement",0)>0:
			signaler("Approche en jetpack interrompue")
		if s.ips<15 and s.ips>0 and ancien.ips>=15:signaler("Passage sous 15 images/s")
		if s.get("pv",1)!=null and s.get("pv",1)<=0 and not s.get("fini",false) and ancien.get("pv",1)!=null and ancien.get("pv",1)<=0:
			if ms-marque>5000:
				marque=ms
				signaler("Joueur à zéro PV et partie encore active")
	if etapes.size()>=MAX_ETAPES:etapes.pop_front()
	etapes.append(s)

func _process(_dt):
	var ms:=Time.get_ticks_msec()
	var j=get_tree().current_scene
	if not is_instance_valid(j):return
	var op=j.get("manual")
	var pause:bool=get_tree().paused or (is_instance_valid(op) and (op.get("frozen")==true or op.get("finished")==true))
	var menu:bool=j.scene_file_path.get_file()=="MainMenu.tscn"
	if not menu:ouvert=false
	menu_alina.visible=menu and not pause
	panneau.position.y=65 if menu_alina.visible else 12
	panneau.visible=pause or (menu and ouvert)
	panneau.scale=Vector2.ONE*clampf((get_viewport().get_visible_rect().size.x-704.)/470.,.68,1.)
	if ms<prochain and (not autorise or permis()):return
	prochain=ms+350
	var ok:=permis()
	if ok!=autorise:
		if not ok:
			sauver()
			detacher()
		autorise=false
		if deja_active:lire()
		autorise=ok
		if ok:deja_active=true
	if autorise:
		if not partie and (is_instance_valid(op) or (not menu and j is Node3D)):
			partie=true
			if FileAccess.file_exists(CACHE):
				DirAccess.rename_absolute(ProjectSettings.globalize_path(CACHE),ProjectSettings.globalize_path(ANCIEN))
		if j.scene_file_path!=derniere_scene:
			derniere_scene=j.scene_file_path
			derniere_image=0
		if is_instance_valid(op) and dernier_op!=op.get_instance_id():
			dernier_op=op.get_instance_id()
			dernier={}
		contexte(j,op,ms)
		lire()
		if partie and derniere_image>0 and ms-derniere_image>1700 and not pause:signaler("Interruption des mesures de plus de 1,7 s")
		derniere_image=ms
		if partie and ms>=sauvegarde:
			sauvegarde=ms+8000
			sauver()
	else:
		lire()
		derniere_image=0
	if panneau.visible:
		titre.text="ALINA  •  "+(str(compte)+" messages" if autorise else "En pause")
		statut_capture.text=mode if autorise else "Vérifie Menu IA et le suivi"
		bouton_log.visible=not ecoute and journal=="" and autorise
		bouton_bug.disabled=not autorise
		bouton_stop.text="Suspendre" if not stop_local else "Reprendre"
		precedent.visible=FileAccess.file_exists(ANCIEN if partie else CACHE)

func rapport()->String:
	return JSON.stringify({"format":"Alina-Bugs-123h","ouverture":debut,"godot":Engine.get_version_info().string,
		"plateforme":OS.get_name(),"capture":mode,"messages_recus":compte,"limites_atteintes":ignores,
		"messages":erreurs.values(),"releves_recents":etapes,"signalements":alertes,
		"observation_alina":etat_sonde,"hypotheses":fiches.values()}, "  ",true,true)

func ecrire(path:String,texte:String)->bool:
	var tmp:=path+".part"
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(texte)
	f.close()
	if FileAccess.get_sha256(tmp)!=texte.sha256_text():return false
	return DirAccess.rename_absolute(tmp,path)==OK

func sauver():
	if partie:ecrire(ProjectSettings.globalize_path(CACHE),rapport())

func exporter(avant:=false):
	if autorise:
		lire()
		vider_attente()
	var texte:=FileAccess.get_file_as_string(ANCIEN if partie else CACHE) if avant else rapport()
	if texte.is_empty():
		info.text="Aucun rapport précédent"
		return
	var nom:="Alina_Bugs_"+Time.get_datetime_string_from_system(false).replace(":","-")+".json"
	var tel:=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if OS.has_feature("android") and not tel.is_absolute_path():tel="/storage/emulated/0/Download"
	for rep in [tel,ProjectSettings.globalize_path("res://")]:
		if not rep.is_absolute_path() or not DirAccess.dir_exists_absolute(rep):continue
		var path:String=rep.path_join(nom)
		if FileAccess.file_exists(path):path=path.get_basename()+"_"+str(Time.get_ticks_msec())+".json"
		if ecrire(path,texte):
			info.text=("Téléchargements" if rep==tel else "Dossier du projet")+"\n"+path.get_file()
			return
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(texte)
		info.text="Écriture refusée • rapport copié"
	else:info.text="Écriture impossible"

func bouton(label:String,action:Callable)->Button:
	var b:=Button.new()
	b.text=label
	b.custom_minimum_size=Vector2(0,46)
	b.add_theme_font_size_override("font_size",17)
	b.pressed.connect(action)
	panneau.add_child(b)
	return b

func interface():
	add_child(menu_alina)
	menu_alina.text="Alina • Bugs"
	menu_alina.position=Vector2(12,10)
	menu_alina.custom_minimum_size=Vector2(164,48)
	menu_alina.pressed.connect(func():ouvert=not ouvert)
	menu_alina.hide()
	add_child(panneau)
	panneau.hide()
	panneau.position=Vector2(12,12)
	panneau.custom_minimum_size.x=227
	titre.add_theme_color_override("font_color",Color("72ebd1"))
	panneau.add_child(titre)
	statut_capture.add_theme_font_size_override("font_size",14)
	statut_capture.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	statut_capture.custom_minimum_size=Vector2(218,32)
	panneau.add_child(statut_capture)
	bouton("Exporter les bugs",exporter)
	bouton_bug=bouton("Marquer un bug",marquer)
	precedent=bouton("Rapport précédent",exporter.bind(true))
	bouton_stop=bouton("Suspendre",suspendre)
	bouton_log=bouton("Activer le journal local",activer_journal)
	bouton_log.hide()
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size=Vector2(218,80)
	info.add_theme_font_size_override("font_size",15)
	panneau.add_child(info)

func activer_journal():
	# Godot 4.4 lit ce réglage au lancement. Ne jamais remplacer une configuration existante.
	if ecoute or journal!="" or not permis():return
	var chemin:=ProjectSettings.globalize_path("res://override.cfg")
	if FileAccess.file_exists(chemin) or not chemin.is_absolute_path():
		info.text="Godot • Paramètres du projet → Debug → File Logging"
		return
	var cfg:="[debug]\nfile_logging/enable_file_logging=true\nfile_logging/enable_file_logging.pc=true\nfile_logging/enable_file_logging.android=true\nfile_logging/max_log_files=2\n"
	if not ecrire(chemin,cfg):
		info.text="Activer File Logging dans les paramètres Godot"
		return
	info.text="Journal local activé • ferme et rouvre le projet"
	bouton_log.disabled=true

func marquer():
	if not permis():return
	signaler("Bug signalé par le joueur")
	sauver()
	info.text="Bug marqué • "+mode

func suspendre():
	stop_local=not stop_local
	if stop_local:
		sauver()
		detacher()
		autorise=false
	info.text="Suivi suspendu" if stop_local else "Suivi réactivé si Menu IA actif"
