extends RefCounted

# Une proposition à la fois. Aucune scène, requête réseau ou sauvegarde ici.
const P=preload("res://auto134/Programme.gd")
const NOM="Ahsoka"
const SEUIL=10
const NORMAL=20
var acteur=0
var prochain=0.
var fluide=0.
var candidat={}
var base=0
var tests=0
var retenus=0
var frappes=[]
var distance=-1.
var cible=0
var avant=0

# Une touche est certaine dès l’impact, même si la cible disparaît ensuite.
# Un raté exige toute la fenêtre de contact face à la même cible.
func observer(n):
	if n.get_instance_id()!=acteur or n.geste<0. or not is_instance_valid(n.cible):
		distance=-1.
		return
	if distance<0.:
		if n.geste>.12:return
		cible=n.cible.get_instance_id()
		distance=n.global_position.distance_to(n.cible.global_position)
		avant=n.impacts
	elif cible!=n.cible.get_instance_id():
		distance=-1.
	elif n.impacts>avant or n.geste>.68:
		if not n.touche or n.impacts>avant:
			frappes.append({"distance":distance,"touche":n.impacts>avant})
			if frappes.size()>12:frappes.pop_front()
		distance=-1.

# Le seuil candidat aurait-il conservé tous les départs réussis et
# différé au moins deux départs manqués ? Le résultat futur reste inconnu.
func departage(seuil):
	var reussis=0
	var differes=0
	for f in frappes:
		if f.touche:
			if f.distance>seuil*.1:return false
			reussis+=1
		elif f.distance>seuil*.1:differes+=1
	return reussis>0 and differes>=2

func quitter():
	acteur=0
	distance=-1.
	frappes.clear()
	candidat.clear()

func ralentir(t):
	fluide=t+2.
	candidat.clear()

func pas(e,fps):
	var t=e.maintenant
	if not e.en_combat() or not e.programmes.has(NOM):
		candidat.clear()
		return "Combat • essais en attente"
	var c=e.s.diag.corps70
	var lien=c.get_meta("appui133",null)
	var n=lien.get_ref() if lien is WeakRef else null
	if not is_instance_valid(n) or n.is_queued_for_deletion() or n.leader!=c or n.echec:
		quitter()
		return "Combat • attente d’Ahsoka"
	if acteur!=n.get_instance_id():
		quitter()
		acteur=n.get_instance_id()
		prochain=maxf(prochain,t+3.)
		tests=0
		retenus=0
	if fps<SEUIL:ralentir(t)
	if t<fluide:return "Combat • essais suspendus pour la fluidité"
	var rythme=30. if fps<NORMAL else 15.
	var bilan="Combat • Ahsoka • %d essais • %d retenus"%[tests,retenus]
	if not candidat and t<prochain:return bilan
	# Ne pas appeler la sonde Android sur chaque image.
	if e.s.a.surchauffe():
		candidat.clear()
		prochain=t+5.
		return "Combat • pause thermique"
	var v=e.programmes[NOM]
	if not candidat:
		# Une mutation ciblée sur les entrées que le banc d’approche sait comparer.
		var cle="distance"
		candidat=v.code.duplicate()
		if v.code.distance>11 and departage(v.code.distance-1):
			candidat.distance-=1
		elif v.code.vitesse<5 and (tests%2==0 or v.code.distance==15):
			cle="vitesse"
			candidat.vitesse+=1
		else:
			var choix=P.DOMAINE.distance.duplicate()
			choix.erase(int(v.code.distance))
			candidat.distance=choix[e.rng.randi_range(0,choix.size()-1)]
		base=v.version
		prochain=t+rythme
		return "Combat • Ahsoka • essai de "+cle
	# Deuxième passage du minuteur. Ne jamais modifier un coup en cours.
	if v.version!=base or t>=prochain:
		candidat.clear()
		return bilan
	if n.geste>=0.:return bilan
	var proposition=candidat
	candidat={}
	tests+=1
	if e.evaluer(NOM,proposition,"Combat local"):
		if proposition.distance!=v.code.distance:
			e.noter("Ahsoka • seuil %d → %d dm • %d arcs observés"%[v.code.distance,proposition.distance,frappes.size()])
		frappes.clear()
		retenus+=1
	return "Combat • Ahsoka • %d essais • %d retenus"%[tests,retenus]
