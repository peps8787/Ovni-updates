extends RefCounted

# Simulation à 10 Hz. Les positions et les réserves sont celles de la scène 145.
class Soldat:
	var corps
	var pos:Vector3
	var initiale:Vector3
	var vie:int
	var vague:int
	var allie:bool
	var lot:int
	var descente:=0.
	var rang:=0
	var depart:Vector3
	var bouclier
	var camp:String
	var base:Basis
	func _init(n,ami:bool):
		corps=n
		pos=n.global_position
		initiale=pos
		base=n.global_basis
		allie=ami
		camp=n.get_parent().name
		vie=2 if ami or camp=="B2" else (4 if camp=="Droideka" else 1)

var bleus=[]
var rouges=[]
var reserve=[]
var soute=[]
var renfort=[]
var tous=[]
var chars=[12,12]
var numero:=0
var morts:=0
var pertes:=0
var poses:=0
var horloge:=0.
var tick:=0
var dernier:=0.
var debut_appui:=-1.
var navette:=-1.
var rng=RandomNumberGenerator.new()
var obstacles:Array[AABB]=[]
var chars_debut=0
var salves=[]
var compte=[0,0,0]
const POSTE=Vector3(0,0,-29)
const PAS=.1

func reunir(a):
	rng.seed=189
	for n in a.troupes:
		var s=Soldat.new(n,true)
		tous.append(s)
		match n.get_meta("vague","plage"):
			"cabine":
				s.rang=soute.size()
				soute.append(s)
				s.vague=-1
			"navette":
				s.rang=renfort.size()
				renfort.append(s)
				s.vague=-2
			_:bleus.append(s)
	for n in a.droides:
		var s=Soldat.new(n,false)
		reserve.append(s)
		tous.append(s)
	reserve.sort_custom(func(x,y):return x.pos.z>y.pos.z)
	for i in reserve.size():reserve[i].vague=1 if i<120 else (2 if i<235 else 3)
	# Demi-largeurs du relief de la plage. La ville au nord est hors mission.
	for x in [-1.,1.]:
		for z in [-26.8,-34.5]:bloc(Vector3((19.1 if z>-30 else 14.9)*x,0,z),.32,.32,10.)
		bloc(Vector3(x*8.35,0,-22.),2.1,.7,1.4)
		bloc(Vector3(x*11.5,0,-33.),2.1,.7,1.4)
		bloc(Vector3(x*5.7,0,-34.),1.4,1.6,6.1)
	for i in 4:bloc(Vector3(19.1 if i%2==0 else 14.9,0,4.-i*7.7),.32,.32,10.)
	bloc(Vector3(11.5,0,-11),2.1,.7,1.4)
	bloc(Vector3(-18,0,-24),1.7,1.7,14.8)
	bloc(Vector3(16,0,-17),1.8,1.8,15.2)
	chars_debut=obstacles.size()
	for i in 4:
		var p=a.lourds[i].position
		var taille=[Vector3(3.38,4.,4.75),Vector3(3.38,4.,4.75),Vector3(1.7,2.4,2.7),Vector3(2.,5.,3.2)][i]
		bloc(p,taille.x,taille.z,taille.y)
	# Les centres des coques ne sont pas ceux des maillages. Corriger le départ
	# une seule fois, en conservant ensuite les mêmes collisions pour les tirs.
	for s in tous:
		s.pos=case_libre(s.pos,1.05 if s.camp=="Droideka" else .4)
		s.initiale=s.pos
	vague()

func case_libre(p:Vector3,r:float)->Vector3:
	if libre(p,r):return p
	for rayon in range(1,21):
		for n in 16:
			var q=p+Vector3.FORWARD.rotated(Vector3.UP,n*TAU/16.)*rayon*.38
			if libre(q,r):return q
	return p

func bloc(p:Vector3,x:float,z:float,h:float):
	obstacles.append(AABB(p-Vector3(x,.3,z),Vector3(x*2.,h+.3,z*2.)))

func libre(p:Vector3,rayon=.36)->bool:
	for b in obstacles:
		if b.grow(rayon).has_point(p):return false
	return true

func degage(de:Vector3,vers:Vector3,ignore:=-1)->bool:
	for i in obstacles.size():
		if i==ignore:continue
		if obstacles[i].intersects_segment(de,vers)!=null:return false
	return true

func marcher(p:Vector3,d:Vector3)->Vector3:
	var x=clampf(p.x+d.x,-37.,37.)
	var z=clampf(p.z+d.z,-38.,24.)
	if libre(Vector3(x,p.y,p.z)):p.x=x
	if libre(Vector3(p.x,p.y,z)):p.z=z
	return p

func vague():
	numero+=1
	dernier=horloge
	while not reserve.is_empty() and reserve[0].vague==numero:
		rouges.append(reserve.pop_front())
		compte[numero-1]+=1

func toucher(s,degats:int):
	if s.vie<=0:return
	s.vie=maxi(s.vie-degats,0)
	if s.vie==0:
		if s.allie:
			bleus.erase(s)
			pertes+=1
		else:
			rouges.erase(s)
			morts+=1

func debarquer(a):
	if debut_appui<0. and (horloge>=4. or pertes>=4):debut_appui=horloge
	if debut_appui>=0.:
		for s in soute:
			if s.vague==0:continue
			var i=s.rang
			var delai=horloge-debut_appui-floorf(i/4.)*.83
			if delai<0.:continue
			var coque=a.air[i%2]
			var bord=1. if i%4<2 else -1.
			if s.descente==0.:
				s.depart=coque.global_position+Vector3(bord*2.25,-.28,0)
				var fin=s.depart+Vector3(bord*(1.2+float(i%3)*.65),0.,(floorf(i/4.)-3.5)*.97)
				fin.y=0.
				fin=case_libre(fin,.4)
				s.initiale=fin
			s.descente=clampf((delai+.01)/2.45,0.,1.)
			# Tant que le soldat est sur la corde, celle-ci suit le transport.
			var ancre=coque.global_position+Vector3(bord*2.25,-.28,0)
			s.depart=ancre
			s.pos=ancre.lerp(s.initiale,smoothstep(0.,1.,s.descente))
			if s.descente>=1.:
				s.vague=0
				poses+=1
				bleus.append(s)
	if navette<0. and (pertes>=24 or horloge>=32.):navette=horloge
	if navette>=0.:
		for s in renfort:
			if s.vague==0:continue
			var t=horloge-navette-floorf(s.rang/2.)*.62
			if t<0.:continue
			s.descente=minf(1.,(t+.01)/4.)
			s.pos=Vector3((s.rang%2*2-1)*(1.+s.descente*(s.rang%5)),0.,30.-s.descente*(10.+floorf(s.rang/2.)))
			if s.descente>=1.:
				s.vague=0
				poses+=1
				bleus.append(s)

func riposte(camp:Array,cibles:Array,allie:bool):
	if camp.is_empty() or cibles.is_empty():return
	# Un échantillon de chacun des deux camps par pas, jamais 203 × 350.
	var u=camp[rng.randi_range(0,camp.size()-1)]
	var meilleur=null
	var dist=47.*47.
	for i in 9:
		var cible=cibles[rng.randi_range(0,cibles.size()-1)]
		var d=u.pos.distance_squared_to(cible.pos)
		if d<dist:
			dist=d
			meilleur=cible
	if meilleur==null:return
	var p=u.pos+Vector3.UP*(.88 if u.camp=="Droideka" else 1.35)
	var q=meilleur.pos+Vector3.UP*1.12
	if not degage(p,q):
		if not allie or cibles.size()>16:return
		# Sur les dernières cibles, demander un angle libre à un équipier.
		var ligne=false
		for i in 8:
			var autre=camp[rng.randi_range(0,camp.size()-1)]
			p=autre.pos+Vector3.UP*1.35
			if p.distance_squared_to(q)<47.*47. and degage(p,q):
				ligne=true
				break
		if not ligne:return
	var touche=rng.randf()<(minf(.6,.32+camp.size()*.0016) if allie else minf(.27,.105+camp.size()*.0012))
	if touche:toucher(meilleur,1)
	else:q+=Vector3(rng.randf_range(-2.,2.),-1.08,0)
	salves.append([p,q,0 if allie else 1,false])

func avancer(a):
	tick+=1
	horloge=tick*PAS
	if numero<3 and (rouges.size()<=25 or horloge-dernier>=40.):vague()
	debarquer(a)
	# Répartir les déplacements sur cinq pas, en gardant les voies de passage.
	for camp in [bleus,rouges]:
		for i in range(tick%5,camp.size(),5):
			var s=camp[i]
			var rang=fposmod(float(s.corps.get_index())*1.37,8.)
			var but=Vector3(s.initiale.x*.69,0,-2.-morts*.058+rang) if s.allie else Vector3(s.initiale.x*.79,0,-3.-morts*.05-rang)
			if s.allie and not rouges.is_empty() and rouges.size()<24:
				var adversaire=rouges[s.corps.get_index()%rouges.size()]
				but=adversaire.pos+Vector3((rang-4.)*2.,0,4.+float(s.rang%3))
			if not s.allie and s.camp=="Droideka":continue
			var pas=s.pos.direction_to(but)*minf(.51,s.pos.distance_to(but))
			var point=s.pos+pas
			if not libre(point,.36):
				point=s.pos+Vector3(.45 if s.pos.x<0 else -.45,0,0)
				if not libre(point,.36):continue
			var delta=point-s.pos
			if delta.length_squared()>.002:
				var yaw=atan2(delta.x,delta.z)
				if s.allie and delta.z>0.:yaw+=PI
				if not s.allie and delta.z<0.:yaw+=PI
				var actuel=atan2(s.base.z.x,s.base.z.z)
				s.base=Basis(Vector3.UP,lerp_angle(actuel,yaw,.35)).scaled(s.base.get_scale())
			s.pos=point
	riposte(bleus,rouges,true)
	riposte(rouges,bleus,false)
	for i in 2:
		if chars[i]>0 and (tick+i*12)%28==0 and not bleus.is_empty():
			var s=bleus[rng.randi_range(0,bleus.size()-1)]
			var p=a.lourds[i].position+Vector3.UP*2.9
			if degage(p,s.pos+Vector3.UP,chars_debut+i):
				salves.append([p,s.pos+Vector3.UP*.1,1,true])
				toucher(s,2)
