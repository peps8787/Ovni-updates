extends Node
# Après commander108, avant la prochaine lecture d'objectif108.
var corps_id = 0
var programmes = {}
var ordres = [0,0,0,0,0]
var attente = 0.0
var dernier = -1.0
var sante = {}

func _ready():
	process_physics_priority = 100

func _process(dt):
	attente -= dt
	if attente > 0:return
	attente = 0.4
	var s = get_parent().s
	if not is_instance_valid(s) or not s.autorise():return
	var a = s.a
	if not a.has_method("programme_r") or not a.visible or a.page != a.PROGRAMMATION or a.idees_r:return
	var boite = a.fiche_code
	if not is_instance_valid(boite):return
	var info = boite.get_node_or_null("Suivi130j")
	if not info:
		info = Label.new()
		info.name = "Suivi130j"
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size",19)
		boite.add_child(info)
		boite.move_child(info,mini(1,boite.get_child_count()-1))
	var i = a.poste_r
	var etat = a.memoire.d.ecole.get(str(i+1),{}).get("etat","")
	var texte = "Programme en réserve" if etat in ["retirée","brouillon"] else "Alina • test automatique au prochain combat"
	info.text = texte+" • Poste %d • %d consignes programmées au dernier combat de cette session"%[i+1,ordres[i]]

func preparer(a,i):
	var cours = a.memoire.d.ecole.get(str(i+1),{})
	if cours.get("etat","") in ["retirée","brouillon"]:return
	var selection = a.poste_r
	a.poste_r = i
	var fait = a.relever_r()
	var profil = cours.profil if cours else a.profil_r(fait)
	a.poste_r = selection
	var vitesse = int(cours.get("vitesse",245))
	if not cours and fait.get("marche_ms",0)>0:
		vitesse = clampi(roundi(fait.marche_cm*1000.0/fait.marche_ms),50,500)
	var mode = int(cours.get("mode",2))
	var test = a.tester_r(mode,vitesse,i,fait,profil)
	if test.is_empty() or test.score != test.tests:return
	# Uniquement le générateur local de l'école, jamais du texte issu du relais.
	var script = GDScript.new()
	script.source_code = a.programme_r(mode,vitesse,i,profil)
	if script.reload()==OK and script.can_instantiate():
		programmes[i] = script.new()

func _physics_process(_dt):
	var s = get_parent().s
	if get_tree().paused or not is_instance_valid(s) or not s.autorise():return
	var c = s.diag.get("corps70")
	if not is_instance_valid(c) or not c.has_method("commander108") or c.rendu or c.effectif108==0 or c.prochain108!=0.5:return
	if not c.autorisee108() or not s.a.has_method("programme_r"):return
	if corps_id != c.get_instance_id():
		if s.a.surchauffe() or not s.diag.verifier68():return
		corps_id = c.get_instance_id()
		dernier = -1.0
		programmes.clear()
		sante.clear()
		ordres.fill(0)
		for i in 5:preparer(s.a,i)
	if dernier == c.observation109.temps:return
	dernier = c.observation109.temps
	var axe = Vector3.FORWARD
	if c.hostile(c.menace):
		var direction = c.plat(c.menace.global_position-c.global_position)
		if direction.length_squared()>0.01:axe = direction.normalized()
	for i in programmes:
		if c.groupe121.get("postes",{}).has(i):continue
		var u = c.groupe108[i]
		if not is_instance_valid(u) or not c.recrutable108(u) or c.heures_r[i]!=dernier:continue
		appliquer(c,i,u,axe)

func appliquer(c,i,u,axe):
	var p = programmes[i]
	var initial = c.cibles108[i]
	if not initial.is_finite():return
	var but = p.placer(c.global_position,axe)
	# Préserver les flancs, la couverture et les détours déjà choisis.
	if c.plan108!="protection" or c.obstacles_r[i]>0:but = initial
	var ici = u.global_position
	var impact = sante.has(i) and sante[i].id==u.get_instance_id() and u.health<sante[i].pv
	sante[i] = {"id":u.get_instance_id(),"pv":u.health}
	var reaction = p.reaction(ici.distance_to(but),impact)
	var horizon = 1.5 if reaction=="se rapproche" else 1.0
	var cible = ici+p.pas(ici,but,horizon,false)
	cible.y = initial.y
	if not cible.is_finite() or not c.autorise(cible):return
	if (c.interieur108 and cible.z>27.) or (not c.interieur108 and cible.z<28.):return
	if c.jeu.manual.blocked(ici+Vector3.UP,cible+Vector3.UP):return
	if c.jeu.manual.blocked(c.global_position+Vector3.UP,cible+Vector3.UP):return
	c.cibles108[i] = cible
	# Remplacer la mesure du même ordre sans le compter deux fois.
	c.classe_r[i].ordres -= 1
	c.consigne_r(i,cible)
	ordres[i] += 1
