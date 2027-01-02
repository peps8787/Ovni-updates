extends RefCounted

# Le banc et la partie partagent les mêmes décisions à 10 Hz.
# Seule la partie instancie les coques.
const NOMS=["LAAT","V188","B Diorama","C Gunship"]
var vols=[]
var appareils=[]

static func ordre(plan):
	var axe=plan.vagues[0][0][0]
	var ligne=[0,3,2,1] if plan.renfort<=20 else [2,0,1,3]
	if axe<0:
		ligne.reverse()
	return ligne

static func annoncer(plan):
	var ids=ordre(plan)
	return "Je dépose 30 soldats avec %s et %s. À %d s ou dès 24 pertes, j’envoie 16 renforts avec %s et %s."%[NOMS[ids[0]],NOMS[ids[1]],plan.renfort,NOMS[ids[2]],NOMS[ids[3]]]

func choisir(f,renfort):
	var ids=ordre(f.plan)
	var axe=f.ordres[0][0]
	for cote in [-1,1]:
		var meilleur=INF
		var but=Vector3.ZERO
		# Deux couloirs hors du départ joueur. Le second passage reste côté mer.
		for x in [15.,19.,23.,27.]:
			for z in ([17.,21.,25.] if renfort else [2.,6.,10.]):
				var p=Vector3(cote*x,0,z)
				if not f.libre(p,4.5):continue
				var score=absf(p.x-axe)*.45+absf(z-(19. if renfort else 6.))
				for ennemi in f.rouges:
					if ennemi.pos.distance_squared_to(p)<100.:score+=1.2
				if score<meilleur:
					meilleur=score
					but=p
		if meilleur==INF:but=Vector3(30*cote,0,24 if renfort else 18)
		var cote_fort=(axe<0)==(cote<0)
		var id=ids[(2 if renfort else 0)+(0 if cote_fort else 1)]
		var station=but+Vector3.UP*(6. if renfort else 8.)
		vols.append({"id":id,"sol":but,"station":station,"depart":station+Vector3(cote*7,8,24),
			"fin":station+Vector3(cote*34,16,11),"heure":f.horloge,"duree":7. if renfort else 9.})

func point(v,t):
	var age=t-v.heure
	if age<3.:return v.depart.lerp(v.station,smoothstep(0.,3.,age))
	return v.station.lerp(v.fin,smoothstep(v.duree,v.duree+6.,age))

func deposer(f,liste,offset):
	for s in liste:
		if s.vague==0:continue
		var v=vols[offset+s.rang%2]
		var rang=s.rang>>1
		var temps=f.horloge-v.heure-3.-floorf(rang/3.)*.72
		if temps<0.:continue
		var dx=(rang%3-1)*1.45
		s.depart=v.station+Vector3(dx,-.35,0)
		s.initiale=v.sol+Vector3(dx,0,(floorf(rang/3.)-2.)*1.3)
		if not f.libre(s.initiale,.42):continue
		s.descente=clampf((temps+.01)/2.3,0.,1.)
		s.pos=s.depart.lerp(s.initiale,smoothstep(0.,1.,s.descente))
		if s.descente>=1.:
			s.vague=0
			f.poses+=1
			f.bleus.append(s)

func avancer(f):
	if vols.is_empty():choisir(f,false)
	if f.debut_appui<0. and f.horloge>=3.1:f.debut_appui=f.horloge
	deposer(f,f.soute,0)
	if f.navette<0. and (f.pertes>=24 or f.horloge>=f.plan.renfort):
		f.navette=f.horloge
		choisir(f,true)
	if f.navette>=0.:deposer(f,f.renfort,2)

func coque(parent,id):
	var modele
	if id==0:modele=load("res://assaut/Escadrille.gd").appareil()
	elif id==1:modele=preload("res://models/NavetteV188.glb").instantiate()
	else:modele=preload("res://renfort123/Flotte.gd").coque(parent,id-1)
	if not is_instance_valid(modele):modele=preload("res://models/NavetteV188.glb").instantiate()
	var pivot=Node3D.new()
	parent.add_child(pivot)
	pivot.add_child(modele)
	var surfaces=modele.find_children("*","MeshInstance3D",true,false)
	if modele is MeshInstance3D:surfaces.append(modele)
	var boite=AABB()
	var premier=true
	for surface in surfaces:
		if not surface.visible or not surface.mesh:continue
		surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var b=surface.global_transform*surface.get_aabb()
		boite=b if premier else boite.merge(b)
		premier=false
	if not premier:
		var facteur=13./maxf(.01,boite.size[boite.size.max_axis_index()])
		modele.scale*=facteur
		modele.position=(modele.position-boite.get_center())*facteur
	pivot.name="Transport151_"+str(id)
	return pivot

func dessiner(parent,t):
	for i in vols.size():
		var v=vols[i]
		var age=t-v.heure
		if i>=appareils.size():appareils.append(coque(parent,v.id))
		var a=appareils[i]
		a.visible=age<v.duree+6.
		if not a.visible:continue
		a.position=point(v,t)
		var virage=smoothstep(v.duree-.5,v.duree+3.,age)
		a.rotation=Vector3(.1*sin(PI*clampf(age/3.,0.,1.)),signf(v.sol.x)*(.28-2.2*virage),signf(v.sol.x)*.18*sin(PI*virage))
