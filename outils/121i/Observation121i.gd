extends RefCounted
# Diagnostic local. Les objets du monde ne sont jamais modifiés ni sérialisés.
const FICHIER="user://observations-121i-"
const VERSION="121i.1"
const MAX_FICHES=48
const LOT=16
const MAX_POSES=6
const MAX_SUIVIS=256
const DELAI_PAS=1.5
const DELAI_CONTACT=.8
const MAX_INTERVALLE=.35
const SEUIL_SAUT=.60
const SEUIL_EMBOITEMENT=.24
const CENTRES={1:Vector3(0,1.925,.013),12:Vector3(0,1.043,0),0:Vector3(0,1.411,0),
	3:Vector3(-.112,.285,.014),5:Vector3(.112,.285,.014)}
const NOMS={1:"tete",12:"bassin",0:"torse",3:"jambe_g",5:"jambe_d"}

var actif:=true
var etat:="Hors combat"
var alerte:=""
var fiches:=[]
var generation:=0
var lecture_seule:=false
var compte:={"batailles":0,"echantillons":0,"refus":0,"paires":0,"poses":0,
	"releves_mesures":0,"incomplets":0,"hors_couverture":0,"pauses":0,
	"pertes_intervalle":0,"fiches_evincees":0,"cpu_us":0,"pic_us":0,"cpu_refus_us":0,
	"tours":0,"maximum_suivis":0,"maximum_troupes":0}
var session:=""
var combat:=0
var scene:=""
var temps:=0.
var manuel:=false
var seconde_sonde:=0.
var chaud:=false
var scene_id:=0
var curseur:=0
var tour:=0
var delai:=0.
var releves:={}
var poses_ecartees:={}
var references:={}
var segments:={}
var sondes:={"testes":0,"ecartes":0,"rayons":0,"pic_memoire_mio":0}
var prochain_rayon:=0.
var au_sol:={}
var pas:={}
var contacts:={}
var grille:={}
var source:WeakRef
var actif_en_jeu:=false
var sequence:=0
var dernier_monde:=0
var sale:=false

func _init():
	var trouve:=false
	var erreurs:=0
	for i in 2:
		var chemin:=FICHIER+str(i)+".json"
		if not FileAccess.file_exists(chemin):continue
		trouve=true
		var d:=lire(chemin)
		if d.is_empty():
			erreurs+=1
			continue
		if int(d.generation)%2!=i:
			erreurs+=1
			continue
		if d.generation<=generation:continue
		generation=int(d.generation)
		actif=d.actif
		fiches=d.fiches
		references=d.get("references",{})
		for k in compte:compte[k]=int(d.compte[k])
	if trouve and generation==0:
		lecture_seule=true
		actif=false
		alerte="Journal illisible, fichiers conservés. Observation suspendue."
	elif erreurs:alerte="Journal partiel, dernière copie lisible chargée."

func lire(chemin:String)->Dictionary:
	var f:=FileAccess.open(chemin,FileAccess.READ)
	if not f or f.get_length()>262144:return {}
	var brut:=f.get_as_text()
	var empreinte:=brut.left(64)
	var texte:=brut.substr(65)
	f.close()
	if brut.substr(64,1)!="\n" or texte.sha256_text()!=empreinte:return {}
	var json:=JSON.new()
	if json.parse(texte)!=OK:return {}
	var d=json.data
	if not d is Dictionary or d.get("version")!=VERSION or not d.get("actif") is bool:return {}
	if not d.get("generation") is float or d.generation<1 or d.generation>1e12 or int(d.generation)!=d.generation:return {}
	if not d.get("fiches") is Array or d.fiches.size()>MAX_FICHES or not d.get("compte") is Dictionary:return {}
	var historiques=d.get("references",{})
	if not historiques is Dictionary or historiques.size()>64:return {}
	for h in historiques.values():
		if not h is Dictionary or not h.has_all(["n","moyenne","m2","sessions","derniere"]):return {}
		if not h.derniere is String:return {}
		for champ in ["n","moyenne","m2","sessions"]:
			if not h[champ] is float or not is_finite(h[champ]) or h[champ]<0:return {}
	for k in compte:
		if not d.compte.get(k) is float or d.compte[k]<0 or not is_finite(d.compte[k]):return {}
	for r in d.fiches:
		if not r is Dictionary or not r.has_all(["id","type","combat","unite","zone","debut_s","fin_s","mesures","explication"]):return {}
		for cle in ["combat","unite","mesures"]:
			if not r[cle] is float or not is_finite(r[cle]):return {}
		for cle in ["id","zone","explication"]:
			if not r[cle] is String:return {}
		if r.type not in ["blocage","collision","relevé","au sol","traversée"] or not r.debut_s is float or not r.fin_s is float:return {}
	return d

# Deux générations indépendantes. Ne jamais écraser le dernier exemplaire relu.
func sauver()->bool:
	if lecture_seule:return false
	if not sale:return true
	var cible:=FICHIER+str((generation+1)%2)+".json"
	var tmp:=cible+".tmp"
	var texte:=JSON.stringify({"version":VERSION,"actif":actif,"generation":generation+1,"compte":compte,"fiches":fiches,"references":references})
	alerte="Journal incomplet, enregistrement impossible."
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(texte.sha256_text()+"\n"+texte)
	f.close()
	if lire(tmp).get("generation")!=generation+1:return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(cible))!=OK:return false
	generation+=1
	sale=false
	alerte=""
	return true

func exporter()->Dictionary:
	return {"version":VERSION,"actif":actif,"etat":etat,"alerte":alerte,"en_memoire":sale,
		"consultatif":true,"references":references.duplicate(true),"sondes_session":sondes.duplicate(),"reference":"Seuils provisoires du banc, données de terrain insuffisantes",
		"seuils":{"blocage_s":DELAI_PAS,"collision_s":DELAI_CONTACT,"penetration_m":SEUIL_EMBOITEMENT,
			"saut_m":SEUIL_SAUT,"intervalle_max_s":MAX_INTERVALLE},
		"limite_fiches":MAX_FICHES,"compte":compte.duplicate(),"fiches":fiches.duplicate(true)}

func commencer(id:String,numero:int):
	finir()
	session=id
	combat=numero
	sequence=0
	temps=0.
	if not actif:return
	compte.batailles+=1
	sale=true

func finir():
	couper("Hors combat")
	sauver()
	session=""
	scene_id=0
	dernier_monde=0

func basculer():
	if lecture_seule:return
	actif=not actif
	couper("En attente" if actif else "Suspendue")
	sale=true
	sauver()

func couper(motif:String):
	etat=motif
	dernier_monde=0
	if not actif_en_jeu:return
	var a=source.get_ref() if source else null
	if is_instance_valid(a) and a.is_connected("pas_refuse121i",refus):a.disconnect("pas_refuse121i",refus)
	source=null
	if motif!="Hors combat":compte.pauses+=1
	compte.incomplets+=releves.size()
	au_sol.clear()
	segments.clear()
	prochain_rayon=0.
	pas.clear()
	contacts.clear()
	grille.clear()
	releves.clear()
	poses_ecartees.clear()
	curseur=0
	delai=0.
	seconde_sonde=0.
	actif_en_jeu=false
	sale=true

func suivre(jeu,op,dt:float,sonde:Callable,intervention:bool):
	if session=="" or not actif:return
	if not is_instance_valid(jeu) or not is_instance_valid(op) or op.finished or op.frozen or op.visite92 or not op.temple_v9:
		couper("Hors simulation")
		return
	var a=jeu.get("actions")
	if not is_instance_valid(a) or not a.moving:
		couper("En attente du mouvement")
		return
	temps+=dt
	seconde_sonde-=dt
	if seconde_sonde<=0.:
		chaud=sonde.call()
		sondes.pic_memoire_mio=maxi(sondes.pic_memoire_mio,int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.))
		seconde_sonde=1.
	if chaud:
		couper("Pause thermique ou sonde indisponible")
		return
	if dt<=0. or dt>MAX_INTERVALLE or (dernier_monde and Time.get_ticks_msec()-dernier_monde>450):
		compte.pertes_intervalle+=1
		couper("Intervalle excessif")
		return
	var debut:=Time.get_ticks_usec()
	if scene_id!=op.get_instance_id() or (source and source.get_ref()!=a):
		couper("Changement de scène")
		scene_id=op.get_instance_id()
		scene=jeu.scene_file_path.get_file() if jeu.scene_file_path!="" else "Temple"
	dernier_monde=Time.get_ticks_msec()
	if not actif_en_jeu:
		if a.has_signal("pas_refuse121i"):
			source=weakref(a)
			a.connect("pas_refuse121i",refus)
		etat="En observation" if source else "Sans signal de déplacement"
		actif_en_jeu=true
	manuel=intervention
	delai-=dt
	if delai<=0.:
		lot(jeu.guards,op.units,a)
	for id in releves.keys():pose(id,a)
	compte.maximum_suivis=maxi(compte.maximum_suivis,pas.size()+contacts.size()+releves.size())
	var cout:=Time.get_ticks_usec()-debut
	compte.cpu_us+=cout
	compte.pic_us=maxi(compte.pic_us,cout)
	sale=true

func valable(g,a)->bool:
	if not is_instance_valid(g) or not g is Node3D or not g.is_inside_tree() or not g.is_visible_in_tree() or g.is_queued_for_deletion():return false
	if not g.has_method("recover") or not "rising" in g or not "parts" in g or not "proxy" in g or not "indoor" in g:return false
	if g.health<=0 or g.suspended or g.deploying or g.escaped or g.corpse or g.jet_height>.01:return false
	if g==a.controlled or g==a.held or g==a.pull_target:return false
	return true

func lot(dehors:Array,dedans:Array,a):
	var total:=dehors.size()+dedans.size()
	if curseur==0:
		tour+=1
		compte.maximum_troupes=maxi(compte.maximum_troupes,total)
		grille.clear()
		for serie in [pas,contacts,au_sol,segments]:
			for cle in serie.keys():
				if temps-serie[cle].fin>MAX_INTERVALLE:serie.erase(cle)
	for i in range(curseur,mini(curseur+LOT,total)):
		var g=dehors[i] if i<dehors.size() else dedans[i-dehors.size()]
		if not valable(g,a):
			if is_instance_valid(g):
				au_sol.erase(g.get_instance_id())
				segments.erase(g.get_instance_id())
			compte.hors_couverture+=1
			continue
		compte.echantillons+=1
		var id:int=g.get_instance_id()
		attente_sol(g,id)
		franchissement(g,id,a)
		if g.ragdoll or g.rising>0.:
			pas.erase(id)
			if poses_ecartees.has(id):
				poses_ecartees[id]=tour
				continue
			if not releves.has(id):
				if not g.ragdoll:
					# Le début était hors champ. Compter une seule séquence incomplète.
					invalider(id)
				elif releves.size()>=MAX_POSES:
					compte.hors_couverture+=1
				else:releves[id]={"unite":weakref(g),"lod":g.visual_lod,"dernier":{},"phase":false,"manuel":manuel}
			continue
		poses_ecartees.erase(id)
		if g.walking:pas.erase(id)
		rapprocher(g,a)
	curseur+=LOT
	if curseur>=total:
		# Une paire non revue pendant ce tour ne prolonge pas l'épisode précédent.
		for cle in contacts.keys():
			if contacts[cle].tour!=tour:contacts.erase(cle)
		for cle in poses_ecartees.keys():
			if poses_ecartees[cle]!=tour:poses_ecartees.erase(cle)
		compte.tours+=1
		curseur=0
		delai=.05

static func xyz(p:Vector3)->Array:
	return [snappedf(p.x,.001),snappedf(p.y,.001),snappedf(p.z,.001)]

func noter(e:Dictionary,g,genre:String,raison:String,indices:Dictionary):
	if not e.has("fiche"):
		sequence+=1
		e.fiche={"id":session+"-"+str(sequence),"session":session,"combat":combat,"scene":scene,
			"type":genre,"zone":"intérieur" if g.indoor else "parvis","unite":g.index,
			"apparition":str(g.get_instance_id()),"debut_s":e.debut,"explication":raison,
			"intervention_possible":e.manuel,"hypothese":true}
		if fiches.size()>=MAX_FICHES:
			fiches.pop_front()
			compte.fiches_evincees+=1
		fiches.append(e.fiche)
	e.fiche.fin_s=temps
	e.fiche.mesures=e.n
	e.fiche.intervention_possible=e.fiche.intervention_possible or manuel
	e.fiche.indices=indices
	sale=true

# Seule une recherche de pas épuisée fournit une preuve. Un ordre théorique,
# une vitesse nulle ou une attente en formation ne suffisent jamais.
func refus(g,but:Vector3,freins:=0):
	if not actif_en_jeu or not source:return
	var debut:=Time.get_ticks_usec()
	suivre_refus(g,but,freins)
	compte.cpu_refus_us+=Time.get_ticks_usec()-debut

func suivre_refus(g,but:Vector3,freins:int):
	var a=source.get_ref()
	if not is_instance_valid(a) or not is_instance_valid(g):return
	var id:int=g.get_instance_id()
	if not a.moving or not valable(g,a) or g.get_tree().paused or g.ragdoll or g.rising>0. or g.held_until>a.age or ("stagger" in g and g.stagger>0.):
		pas.erase(id)
		return
	var p:Vector3=g.position
	but.y=p.y
	if not but.is_finite() or p.distance_to(but)<2.:
		pas.erase(id)
		return
	compte.refus+=1
	var e:Dictionary=pas.get(id,{})
	if e.is_empty() or temps-e.fin>MAX_INTERVALLE or e.but.distance_to(but)>.5 or e.p.distance_to(p)>.15:
		if e.is_empty() and pas.size()>=MAX_SUIVIS:
			compte.hors_couverture+=1
			return
		e={"debut":temps,"fin":temps,"n":0,"p":p,"but":but,"manuel":manuel,"detours":0,"decor":0,"voisins":0}
		pas[id]=e
	e.manuel=e.manuel or manuel
	if freins&1:e.decor+=1
	if freins&2:e.voisins+=1
	if "detour41" in g and g.op.elapsed<g.detour41:e.detours+=1
	e.fin=temps
	e.n+=1
	if temps-e.debut>=DELAI_PAS and e.n>=6:
		var detail:="Origine inconnue."
		if e.decor and e.voisins:detail="Décor et voisins sur les directions testées."
		elif e.decor:detail="Au moins un rayon arrêté par le décor."
		elif e.voisins:detail="Un voisin a fermé au moins une direction."
		noter(e,g,"blocage","Pas refusés. "+detail,
			{"repere":"local","depart":xyz(e.p),"position":xyz(p),"objectif":xyz(but),"distance_m":p.distance_to(but),
			"trajet_m":e.p.distance_to(p),"tentatives_refusees":e.n,"dont_detours":e.detours,"seuil_s":DELAI_PAS,"refus_avec_decor":e.decor,"refus_avec_voisins":e.voisins,"cause":"non attribuée"})

# Proxies de soldats debout seulement. Grille renouvelée à chaque tour.
func capsule(g)->float:
	if not is_instance_valid(g.proxy) or g.proxy.collision_layer==0 or g.proxy.get_child_count()!=1:return 0.
	var c=g.proxy.get_child(0)
	if not c is CollisionShape3D or c.disabled or not c.shape is CapsuleShape3D:return 0.
	if not c.global_basis.get_scale().is_equal_approx(Vector3.ONE) or c.global_basis.y.dot(Vector3.UP)<.99:return 0.
	return c.shape.radius if c.shape.radius<=.5 and c.shape.height>=1.5 else 0.

func rapprocher(g,a):
	var r:=capsule(g)
	if r==0.:return
	var p:Vector3=g.proxy.get_child(0).global_position
	var cellule:=Vector2i(floori(p.x),floori(p.z))
	for x in range(-1,2):
		for z in range(-1,2):
			var cle:=cellule+Vector2i(x,z)
			if not grille.has(cle):continue
			for ref in grille[cle]:
				var u=ref.get_ref()
				if not valable(u,a) or u==g or u.indoor!=g.indoor or u.ragdoll or u.rising>0.:continue
				var autre:=capsule(u)
				if autre==0.:continue
				var q:Vector3=u.proxy.get_child(0).global_position
				if absf(p.y-q.y)>.35:continue
				compte.paires+=1
				var ecart:=Vector2(p.x-q.x,p.z-q.z).length()
				var profondeur:=r+autre-ecart
				var id:int=g.get_instance_id()
				var voisin:int=u.get_instance_id()
				var paire:="%d/%d"%[mini(id,voisin),maxi(id,voisin)]
				if profondeur<SEUIL_EMBOITEMENT:
					contacts.erase(paire)
					continue
				var e:Dictionary=contacts.get(paire,{})
				if e.is_empty() or temps-e.fin>MAX_INTERVALLE:
					if e.is_empty() and contacts.size()>=MAX_SUIVIS:
						compte.hors_couverture+=1
						continue
					e={"debut":temps,"n":0,"avant":[xyz(p),xyz(q)],"premier":id,"manuel":manuel}
					contacts[paire]=e
				if e.get("tour")==tour:continue
				e.tour=tour
				e.manuel=e.manuel or manuel
				e.fin=temps
				e.n+=1
				if temps-e.debut>=DELAI_CONTACT and e.n>=4:
					var meme_ordre:bool=id==e.premier
					noter(e,g if meme_ordre else u,"collision","Deux capsules restent imbriquées.",
						{"autre":u.index if meme_ordre else g.index,"apparition_autre":str(voisin if meme_ordre else id),
						"avant":e.avant,"apres":[xyz(p),xyz(q)] if meme_ordre else [xyz(q),xyz(p)],
						"ecart_m":ecart,"penetration_m":profondeur,"seuil_m":SEUIL_EMBOITEMENT,"seuil_s":DELAI_CONTACT})
	if not grille.has(cellule):grille[cellule]=[]
	if grille[cellule].size()<8:grille[cellule].append(weakref(g))
	else:compte.hors_couverture+=1

func invalider(id:int):
	compte.incomplets+=1
	poses_ecartees[id]=tour
	releves.erase(id)

static func points(m:Dictionary)->Dictionary:
	var resultat:={}
	for k in NOMS:resultat[NOMS[k]]=xyz(m[k])
	return resultat

# Les origines des maillages sont communes. Transformer les centres des segments
# (Pantin.LIMBS) en coordonnées mondiales, y compris avant le rattachement.
func pose(id:int,a):
	var e:Dictionary=releves[id]
	e.manuel=e.manuel or manuel
	var g=e.unite.get_ref()
	if not valable(g,a) or g.visual_lod!=e.lod or g.vat_active or g.parts.size()<13:
		invalider(id)
		return
	if g.ragdoll and (g.ragdoll.following or g.ragdoll.simple or not g.ragdoll.detached.is_empty() or e.phase):
		invalider(id)
		return
	var m:={}
	for k in CENTRES:
		var partie=g.parts[k]
		if not is_instance_valid(partie) or not partie.is_visible_in_tree():
			invalider(id)
			return
		m[k]=partie.global_transform*CENTRES[k]
	compte.poses+=1
	if g.ragdoll:
		e.dernier=m
		e.fin=temps
		return
	if e.dernier.is_empty() or temps-e.fin>.10 or (not e.phase and g.rising<=0.):
		invalider(id)
		return
	if not e.phase:
		e.phase=true
		e.debut=e.fin
		e.avant=e.dernier
		e.n=0
		e.pic=0.
		e.flexion=0.
		e.rotation=0.
	e.n+=1
	for k in CENTRES:
		var saut:float=e.dernier[k].distance_to(m[k])
		if saut>e.pic:
			e.pic=saut
			e.segment=NOMS[k]
			e.intervalle=temps-e.fin
			e.de=xyz(e.dernier[k])
			e.vers=xyz(m[k])
	var axe:Vector3=m[0]-m[12]
	var avant:Vector3=e.avant[0]-e.avant[12]
	e.rotation=maxf(e.rotation,rad_to_deg(avant.angle_to(axe)))
	for k in [3,5]:
		var angle:=axe.angle_to(m[12]-m[k])
		var initial:=avant.angle_to(e.avant[12]-e.avant[k])
		e.flexion=maxf(e.flexion,absf(rad_to_deg(angle-initial)))
	e.dernier=m
	e.fin=temps
	if g.rising>0.:return
	if e.n<4:
		invalider(id)
		return
	compte.releves_mesures+=1
	var brusque:bool=e.pic>=SEUIL_SAUT and e.intervalle<=.08
	var rigide:bool=e.rotation>=50. and e.flexion<8.
	if not brusque and not rigide and not e.manuel:
		ajouter_reference(g,"durée relevé (s)",temps-e.debut)
		ajouter_reference(g,"pic relevé (m)",e.pic)
	if brusque or rigide:
		noter(e,g,"relevé","Déplacement brusque d’un segment." if brusque else "Rotation avec peu de flexion.",
			{"avant":points(e.avant),"apres":points(m),"pic_m":e.pic,"segment":e.segment,
			"de":e.de,"vers":e.vers,"intervalle_s":e.intervalle,"rotation_deg":e.rotation,
			"flexion_deg":e.flexion,"brusque":brusque,"rigide":rigide,"seuil_m":SEUIL_SAUT})
	releves.erase(id)

# Clone programme normalement recover au-delà de 1,3 s de repos au sol.
# Observer un dépassement continu sans agir sur le pantin ni appeler recover.
func attente_sol(g,id:int):
	if not g.ragdoll or g.ragdoll.following or not g.ragdoll.detached.is_empty() or g.ragdoll.simple or g.rising>0. or g.rest_time<1.3 or not g.ragdoll.bones.has(12):
		au_sol.erase(id)
		return
	var bassin=g.ragdoll.bones[12]
	if not is_instance_valid(bassin) or not bassin is RigidBody3D or bassin.linear_velocity.length()>=1.25:
		au_sol.erase(id)
		return
	var position:Vector3=bassin.global_position
	var sol:float=g.reaction_ground(position.z)
	if not position.is_finite() or not is_finite(sol) or absf(position.y-sol)>1.1:
		au_sol.erase(id)
		return
	var e:Dictionary=au_sol.get(id,{})
	if not e or temps-e.fin>MAX_INTERVALLE or e.position.distance_to(position)>.35:
		if not e and au_sol.size()>=MAX_SUIVIS:return
		e={"n":0,"debut":temps,"position":position,"manuel":manuel}
		au_sol[id]=e
	e.fin=temps
	e.n+=1
	e.manuel=e.manuel or manuel
	if temps-e.debut>=1. and e.n>=5:
		noter(e,g,"au sol","Soldat vivant encore immobile après le délai normal de relevé.",
			{"bassin":xyz(position),"sol":sol,"repos_s":g.rest_time,"pv":g.health,"releve_programme":g.recovering,"hauteur_m":position.y-sol})

# Statistique descriptive, jamais un changement automatique des seuils.
func ajouter_reference(g,critere:String,valeur:float):
	if not is_finite(valeur) or valeur<0.:return
	var famille:="%s/%s/%s/%s"%[scene,"intérieur" if g.indoor else "parvis",str(g.role).left(32),critere]
	if not references.has(famille) and references.size()>=64:return
	var h:Dictionary=references.get(famille,{"n":0,"moyenne":0.,"m2":0.,"sessions":0,"derniere":""})
	h.n+=1
	var delta:float=valeur-h.moyenne
	h.moyenne+=delta/h.n
	h.m2=maxf(0.,h.m2+delta*(valeur-h.moyenne))
	h.ecart_type=sqrt(h.m2/maxi(1,h.n-1))
	if h.derniere!=session:
		h.sessions+=1
		h.derniere=session
	h.etat="données insuffisantes" if h.n<20 or h.sessions<3 else "référence descriptive"
	references[famille]=h

# Échantillons voisins, même étage, marche seule, deux faces du même volume.
# Au plus une paire de rayons par 100 ms pour l'ensemble du monde.
func franchissement(g,id:int,a):
	if manuel or not g.walking or g.ragdoll or g.rising>0. or g.held_until>a.age or ("stagger" in g and g.stagger>0.) or ("deseq" in g and g.deseq>0.):
		segments.erase(id)
		return
	var p:Vector3=g.global_position+Vector3.UP
	var avant:Dictionary=segments.get(id,{})
	if not avant and segments.size()>=MAX_SUIVIS:return
	segments[id]={"fin":temps,"p":p,"interieur":g.indoor}
	if not avant or avant.interieur!=g.indoor:return
	var dt:float=temps-avant.fin
	var ecart:float=avant.p.distance_to(p)
	if dt<=0 or dt>.25 or ecart<.18 or ecart>minf(.95,dt*11.+.05) or absf(avant.p.y-p.y)>.12:return
	if temps<prochain_rayon or not Engine.is_in_physics_frame():
		sondes.ecartes+=1
		return
	prochain_rayon=temps+.10
	sondes.testes+=1
	var espace=g.get_world_3d().direct_space_state
	var x=espace.intersect_ray(PhysicsRayQueryParameters3D.create(avant.p,p,4))
	sondes.rayons+=1
	if not x:
		ajouter_reference(g,"pas libre (m)",ecart)
		return
	if not x.collider is StaticBody3D or x.collider is AnimatableBody3D or absf(x.normal.y)>.18:return
	if x.collider.constant_linear_velocity!=Vector3.ZERO or x.collider.constant_angular_velocity!=Vector3.ZERO:return
	var y=espace.intersect_ray(PhysicsRayQueryParameters3D.create(p,avant.p,4))
	sondes.rayons+=1
	if not y or x.rid!=y.rid or x.shape!=y.shape or x.normal.dot(y.normal)>-.9:return
	if x.position.distance_to(y.position)<.01:return
	noter({"n":2,"debut":avant.fin,"manuel":false},g,"traversée","Deux faces opposées d’un obstacle statique entre deux positions de marche.",
		{"depart":xyz(avant.p),"arrivee":xyz(p),"entree":xyz(x.position),"sortie":xyz(y.position),"ecart_m":ecart,
		"obstacle":str(x.collider.get_instance_id()),"forme":x.shape,"type":"StaticBody3D","masque":4,"dt_s":dt})
