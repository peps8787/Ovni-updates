extends Node
const Hist=preload("res://memoire129/Historique.gd")
var corps_id=0
var dernier_choix=-1
var dernier_poste=-1.
var issue={}
var reserve=0.
var atelier=0
var archives={}
var nombre=-1
var horodatage=0
var resultats={"parois":0,"sorties":0,"postes":0,"places":0,"archives":0,"exemples":0}

# Relire seulement les observations complètes. Les bilans du journal ne permettent
# pas de recréer une décision suivie de son impact. Aucun entraînement en double.
var travail
var ticket=[]
const Memoire=preload("res://ovni/Memoire109.gd")

# Le lecteur ne voit ni la scène ni la sauvegarde active, uniquement un instantané.
class Copie extends RefCounted:
	const FICHIER=Memoire.FICHIER
	const EXPORT=Memoire.EXPORT
	var bloque=false
	var recuperation=false
	var alerte_incidents=""
	var d
	var anciens={}
	func _init(m):
		d=m.d.duplicate(true)
		for fichier in [FICHIER+".bak",FICHIER+".tmp",FICHIER+".bak.tmp"]:
			if FileAccess.file_exists(fichier):anciens[fichier]=m.lire(fichier)
	func lire(path):return anciens.get(path,{})

static func collecter(m):
	var h=Hist.new()
	h.charger(m)
	if h.conflit:return []
	var lots=[]
	for id in h.ids:
		if not h.traces.has(id):continue
		var b=h.traces[id]
		if b.faits.size()>48 or not b.faits.all(func(f):return Memoire.valide_fait(f)):continue
		lots.append(b)
	lots.reverse()
	return lots

func appliquer(a,lots):
	var n=a.neurones120
	var m=a.memoire
	if not n or n.lecture_seule or m.recuperation or m.bloque:return
	if lots.size()>m.d.combats.size():n.experience.relire(lots,n)
	else:n.experience.relire(m.d.combats,n)
	resultats.archives=maxi(lots.size(),m.d.combats.size())
	resultats.exemples=n.experience.exemples
	nombre=int(m.d.nombre)
	horodatage=FileAccess.get_modified_time(Hist.RACINE)

func lancer(m,cle):
	ticket=cle
	travail=Thread.new()
	if travail.start(collecter.bind(Copie.new(m)),Thread.PRIORITY_LOW)!=OK:travail=null

func _exit_tree():
	if travail:travail.wait_to_finish()

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_physics_priority=90

func _process(dt):
	reserve-=dt
	if reserve>0:return
	reserve=.5 if travail else 2.
	var s=get_parent().s
	if not is_instance_valid(s) or s.suspendu or not s.autorise() or not s.g.get("studio131") or s.g.pause or not s.g.studio131.actif:return
	var a=s.a
	if not a.get("neurones120") or not a.hors_combat.call() or a.actif or a.surchauffe():return
	if atelier!=a.get_instance_id():
		atelier=a.get_instance_id()
		nombre=-1
		archives.clear()
	var cle=[atelier,int(a.memoire.d.nombre),FileAccess.get_modified_time(Hist.RACINE),s.g.studio131.imports]
	if travail:
		if travail.is_alive():return
		var lots=travail.wait_to_finish()
		travail=null
		if ticket==cle and lots is Array and s.diag.verifier68():appliquer(a,lots)
	elif (nombre!=cle[1] or horodatage!=cle[2] or ticket!=cle) and s.diag.verifier68() and not a.memoire.recuperation and not a.neurones120.lecture_seule:
		lancer(a.memoire,cle)
	s.g.studio131.combat=resultats.duplicate()

# Après trois refus constatés. Explorer une sortie diagonale puis un retrait court.
# Les deux tangentes et la position d’origine ont déjà été testées par le jeu.
func degager(c):
	var p=c.paroi_r
	if p.is_empty() or p.n<3 or p.choix!=c.choix or p.action!=c.action or dernier_choix==c.choix:return false
	if not c.direction.is_zero_approx() or c.latere.is_zero_approx() or p.normale.is_zero_approx():return false
	dernier_choix=c.choix
	var cle=str(c.savoir.zone)+"/"+str(snappedi(int(c.global_position.x),3))+"/"+str(snappedi(int(c.global_position.z),3))+"/"+str(roundi(p.normale.x))+"/"+str(roundi(p.normale.z))
	var scores=archives.get(cle,[0,0,0])
	var choix=[0,1,2]
	choix.sort_custom(func(i,j):return scores[i]>scores[j])
	var indice=c.observation109.temps
	for i in choix:
		var cote=[1.,-1.,0.][i]
		var v=(p.normale*.72+c.latere*cote).normalized()
		var but=c.global_position+v*1.12
		if not c.autorise(but):continue
		var marche=c.sol(but)-c.global_position.y
		if not is_finite(marche) or absf(marche)>.76:continue
		if c.jeu.manual.blocked(c.global_position+Vector3.UP,but+Vector3.UP*(1.+marche)):continue
		if c.test_move(c.global_transform,v*1.12+Vector3.UP*marche):continue
		c.direction=v*c.allure121
		c.cote_force121e=v
		c.normale_force121e=p.normale
		c.attente_cote121e=indice+.42
		issue={"cle":cle,"essai":i,"t":indice,"debut":c.global_position,"v":v,"action":c.action}
		c.paroi_r.clear()
		resultats.parois+=1
		return true
	return false

func mesurer(c):
	if not issue:return
	var duree=c.observation109.temps-issue.t
	if duree<.35:return
	var mesure=issue
	issue={}
	if duree>1. or mesure.action!=c.action:return
	var avance=(c.global_position-mesure.debut).dot(mesure.v)
	var scores=archives.get(mesure.cle,[0,0,0])
	var i=mesure.essai
	scores[i]=clampi(int(scores[i])+(1 if avance>=.20 else -2),-4,4)
	if avance>=.20:resultats.sorties+=1
	if archives.size()>=256 and not archives.has(mesure.cle):archives.erase(archives.keys()[0])
	archives[mesure.cle]=scores

func poste(c,i,u):
	if c.obstacles_r[i]<3 or c.cibles108[i].is_finite() or not c.derniers_r[i].is_finite():return false
	if c.instant_r[i]!=c.observation109.temps or c.eleves_r[i]!=u.get_instance_id():return false
	if c.groupe121.get("postes",{}).has(i):return false
	var ici=c.global_position
	var diff=c.plat(c.derniers_r[i]-ici)
	if diff.length()<1.2:return false
	var meilleur=null
	var cout=INF
	resultats.postes+=1
	for angle in [.55,-.55,1.10,-1.10,1.55,-1.55]:
		var p=ici+diff.normalized().rotated(Vector3.UP,angle)*clampf(diff.length()*.75,1.45,3.8)
		if not c.autorise(p) or (p.z>27. if c.interieur108 else p.z<28.):continue
		p.y=c.sol(p)
		if not p.is_finite() or absf(p.y-ici.y)>.76:continue
		if c.cibles108.any(func(q):return q.is_finite() and c.plat(p-q).length_squared()<1.):continue
		var op=c.jeu.manual
		if op.blocked(ici+Vector3.UP,p+Vector3.UP) or op.blocked(u.global_position+Vector3.UP,p+Vector3.UP):continue
		var score=p.distance_to(c.derniers_r[i])+.3*p.distance_to(u.global_position)
		if score<cout:
			meilleur=p
			cout=score
	if meilleur==null:return false
	c.cibles108[i]=meilleur
	c.consigne_r(i,meilleur)
	resultats.places+=1
	return true

func _physics_process(_dt):
	if get_tree().paused:return
	var s=get_parent().s
	if not is_instance_valid(s) or s.suspendu or not s.autorise() or not s.g.get("studio131") or s.g.pause or not s.g.studio131.actif:return
	var c=s.diag.get("corps70")
	if not is_instance_valid(c) or not c.has_method("poste_proche121e") or not c.is_physics_processing() or c.rendu or c.suspendue or c.vie<=0:return
	if not is_instance_valid(c.jeu) or not is_instance_valid(c.jeu.manual) or c.jeu.manual.frozen or c.jeu.manual.finished or c.jeu.manual.get("fuite126") or c.jeu.duo.actif or c.jeu.actions.spectator:return
	if c.autonomie not in ["Libre","Menaces"] or not c.permis():return
	if corps_id!=c.get_instance_id():
		if not s.diag.verifier68():return
		corps_id=c.get_instance_id()
		dernier_choix=-1
		dernier_poste=-1.
		issue={}
	mesurer(c)
	if not issue:degager(c)
	if c.prochain108!=.5 or c.effectif108<1 or dernier_poste==c.observation109.temps or not c.autorisee108():return
	dernier_poste=c.observation109.temps
	for i in 5:
		var u=c.groupe108[i]
		if is_instance_valid(u) and c.recrutable108(u):poste(c,i,u)
