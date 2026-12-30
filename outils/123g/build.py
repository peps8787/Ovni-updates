from base import d
from pathlib import Path
import hashlib,zipfile,json
here=Path(__file__).parent
def sha(data):return hashlib.sha256(data).hexdigest()
def pack(name,m,files):
 with zipfile.ZipFile(name,'w') as z:
  for path,data in files.items():z.writestr(zipfile.ZipInfo('payloads/'+path+'.bin'),data)
  z.writestr(zipfile.ZipInfo('manifest.json'),json.dumps(m,ensure_ascii=False))
 return Path(name).read_bytes()
z=zipfile.ZipFile('correctifs/123f-Tribune.zip')
m=json.loads(z.read('manifest.json'))
before=d.copy()
for e in m['entries']:
 p=e['path']
 if e['op']=='write':d[p]=z.read('payloads/'+p+'.bin').decode()
 else:
  assert d[p].count(e['anchor'])==1
  d[p]=d[p].replace(e['anchor'],e['replacement'])
files={p:s.encode() for p,s in d.items() if s!=before.get(p)}
m['entries']=[dict(path=p,op='legacy',old=sha(before[p].encode()) if p in before else '',normalized=sha(before[p].encode()) if p in before else '',new=sha(b)) for p,b in files.items()]
repair=pack('correctifs/123f-Tribune-Reprise.zip',m,files)
entries=[]
def patch(p,a,b):
 if p in d:
  assert d[p].count(a)==1,(p,a)
  d[p]=d[p].replace(a,b)
 entries.append(dict(path=p,op='anchor',anchor=a,replacement=b))
def jet(a,b):patch('renfort123/Jet123e.gd',a,b)
jet('var score:=.90','var score:=.48')
jet('if v.manifest.is_empty() and v.passengers.is_empty():continue','if v.get_meta("depart123g",false):continue')
jet('if absf(pos.x)<1.45 or absf(pos.z)>5. or pos.y>2.:continue\n\t\tvar s:=signf(pos.x)','if pos.y>3.:continue\n\t\tvar s:=1. if pos.x>=0. else -1.')
jet('if direction.length()>14. or note<=score:continue','''if absf(pos.x)<3. and absf(pos.z)<2.5:note=1.1-direction.length()*.01
		if direction.length()>26. or note<=score:continue''')
jet('duree>2.','duree>3.5')
jet('cote*(1.85 if etape==1 else 1.15)','cote*(2.25 if etape==1 else .85)')
jet('place=Vector3(cote*1.15','place=Vector3(cote*.85')
jet('if g.jet_on:\n\t\t\tlibre()\n\t\t\treturn false','''if g.jet_on:
			place.x=2.2 if place.x>=0. else -2.2''')
jet('or w.test_move(w.global_transform,cible-w.global_position):','or (etape==1 and w.test_move(w.global_transform,cible-w.global_position)):')
jet('absf(place.x)>1.72','absf(place.x)>1.88')
patch('renfort123/Flotte.gd','pivot.add_child(forme)','''pivot.add_child(forme)
	for i in 5:
		var plaque:=MeshInstance3D.new()
		var dalle:=BoxMesh.new()
		dalle.size=Vector3(3.76,.16,.68) if i<4 else Vector3(3.18,.23,2.4)
		plaque.position=Vector3(0,-.08,-1.02+.68*i) if i<4 else Vector3(0,-.275,0)
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color("475565") if i%2==0 else Color("364450")
		mat.metallic=.6
		dalle.material=mat
		plaque.mesh=dalle
		pivot.add_child(plaque)''')
for prefix in ('','origine119/'):
 patch(prefix+'characters/RearGunship.gd','if manifest.is_empty() and passengers.is_empty() and elapsed>last_drop+2.:','''if manifest.is_empty() and passengers.is_empty() and elapsed>last_drop+2.:
		if equipe123.en_cours:
			if not has_meta("vide123g"):set_meta("vide123g",elapsed)
			if elapsed-float(get_meta("vide123g"))<8.:return
			if world.manual and world.pilot.cabine123e.nav==equipe123.coque:return
			set_meta("depart123g",true)
			dt*=.55''')
patch('renfort123/Equipage.gd','if depart<0.:depart=v.elapsed+(2.6 if file188 else 6.)','if depart<0.:depart=v.elapsed+9.')
patch('renfort123/Equipage.gd','(v.manifest.is_empty() or v.elapsed>=depart)','v.elapsed>=depart')
patch('origine119/Parvis.gd','renforts_temple(cargo),true,side)','renforts_temple(cargo) if manual and manual.has_method("construire_bis") else cargo.slice(0,2)+["soldat@Blanc","soldat@Blanc","soldat@Blanc","soldat@Blanc"]+cargo.slice(2),true,side)')
op='origine119/play/Operation.gd'
patch(op,'func zone121k(p:Vector3)->bool:', '''var parvis123g
var gagne123g:=false

func zone121k(p:Vector3)->bool:
	if is_instance_valid(parvis123g) and not gagne123g:
		return absf(p.x)<22. and p.z>=24. and p.z<53. and p.y>=-3. and p.y<13.''')
patch(op,'if mission121k(dt):return','''if game.challenge and temple121k() and not has_method("construire_bis") and not gagne123g:
		var pos123:Vector3=game.walker.position
		if not is_instance_valid(parvis123g) and (entered or (stage>=2 and pos123.z<=47.)):
			parvis123g=preload("res://origine119/play/Parvis123g.gd").new()
			parvis123g.decalage=Vector3(-30,-5.75,78)
			add_child(parvis123g)
			parvis123g.ouvrir(self,preload("res://origine119/play/Adversaire121L.gd").new(),dt)
		elif is_instance_valid(parvis123g):
			parvis123g.avancer(dt)
		if is_instance_valid(parvis123g):
			if not parvis123g.vaincu():return
			parvis123g.finir(true)
			gagne123g=true
			say("Parvis sécurisé • poursuis dans le Temple")
	if mission121k(dt):return''')
patch('origine119/play/HallGuard.gd','next.z=minf(27.,next.z)','''if has_meta("escorte_anakin") and op.get("parvis123g")!=null and not op.gagne123g:
					next.z=clampf(next.z,30.4,48.5)
					if next.z<38.:next.x=clampf(next.x,-2.4,2.4)
				else:next.z=minf(27.,next.z)''')
p='origine119/play/Parvis123g.gd'
b=(here/'Parvis123g.gd').read_bytes()
entries.append(dict(path=p,op='write',sha256=sha(b)))
g=dict(id='123g-parvis-'+sha(str(entries).encode())[:12],title='123g • Navettes et TEST 188',summary='Pont, jetpack, clones et duel du parvis',requires=[m['id']],entries=entries)
update=pack('correctifs/123g-Parvis.zip',g,{p:b})
gd=(here.parent/'123/Installer123.gd').read_text().split('func installation123()')[0]
gd=gd.replace('NAVETTES   123','TEST 188   /   123g').replace('_est_installe(ID123)','_est_installe("'+g['id']+'")')
gd+='''
func installation123()->String:
	for fichier in ["Reprise123f.zip","123g-Parvis.zip"]:
		var chemin:String="res://"+fichier
		var attendu:String="%s" if fichier=="Reprise123f.zip" else "%s"
		if FileAccess.get_sha256(chemin)!=attendu:return "Archive absente ou incomplète • "+fichier
		var paquet:=_lire_zip(chemin)
		if paquet.is_empty():return "Archive illisible • "+fichier
		if _est_installe(paquet.id):continue
		for requis in paquet.requires:
			if not _est_installe(requis):return "Version requise • "+str(requis)
		_installer(paquet)
		if not _est_installe(paquet.id):return fichier+" • "+erreur
	return "123g installée • ferme et rouvre le projet sans enregistrer les anciens scripts."
'''%(sha(repair),sha(update))
gd='\n'.join(l for l in gd.splitlines() if not l.startswith('const '))
scene='[gd_scene load_steps=2 format=3]\n[sub_resource type="GDScript" id="Script"]\nscript/source = '+json.dumps(gd,ensure_ascii=False)+'\n[node name="Installer123g" type="Control"]\nscript = SubResource("Script")\n'
with zipfile.ZipFile('/workspace/Temple-123g.zip','w') as out:
 for n,b in [('Installer123g.tscn',scene),('Reprise123f.zip',repair),('123g-Parvis.zip',update)]:
  out.writestr(zipfile.ZipInfo(n),b)
 out.writestr(zipfile.ZipInfo('Lire-123g.txt'),'''TEST 188 original • correctif local 123g
Sur une copie du jeu 123e ou 123f, extraire les trois fichiers à côté de project.godot.
Garder les deux ZIP intacts. Dans Godot, ouvrir Installer123g.tscn puis lancer la scène courante (F6).
Après confirmation, fermer puis rouvrir le projet sans enregistrer les scripts précédemment ouverts.
En cas de refus, conserver le message complet. Les fichiers inconnus ne sont pas écrasés.

Lancer TEST 188. Attendre la stabilisation de la navette B ou C, viser une porte à moins de 26 m, puis activer Jetpack. Traverser le pont ou réactiver Jetpack pour sortir.
Après la tourelle, avancer vers la porte pour affronter Anakin et sa garde. Le duel du hangar reste disponible en fin de parcours.
'''.encode())
