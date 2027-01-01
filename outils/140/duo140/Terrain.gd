extends RefCounted
const Livre=preload("res://duo140/Inventions.gd")
const Pose=preload("res://duo140/Pose.gd")
var en_cours={}
var lectures={}

func arreter(n):
	var id=n.get_instance_id()
	if en_cours.has(id):
		n.a_couvert=false
		n.decision=0.
		n.direction=Vector3.ZERO
		en_cours.erase(id)
	if lectures.has(id):
		n.aspect.position.y=0.
		n.aspect.animer(0.,n.marche,{})
		lectures.erase(id)

func vider():
	for table in [en_cours,lectures]:
		for i in table.keys():
			var n=instance_from_id(i)
			if is_instance_valid(n) and is_instance_valid(n.aspect):arreter(n)
		table.clear()

static func masque(c,u,p):
	var origine=u.centre()
	return c.jeu.manual.blocked(origine,p+Vector3.UP*1.1) and c.jeu.manual.blocked(origine,p+Vector3.UP*1.45)

# Un seul point sondé par décision. L'acteur rejoint le point par son moteur
# habituel (sol, collisions, alliés). Une destination seule ne vaut pas succès.
func proteger(e,c,n,ami,mem,nom,action):
	var id=n.get_instance_id()
	var u=c.menace
	var livre=e.inventions
	var d=en_cours.get(id,{})
	if not c.hostile(u) or action=="soigner" or c.vie<=40. or n.global_position.distance_to(c.global_position)>7.:
		if d:arreter(n)
		return false
	var ici=n.global_position
	var distance=ici.distance_to(u.global_position)
	if d and (d.cible!=u.get_instance_id() or n.duree>=d.fin or n.repetitions>10 or distance<2.5):
		arreter(n)
		mem.repos140=n.duree+3.
		return false
	if not d:
		if n.duree<mem.get("repos140",0.) or distance<3. or distance>15.:return false
		if n.cadence<=0. and c.degats_recents<=0. and action!="flanc":return false
		var f=livre.choisir(nom,"abri")
		if not f:return false
		var but=ici
		var indice=mem.get("sonde140",0)
		var cote=int(f.cote)
		if indice%2:cote=-cote
		var deja=masque(c,u,ici)
		if not deja:
			var axe=c.plat(ici-u.global_position).normalized()
			var angle=[1.57,1.57,1.02,1.02,1.83,1.83][indice]
			but=ici+axe.rotated(Vector3.UP,cote*angle)*(.94+.48*f.rayon)
			but.y=n.sol(c,but)
			mem.sonde140=(indice+1)%6
			if not mem.sonde140:mem.repos140=n.duree+1.6
			if not but.is_finite() or not c.autorise(but) or absf(but.y-ici.y)>.32 or not n.respecter(c,but,ami):return false
			if not masque(c,u,but) or n.test_move(n.global_transform,but-ici):return false
		if is_instance_valid(ami) and en_cours.has(ami.get_instance_id()) and en_cours[ami.get_instance_id()].but.distance_to(but)<.9:return false
		var b=livre.bilan(nom)
		var sens="gauche" if cote<0 else "droite"
		b.essais+=1
		if not deja:b[sens][0]+=1
		livre.sale=true
		d={"but":but,"cible":u.get_instance_id(),"fin":n.duree+1.6,"fiche":f,"deja":deja,"sens":sens,"arrive":false}
		en_cours[id]=d
		mem.sonde140=0
		lectures.erase(id)
	var delta=c.plat(d.but-ici)
	var protege=masque(c,u,ici)
	if d.arrive and not protege:
		arreter(n)
		mem.repos140=n.duree+2.
		return false
	if not d.arrive and protege:
		d.arrive=true
		d.fin=n.duree+Livre.duree(d.fiche)
		var b=livre.bilan(nom)
		b.atteints+=1
		if not d.deja:b[d.sens][1]+=1
		livre.sale=true
		e.noter("%s • à couvert • mouvement n°%d"%[nom,d.fiche.id])
	if not d.arrive and delta.length()<.10:
		arreter(n)
		mem.repos140=n.duree+2.
		return false
	n.a_couvert=d.arrive
	n.decision=.24
	n.ordre="abri"
	n.argument="Alina • abri n°%d"%d.fiche.id
	n.animation={}
	n.direction=Vector3.ZERO if d.arrive else delta.normalized()
	n.vitesse=minf(4.,delta.length()/.13)
	var axe=c.plat(u.global_position-ici) if d.arrive else delta
	n.rotation.y=atan2(axe.x,axe.z)
	return true

func animer(e,c,n,nom):
	# Suivre la cadence du modèle 117, qui vient de replacer les os.
	if n.geste_dt>0.:return
	n.aspect.position.y=0.
	var id=n.get_instance_id()
	var d=en_cours.get(id,{})
	var couvert=d and d.arrive and n.a_couvert and c.hostile(c.menace) and d.cible==c.menace.get_instance_id()
	var calme=not c.hostile(c.menace) and not n.marche and n.cadence<=0.
	if not couvert and not calme:
		lectures.erase(id)
		return
	var f=d.fiche if couvert else lectures.get(id,{}).get("fiche",{})
	if not f or (not couvert and f.usage!="libre"):f=e.inventions.choisir(nom,"libre")
	if not f:return
	if not lectures.has(id) or lectures[id].id!=f.id:
		lectures[id]={"id":f.id,"debut":n.duree,"fiche":f}
		e.inventions.jouer(f)
	var t=n.duree-lectures[id].debut
	if t>Livre.duree(f):
		if not couvert and t>Livre.duree(f)+4.:lectures.erase(id)
		return
	Pose.duo(n.aspect,Livre.lire(f,t))
