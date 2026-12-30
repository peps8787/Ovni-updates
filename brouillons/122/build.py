from pathlib import Path
import zipfile,json,hashlib
def sha(data):return hashlib.sha256(data).hexdigest()
base=Path(Path('base').read_text().strip())
entries=[]
files={}
scripts={}
def patch(path,a,b):
 path='origine119/'+path+'.gd'
 orig=scripts.setdefault(path,(base/path).read_text())
 assert orig.count(a)==1 and (base/path).read_text().count(a)==1 and b not in orig,(path,a)
 scripts[path]=orig.replace(a,b)
 entries.append(dict(op='anchor',path=path,anchor=a,replacement=b))
def write(path,data):
 entries.append(dict(op='write',path=path,sha256=sha(data)))
 files['payloads/'+path+'.bin']=data
for i in [3,5,7,8]:
 write(f'origine119/assaut/Taba122_{i}.dat',Path(f'origine/LAAT_Image_{i}.png').read_bytes())
E='assaut/Escadrille'
T='preload("res://origine119/assaut/Escadrille.gd")'
patch(E,'static func appareil():','''const IMAGES122={"gunship_exterior":3,"gunship_wings":5,"cockpit_interior":7,"cockpit_screens":8}
static var peintures122:Dictionary={}
static func peinture122(mat:Material):
	var cle:=mat.resource_name
	if not peintures122.has(cle):
		var image:=Image.new()
		var chemin:="res://origine119/assaut/Taba122_%d.dat"%IMAGES122[cle]
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(chemin))!=OK:
			push_warning("TABA • image indisponible "+chemin)
			return mat
		image.generate_mipmaps()
		var copie=mat.duplicate()
		copie.albedo_texture=ImageTexture.create_from_image(image)
		peintures122[cle]=copie
	return peintures122[cle]

static func transport122()->Node3D:
	var pivot:=Node3D.new()
	var v=appareil()
	pivot.add_child(v)
	v.rotation.y=-PI/2.
	v.scale=Vector3.ONE*.82
	return pivot

var depart122:=0.
static func appareil():''')
patch(E,'\treturn v\n\nfunc _ready():','''		var mat=m.get_active_material(0)
		if mat and IMAGES122.has(mat.resource_name):
			m.set_surface_override_material(0,peinture122(mat))
	v.set_meta("taba122",peintures122.size()==4)
	return v

func _ready():''')
patch(E,'v.position=Vector3(15*cote,-7.05,85.5)\n\t\tv.rotation.y=.72 if cote==1 else PI-.72','''v.position=Vector3(9.*cote,-7.05,83.)
		v.rotation.y=.42 if cote==1 else PI-.42
		if cote==1:v.add_to_group("patrouille122")''')
patch(E,'var sortie=maxf(0.,t-16.)','''if get_parent().actions.moving:depart122+=dt
	var sortie=maxf(0.,depart122-1.6)''')
patch(E,'v.position.z=85.5+1.6*cos(phase*.49)','v.position.z=83.+.7*cos(phase*.49)')
patch(E,'(15.+.39*sortie*sortie)','(9.+.39*sortie*sortie)')
patch(E,'lerpf(.72 if i==1 else PI-.72,-PI+.98 if i==1 else TAU-.98','lerpf(.42 if i==1 else PI-.42,-PI+.98 if i==1 else TAU-.98')
P='Parvis'
patch(P,'Vector3(side*18.,-10.8,88.)','Vector3(side*12.5,-10.8,85.)')
R='characters/RearGunship'
patch(R,'var ropes:Array=[]','''var ropes:Array=[]
var cabine122:Node3D
# Deux issues de chaque côté, alternées pour laisser passer le soldat précédent.
func crochet122()->Vector3:
	var z:=2.04 if deployed%4<2 else -2.04
	return cabine122.to_global(Vector3(-1.43 if deployed%2==0 else .19,2.1,z))

func descente122(u,haut:Vector3,sol:Vector3)->MeshInstance3D:
	var longueur:=haut.distance_to(sol)
	var corde=piece(Vector3.ZERO,Vector3(.062,longueur,.062),Color("bf792d"))
	corde.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,sol.direction_to(haut))),(haut+sol)*.5)
	u.set_meta("corde122",true)
	u.global_position=haut-Vector3.UP*2.-u.global_basis*Vector3(.27,0,.32)
	return corde''')
patch(R,'rappel=use_rappel','rappel=use_rappel or get_tree().get_meta("temple_v9",false)')
patch(R,'hull.position.y=-1. if use_rappel else 1.6','cabine122=hull\n\t\thull.position.y=-1.')
patch(R,'\t\tif not friendly and world.manual and world.manual.battle:', '''		var haut:=Vector3.ZERO
		if cabine122:
			haut=crochet122()
			goal=world.actions.command_ai.constrain(Vector3(haut.x,landing.y,haut.z))
		if not friendly and world.manual and world.manual.battle:''')
patch(R,'if rappel:\n\t\t\trope=piece','''if cabine122:
			rope=descente122(u,haut,goal)
		elif rappel:
			rope=piece''')
patch(R,'if not is_instance_valid(u): passengers.remove_at(i); continue','''if not is_instance_valid(u):
			if is_instance_valid(passenger.rope):passenger.rope.queue_free()
			passengers.remove_at(i)
			continue''')
patch(R,'u.position=u.position.move_toward(passenger.goal,dt*(3.3 if rappel else 1.8))','''if cabine122:
			var corde:Node3D=passenger.rope
			var axe:=corde.global_basis.y
			var reste:=maxf(0.,u.position.y-passenger.goal.y-dt*3.3)
			var main:Vector3=u.global_basis*Vector3(.27,0,.32)
			var depart:Vector3=passenger.goal+axe*(corde.mesh.size.y)-Vector3.UP*2.-main
			u.position=passenger.goal.lerp(depart,clampf(reste/maxf(.01,depart.y-passenger.goal.y),0.,1.))
			u.set_meta("prise122",u.to_local(passenger.goal+axe*((reste+2.)/axe.y)))
		else:
			u.position=u.position.move_toward(passenger.goal,dt*(3.3 if rappel else 1.8))''')
for after in ['if bonus: world.manual.battle.landed+=1','']:
 a='u.deploying=false'+('\n\t\t\t'+after if after else '\n\tfor u in world.guards:')
 patch(R,a,'''u.deploying=false
			if cabine122:
				u.position=passenger.goal
				u.remove_meta("corde122")
				u.remove_meta("prise122")'''.replace('passenger.goal','item.goal' if not after else 'passenger.goal')+a[len('u.deploying=false'):])
patch('characters/Clone','if reflexe_rex>0.:','''if deploying and has_meta("corde122") and not suspended and not ragdoll and not corpse:
		var main:Vector3=get_meta("prise122",Vector3(.27,2.,.32))
		var poignee:Vector3=parts[13].transform*Vector3(-.14,1.289,.298)
		preload("res://animations/Tir.gd").stance(parts,0.,0.,0.,[poignee,main])
	if reflexe_rex>0.:''')
A='Appui188'
patch(A,'var m:Node3D=preload("res://models/NavetteV188.glb").instantiate()','''var m:Node3D='''+T+'''.transport122()
	m.get_child(0).position.y=-1.''')
patch('OVNI_Grace_Temple','var navette=charges[NAVETTE].instantiate()','var navette='+T+'.transport122()')
patch('play/Operation','extraction=load("res://models/NavetteV188.glb").instantiate()','extraction='+T+'.transport122() if temple_v9 else load("res://models/NavetteV188.glb").instantiate()')
patch('ztt/TempleRun','craft=preload("res://models/NavetteV188.glb").instantiate()','craft='+T+'.transport122() if get_tree().get_meta("temple_v9",false) else preload("res://models/NavetteV188.glb").instantiate()')
patch(A,'func basculer(op):','''var observation122:=false
func filmer122(op):
	var arbre=op.get_tree()
	var modele:Node3D=arbre.get_first_node_in_group("patrouille122")
	var rappel:=false
	for s in arbre.get_nodes_in_group("rear_transports"):
		if s.flank_side<0 or not s.cabine122 or s.elapsed<3. or s.position.y>s.landing.y+11.:continue
		if s.manifest.is_empty() and s.passengers.is_empty():continue
		modele=s.cabine122
		rappel=true
		break
	if not modele:modele=coque.get_child(0)
	var centre:=modele.global_position+Vector3.UP*(-1. if rappel else 1.8)
	var recul:=Vector3(-7.,2.8,14.) if rappel else Vector3(-9.,3.,13.)
	vue.global_position=centre+modele.global_basis.orthonormalized()*recul
	vue.look_at(centre)
	tir=false

func basculer(op):''')
patch(A,'if not pilote:\n\t\top.game.camera.make_current()','''if not pilote:
		observation122=false
		op.game.camera.make_current()''')
patch(A,'var cote:=coque.global_basis.x','''if observation122:
		filmer122(op)
		return
	var cote:=coque.global_basis.x''')
C='play/Controls'
patch(C,'if not op.game.battle_deployed:caption("Déploiement en cours"','''if op.soutien188.observation122:
				button("Bord","Retour au sol",25,28,210,61,true)
				caption("TABA   /   Vue extérieure",Vector2(w*.5-210,54),420,22,GOLD)
				return
			if not op.game.battle_deployed:caption("Déploiement en cours"''')
patch(C,'button("Bord","Canonnière",w*.5-95,111,190,54)','''button("Bord","Canonnière",w*.5-95,111,190,54)
		if op.temple_v9:button("Vue122","Vue TABA",w*.5+102,111,166,54)''')
patch(C,'if id=="Bord":\n\t\tclear()','''if id=="Vue122" and not op.soutien188.pilote:
		clear()
		op.soutien188.observation122=true
		op.soutien188.basculer(op)
		queue_redraw()
		return
	if id=="Bord":
		clear()''')
uid='122-taba-'+sha(json.dumps(entries).encode())[:12]
meta=dict(id=uid,title="122 • TABA HD et rappel",requires=["rex-phase2-690564a16099"],summary="TEST 188 et V188 bis • Vue TABA, textures 006 et déploiement par les portes.",entries=entries)
files['manifest.json']=json.dumps(meta,ensure_ascii=False).encode()
files['LIRE.txt']=Path('LIRE.txt').read_bytes()
with zipfile.ZipFile('122-TABA-HD.zip','w') as z:
 for k,v in files.items():z.writestr(zipfile.ZipInfo(k),v,compress_type=zipfile.ZIP_DEFLATED)
print(uid)
