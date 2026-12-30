"""python3 construire.py PROJET_121s ZIP_MODELES_122 FICHIER_DE_SORTIE"""
import sys,json,hashlib,zipfile
from pathlib import Path
src=Path(__file__).parent
root,modeles,out=map(Path,sys.argv[1:])
ops=[]
fichiers={}
def sha(b):return hashlib.sha256(b).hexdigest()
def patch(file,a,b):
 path=prefix+file
 orig=(root/path).read_text()
 source=fichiers.get(path,orig)
 assert a in orig and source.count(a)==1 and b not in source,(path,a)
 fichiers[path]=source.replace(a,b)
 ops.append(dict(op='anchor',path=path,anchor=a,replacement=b))
for prefix in ['','origine119/']:
 def vol(a,b):patch('characters/RearGunship.gd',a,b)
 def feu(a,b):patch('powers/Actions.gd',a,b)
 def op(a,b):patch('play/Operation.gd',a,b)
 # Remonter les deux appareils de patrouille au-dessus des lignes de descente.
 a='\t\tvar v=appareil()\n\t\tadd_child(v)'
 patch('assaut/Escadrille.gd',a,'''		var v=Node3D.new()
		add_child(v)
		var escorte123=appareil()
		v.add_child(escorte123)
		escorte123.position.y=15.
		escorte123.scale=Vector3.ONE*1.22
		for surface123 in escorte123.find_children("*","MeshInstance3D",true,false):
			surface123.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF''')
 if prefix:
  # Les points V188 sont contrôlés au départ de la corde. Douze places physiques.
  vol('if not manifest.is_empty() and elapsed>=next_drop and','if (not equipe123.en_cours or passengers.size()<12) and not manifest.is_empty() and elapsed>=next_drop and')
  vol('if not friendly and world.manual and world.manual.battle:', 'if not equipe123.en_cours and not friendly and world.manual and world.manual.battle:')
 else:
  vol('if not bataille45.admit("navette",goal):','if not equipe123.admettre(self,bataille45,goal):')
 vol('var ropes:Array=[]','var ropes:Array=[]\nvar equipe123=preload("res://renfort123/Equipage.gd").new()')
 a='\tif get_tree().get_meta("temple_v9",false):'
 vol(a,'\tif not friendly:\n\t\tequipe123.file188='+str(bool(prefix)).lower()+'\n\t\tequipe123.preparer(self)\n\tel'+a[1:])
 a='\tvar altitude:=6.5 if rappel else .55'
 vol(a,'\tequipe123.orienter(self)\n'+a)
 indent='\t\t' if prefix else '\t\t\t'
 a='\n'.join(indent+line for line in ['u.position=goal+Vector3.UP*(altitude if rappel else .55)','var rope:MeshInstance3D=null','if rappel:','\trope=piece(Vector3.ZERO,Vector3(.045,altitude,.045),Color("25262b"))','\trope.global_position=goal+Vector3.UP*altitude*.5','passengers.append({"unit":u,"goal":goal,"rope":rope})'])
 vol(a,indent+'if equipe123.en_cours:\n'+indent+'\tequipe123.embarquer(self,u,goal)\n'+indent+'else:\n'+'\n'.join('\t'+line for line in a.splitlines()))
 a='func continue_deployment(dt:float):'
 vol(a,a+'\n\tequipe123.etape(self,dt)')
 a='\t\tif not is_instance_valid(u): passengers.remove_at(i); continue'
 vol(a,a+'\n\t\tif passenger.has("poste") and (not passenger.sorti or passenger.has("sortie")):continue')
 a='\t\t\tu.deploying=false\n\t\t\tif bonus: world.manual.battle.landed+=1'
 vol(a,'''			equipe123.liberer(u)
			if passenger.has("poste"):equipe123.au_sol.append(u)
			if bonus: world.manual.battle.landed+=1''')
 a='func capture():'
 vol(a,a+'''\n	equipe123.nettoyer(self)
	for p in passengers:
		p.unit.set_allied(true)''')
 a='func burst():\n\tif is_queued_for_deletion(): return'
 vol(a,a+'''\n	equipe123.nettoyer(self)
	for p in passengers:equipe123.liberer(p.unit)''')
 feu('if not is_instance_valid(g) or g.health<=0. or g.escaped or g.deploying: return\n\thit_count+=1','if not is_instance_valid(g) or g.health<=0. or g.escaped or (g.deploying and not g.has_meta("a_bord123")): return\n\thit_count+=1')
 feu('func fire_training(g, _target: Vector3) -> void:', 'func fire_training(g, _target: Vector3, couverture123:=false) -> void:')
 feu('spawn_bolt(g,aim,null,0,false)','spawn_bolt(g,aim,null,0,false,false,false,null,couverture123)')
 feu('io_return:bool=false, bounce_origin:Variant=null) -> void:', 'io_return:bool=false, bounce_origin:Variant=null, couverture123:=false) -> void:')
 feu('or g.deploying or g.held_until>age or g.health<=0.: return','or (g.deploying and not couverture123) or g.held_until>age or g.health<=0.: return')
 op('if battle and battle.shoot_ship():','''var vise123=preload("res://renfort123/Equipage.gd").viser(self,origin,forward())
			if not vise123 and battle and battle.shoot_ship():''')
 op('var t=null if beach and not deck else direct_shot(origin,forward())','''var t=null if beach and not deck else direct_shot(origin,forward())
			if vise123 and (not t or origin.distance_squared_to(vise123.centre())<origin.distance_squared_to(t.centre())):t=vise123''')
prefix=''
# Réserver les créneaux du vol déjà engagé avant les postes intérieurs.
op('not battle or battle.places116b()>0 or (postes20<4 and not game.actions.moving)', 'not battle or battle.places116b()>battle.reserver123() or (postes20<4 and not game.actions.moving)')
a='func places116b()->int:'
patch('ztt/Battle53.gd',a,'''func reserver123()->int:
	if op.entered or op.finished or not g.actions.moving:return 0
	for v in escadre35:
		if is_instance_valid(v) and not v.is_queued_for_deletion() and not v.friendly and not v.manifest.is_empty():return v.manifest.size()
	if not complet116b or vols31>=6 or not air116b or pertes116b<PERTES116B or taille116b>0 or sommet_restant116b>0:return 0
	if g.actions.age>prochaine116b+7.:return 0
	return VOL116B

'''+a)
op('if is_instance_valid(u):u.tick(dt)','if is_instance_valid(u) and not u.has_meta("a_bord123"):u.tick(dt)')
op('if beach and field.busy(): return','''if beach and field.busy(): return
	if beach and field and "baie123" in field and field.baie123:field.baie123.avancer(self,dt)''')
def iska(a,b):patch('play/Iska.gd',a,b)
iska('var hostile','var hostile\nvar baie123=preload("res://renfort123/Baie.gd").new()')
iska('hostile=fleet[3]\n\thostile.rotation.y=PI','hostile=baie123.creer(self,Vector3.ZERO,-PI/2.)\n\thostile.hide()')
iska('''		if city:
			u.deploying=true
			u.position=hostile.position+Vector3((i-2)*.7,0,0)
			u.suspended=true
			var drop:Tween=u.create_tween()
			drop.tween_property(u,"position",pos,.8)
			drop.tween_callback(func():
				u.deploying=false
				u.suspended=false)''','''		if city:baie123.ajouter(u)''')
iska('for i in mini(5,mini(remaining,16-op.count_hostile(op.units))):','for i in mini(5,mini(remaining,16-op.count_hostile(op.units))):\n\t\tif city and baie123.places.size()>=12:break')
iska('if remaining==0:\n\t\t\t\t\ttakeoff+=dt','if remaining==0 and baie123.places.is_empty():\n\t\t\t\t\ttakeoff+=dt')
# La navette de gauche reste dédiée à l’extraction.
patch('taba/Mission.gd','var op\nvar game','var op\nvar game\nvar baie123=preload("res://renfort123/Baie.gd").new()')
patch('taba/Deck.gd','\tpiece_ship(at(26.5,18))','\tvar secondaire123=piece_ship(at(26.5,18))\n\tsecondaire123.name="Secondaire123"')
patch('taba/Mission.gd','\tspawn_at(reserves.pop_front(),true)','''	var renfort123=spawn_at(reserves.pop_front(),true)
	if op.stage in [4,5] and renfort123.position.distance_to(at(26.5,18))<15. and baie123.places.size()<12:
		if not baie123.coque:
			get_node("Secondaire123").hide()
			baie123.creer(self,at(26.5,18)+Vector3.UP*2.35,PI/2.)
		baie123.ajouter(renfort123)''')
patch('taba/FinalHangar.gd','\tsections_ready=true','''	sections_ready=true
	if not op.tour and not baie123.coque:
		second_shuttle.hide()
		baie123.creer(self,Vector3(12,2.4,24.2),PI/2.)
		for soldat123 in op.units.slice(-12):
			if soldat123.get_meta("hangar_section",0)==1 and not soldat123.allied:
				baie123.ajouter(soldat123)''')

def ajouter(name,data):
 z.writestr(zipfile.ZipInfo(name),data,compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
def inclure(n,b):
 path='renfort123/'+n
 ops.append(dict(op='write',path=path,new=sha(b),sha256=sha(b)))
 ajouter('payloads/'+path+'.bin',b)
assert sha(modeles.read_bytes())=='185eca9ee314515c3b87c3841c2a0c099bfe4780f2934e0bf4dcaed3c45c5ff7'
with zipfile.ZipFile(out,'w') as z, zipfile.ZipFile(modeles) as archive:
 for f in sorted((src/'renfort123').iterdir()):
  if f.suffix in ['.txt','.gd']:inclure(f.name,f.read_bytes())
 for m in ['B_Diorama','C_Gunship']:
  inclure(m[0]+'.dat',archive.read(next(n for n in archive.namelist() if n.endswith('Modeles/'+m+'.glb'))))
 code='123-equipage-'+sha(json.dumps(ops,sort_keys=True).encode())[:12]
 ajouter('manifest.json',json.dumps(dict(id=code,title='123 • Navettes et équipages',summary='Débarquement, tireurs de couverture et relève selon les pertes. Base 121s. Usage non commercial, voir renfort123/Credits.txt.',requires=['121s-duel-f61718c2'],entries=ops),ensure_ascii=False,indent=2))
 assert sum(x.file_size for x in z.infolist())<64*1024*1024
assert out.stat().st_size<32*1024*1024
print(code,len(ops),out.stat().st_size,sha(out.read_bytes()))
