extends "res://v188bis/Aile.gd"

const MODULE=preload("res://v188bis/Aile.gd")
const AXES=[-28.,0.,28.]
const PORTES=[-14.,-26.,-58.,-74.,-90.]
const VITRE=preload("res://v188bis/Verriere.gd")
const HISTO=preload("res://v188bis/Archives.gd")
const CARTES=preload("res://play/Etage.gd")
var op
var verrou:=StaticBody3D.new()
var rideau:=Node3D.new()
var ouvert:=false
var carte
var amphi
var lampes:Array=[]
var attente:=0.

func construire(operation):
	op=operation
	preparer()
	var temple=op.game.get_node("Temple")
	# Seul le décor intérieur est visible. L'escalier du parvis reste dans TEST 188.
	for n in ["Architecture","Passerelle_Temple_Jedi","Trafic"]:temple.get_node(n).hide()
	var terrain=temple.get_node("Sol")
	terrain.collision_layer=0
	terrain.obstacles.collision_layer=0
	var entree=MODULE.new()
	add_child(entree)
	entree.position.z=-36.
	entree.preparer()
	entree.source=temple.get_node("Passerelle_Temple_Jedi")
	entree.nef()
	entree.wall(Vector3(0,5,64.12),Vector3(9,10,.32),NIGHT)
	entree.flush()
	var source_hall:Array=JSON.parse_string(FileAccess.get_file_as_string("res://play/hall.json"))
	for x in AXES:
		travee(x,source_hall)
		flush()
	# Les deux escaliers et la carte stellaire d'origine restent en place dans le hall.
	carte=CARTES.new()
	add_child(carte)
	carte.position.z=-27.
	var support=MODULE.new()
	carte.add_child(support)
	support.preparer()
	carte.gallery(support)
	carte.flush()
	for s in [-1,1]:
		cloison(s*14.,PORTES)
		cloison(s*42.,[-36.,-74.])
		# Chaque aile communique avec une pièce supplémentaire du Créateur.
		gate(s*42.,-74.,0.,5.7,6.,PI*.5)
		plaque("ARCHIVES" if s<0 else "CRISTAUX",Vector3(s*41.42,5.,-74),-s*PI*.5)
	# La salle à estrade et le briefing flanquent le premier hall.
	var ouest=MODULE.new()
	add_child(ouest)
	ouest.position=Vector3(-26,0,9)
	ouest.preparer()
	ouest.ouest()
	ouest.wall(Vector3(-30,3,-20),Vector3(6,6,.45),NIGHT)
	ouest.wall(Vector3(-32,.5,-60),Vector3(32,1.3,.45),NIGHT)
	ouest.flush()
	for n in ouest.get_children():
		if n is Label3D and "GARNISON" in n.text:n.text="GALERIE OUEST"
	amphi=preload("res://v188bis/Amphi.gd").new()
	add_child(amphi)
	amphi.construire()
	for s in [-1,1]:
		wall(Vector3(42,3,-36+s*2.08),Vector3(.58,6,1.84),NIGHT)
	gate(42,-36,0,2.1,4,PI*.5)
	plaque("BRIEFING",Vector3(41.45,3.54,-36),-PI*.5)
	var archives=HISTO.new()
	add_child(archives)
	archives.position=Vector3(-60.3,0,-74)
	archives.rotation.y=PI*.5
	archives.build()
	for n in archives.get_children():
		if n is Label3D and n.text=="ASCENSEUR EST":n.text="GALERIES"
	var cristaux=MODULE.new()
	add_child(cristaux)
	cristaux.position=Vector3(-18,0,-74)
	cristaux.rotation.y=-PI*.5
	cristaux.preparer()
	cristaux.descente()
	cristaux.flush()
	# Mobilier d'origine réparti entre les deux ailes, hors des traversées.
	for a in source_hall.slice(2467,2571):
		var x:float=a[0]
		var cible:=Vector3(x-2.,a[1],a[2]-42.) if x>16. else Vector3(x-28.,a[1],a[2]-2.)
		piece(cible,Vector3(a[3],a[4],a[5]),Color(a[6]),mini(1,int(a[9])),a[10],Vector3(0,a[8],0))
		if a[7]:block(cible,Vector3(a[3],a[4],a[5]))
	final()
	flush()
	for n in find_children("*","OmniLight3D",true,false):lampes.append(n)
	actualiser_lumieres()

func travee(x:float,table:Array):
	wall(Vector3(x,-.3,-56),Vector3(28,.58,96),DARK)
	piece(Vector3(x,13.3,-56),Vector3(28,.6,96),NIGHT)
	if x!=0.:wall(Vector3(x,6.5,-8),Vector3(28,13,.6),STONE)
	else:
		for s in [-1,1]:wall(Vector3(s*9,6.5,-8),Vector3(10,13,.6),STONE)
	var teinte:=LAPIS if x<0 else WINE if x>0 else NIGHT
	for i in 12:
		var z:float=-12.-i*8.
		for j in 14:
			for k in 4:
				var p:=Vector3(x+j*2.-13,0,z+k*2.-3)
				var marbre:=IVORY if (i+j+k)%2 else STONE
				piece(p-Vector3.UP*.021,Vector3(1.982,.04,1.982),marbre)
		piece(Vector3(x,.007,z),Vector3(5.,.014,8.),teinte)
		for s in [-1,1]:
			piece(Vector3(x+s*2.39,.02,z),Vector3(.084,.014,8.),GOLD)
			piece(Vector3(x+s*2.22,.02,z),Vector3(.047,.014,8.),AMBER,0,true)
		if i%2==0:
			halo(Vector3(x,.021,z),1.48,GOLD,false)
			halo(Vector3(x,.021,z),1.22,GOLD,false)
			for s in [-1,1]:
				# Le fût, le chapiteau et les incrustations viennent de hall.json.
				for a in table.slice(1386,1407):
					var pos:=Vector3(x+s*8.+a[0]+8.,a[1],z+a[2]+24.)
					piece(pos,Vector3(a[3],a[4],a[5]),Color(a[6]),int(a[9]),a[10],Vector3(0,a[8],0))
					if a[7]:block(pos,Vector3(a[3],a[4],a[5]))
			arch(x-8,x+8,z,9.,3.45)
			lamp(Vector3(x,6,z),ICE if x<0 else AMBER,2.1,14.)
		piece(Vector3(x,12.88,z),Vector3(28,.24,.63),BRONZE)
		piece(Vector3(x,12.73,z),Vector3(16,.065,.09),AMBER,0,true)
	# Repère de couleur et chevrons vers la porte nord.
	for z in [-21.,-62.,-86.,-98.]:
		for s in [-1,1]:
			piece(Vector3(x+s*.43,.031,z),Vector3(1.1,.012,.14),ICE if x<0 else AMBER,0,true,Vector3(0,-s*.55,0))
	plaque("OUEST" if x<0 else "EST" if x>0 else "GRAND HALL",Vector3(x,6.3,-20.))
	for s in [-1,1]:
		wall(Vector3(x+s*8.,6.5,-104.),Vector3(12,13,.5),NIGHT)
	gate(x,-103.7,0.,4.,6.)
	var vol=MODULE.new()
	add_child(vol)
	vol.escalier(x)

func cloison(x:float,acces:Array):
	var bord:=-8.
	for z in acces+[-107.]:
		var fin:float=z+3.
		var p:=Vector3(x,6.5,(bord+fin)*.5)
		var d:=Vector3(.55,13,bord-fin)
		wall(p,d,STONE)
		if d.z>=6.:wall_panels(p,d)
		if z!=-107.:
			wall(Vector3(x,9.5,z),Vector3(.55,7,6),NIGHT)
			gate(x,z,0,5.9,6,PI*.5)
			for s in [-1,1]:
				piece(Vector3(x,.018,z+s*2.65),Vector3(24,.023,.09),GOLD)
		bord=z-3.

func final():
	# Partager le palier, même si les sections sont montées par des côtés différents.
	wall(Vector3(0,HIGH-.32,-121),Vector3(84,.64,6),DARK)
	for x in AXES:
		for s in [-1,1]:
			wall(Vector3(x+s*2.02,4,-111),Vector3(.45,13,14),NIGHT)
			rail(self,Vector3(x+s*7.9,HIGH,-118),12.,true)
			piece(Vector3(x+s*1.76,8,-111),Vector3(.09,.14,14),AMBER,0,true)
		lamp(Vector3(x,9,-116),ICE,2.,10.)
	for s in [-1,1]:
		rail(self,Vector3(s*22.6,HIGH,-124),38.8,true)
		wall(Vector3(s*42.,10,-121),Vector3(.4,10,6),NIGHT)
		for j in 6:
			piece(Vector3(s*(4+j*5.7),HIGH+.01,-121),Vector3(3.9,.024,.1),ICE,0,true)
	piece(Vector3(0,13,-114),Vector3(84,.5,20),NIGHT)
	piece(Vector3(0,12.06,-148),Vector3(27.5,.58,24.),NIGHT)
	# Habiller les ouvertures au-dessus des escaliers et du couloir des cristaux.
	piece(Vector3(55.8,5.97,-74),Vector3(.6,2.7,7),DARK)
	for x in AXES:
		piece(Vector3(x,9.5,-104),Vector3(4.,7,.5),NIGHT)
		for s in [-1,1]:
			crest(Vector3(x+s*7.,5.6,-103.7),0.,1.4)
			for e in [3.,11.]:
				piece(Vector3(x+s*e,6.45,-103.63),Vector3(.28,12.9,.26),BRONZE)
				piece(Vector3(x+s*e,6.45,-103.47),Vector3(.08,10.8,.07),AMBER,0,true)
			for z in [-107.,-111.,-115.]:
				piece(Vector3(x+s*1.77,6.36,z),Vector3(.14,12.64,.25),BRONZE)
		for z in [-106.,-110.,-114.,-118.]:
			piece(Vector3(x,12.57,z),Vector3(4.,.23,.22),AMBER,0,true)
	var hall=VITRE.new()
	add_child(hall)
	hall.construire()
	add_child(verrou)
	verrou.collision_layer=4
	add_child(rideau)
	for x in AXES:
		var col:=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(4.,8.,.25)
		col.position=Vector3(x,4,-103.8)
		verrou.add_child(col)
		for i in 13:
			op.box(rideau,Vector3(x-1.86+i*.31,3,-103.7),Vector3(.065,6.,.08),Color("ff7144"),true)

func ouvrir():
	ouvert=true
	verrou.collision_layer=0
	rideau.hide()

func actualiser_lumieres():
	for lumiere in lampes:
		lumiere.visible=lumiere.global_position.distance_squared_to(op.game.walker.position)<900.

func lift_tick(dt:float):
	attente-=dt
	if attente<=0.:
		attente=.35
		actualiser_lumieres()

func exit_tick():pass

func floor_y(p:Vector3,avant:float)->float:
	if p.x< -42. and p.z> -51.:
		if absf(p.x+58.)<=2.62 and p.z<=-22. and p.z>=-28.:return (-22.-p.z)*.4
		if absf(p.x+58.)<=6.1 and p.z< -28. and p.z>=-38.1 and avant>2.15:return 2.4
		return 0.
	if p.x>42. and p.z> -55.:return amphi.hauteur_briefing(amphi.to_local(p))-amphi.BRIEF_Y
	if p.x>42.:return -4.8*clampf((p.x-42.)/12.,0.,1.)
	if p.z<=-104.:return HIGH*clampf((-104.-p.z)/14.,0.,1.)
	return carte.floor_y(p+Vector3.BACK*27.,avant)

func contient(p:Vector3)->bool:
	var x:=absf(p.x)
	if p.z>27.4 or p.z< -159.:return false
	if p.z> -8.:return x<4.48 and (absf(p.z+8.)>1. or x<3.45)
	if p.z< -136.:return x<12.88
	if p.z< -124.:return x<2.58
	if p.z< -118.:return x<41.55
	if p.z< -104.:return ouvert and absf(p.x-clampf(roundf(p.x/28.),-1.,1.)*28.)<=1.47
	if p.x< -42. and p.z> -51.:return p.x> -73.15 and p.z< -11.65
	if p.x>42. and p.z> -55.:return amphi.dans_briefing(amphi.to_local(p))
	if p.x< -42.:return p.x> -77.75 and absf(p.z+74.)<21.55
	if p.x>42.:return p.x<66.4 and absf(p.z+74.)<(9.92 if p.x>54. else 2.52)
	return true

func limite(p:Vector3,avant:Vector3)->Vector3:
	if not contient(p):return avant
	var h:=floor_y(p,avant.y)
	if absf(h-floor_y(avant,avant.y))>.36:return avant
	p.y=h
	return p
