"""Construire le correctif commun aux deux branches depuis la racine du dépôt."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo

entries, payloads = [], {}
for name in ['Equipe', 'Force']:
    path = 'combat123n/' + name + '.gd'
    data = Path(__file__).with_name(name+'.gd').read_bytes()
    payloads['payloads/'+path+'.bin'] = data
    entries.append(dict(op='write', path=path, sha256=sha256(data).hexdigest()))

def patch(path, anchor, replacement):
    entries.append(dict(op='anchor', path=path, anchor=anchor, replacement=replacement))

duel = 'play/Duel121L.gd'
bis = 'v188bis/Duel.gd'
tribune = 'v188bis/Tribune123f.gd'
op = 'origine119/play/Operation.gd'
patch(duel, 'boss.max_health=100. if op.get("tribune123")!=null else 650.\n\tboss.health=boss.max_health',
      'boss.max_health=100.\n\tboss.health=100.')
patch(duel,'var garde121s:=[]','''var equipe123n=preload("res://combat123n/Equipe.gd").new()
var force123n=preload("res://combat123n/Force.gd").new()
var garde121s:=[]''')
patch(duel,'\tif boss.impact121l and boss.health<=0.:\n\t\tcloture121s()', '''\tequipe123n.avancer(self,dt)
\tforce123n.avancer(self,dt)
\tif boss.impact121l and boss.health<=0.:
\t\tcloture121s()''')
patch(duel,'\tfini=true\n\tliberer121s(true)', '''\tfini=true
\tequipe123n.finir()
\tforce123n.finir()
\tliberer121s(true)''')
patch(duel,'func _exit_tree():','''func _exit_tree():
\tequipe123n.finir()
\tforce123n.finir()''')
patch(duel,'func impact121s(liste:Array):\n\tvar n:=0','''func impact121s(liste:Array):
\tif force123n.special(self,liste):return
\tvar n:=0''')
patch(duel,'var portee:=6.6','var portee:float=force123n.choisir(self,distance,liste)')
patch(duel,'boss.health=minf(boss.max_health,boss.health+22.)','boss.health=minf(boss.max_health,boss.health+8.)')
patch(duel,'dt*(5.6 if boss.health<260. else 4.)','dt*(5.6 if boss.health<boss.max_health*.4 else 4.)')
patch(duel,'op.marker.text="ANAKIN  •  %d PV"%ceili(boss.health)',
      'op.marker.text=("Entrée • prépare ton équipe" if boss.entree121l else "ANAKIN  •  %d PV"%ceili(boss.health))')
for prefix in ['', 'origine119/']:
    actor=prefix+'play/Adversaire121L.gd'
    patch(actor,'if not is_finite(amount) or amount<=0.:return','''if not is_finite(amount) or amount<=0.:return
\tvar impact123n:float=amount
\tif source_id>=0:amount*=.55''')
    patch(actor,'var avant:=health\n\thealth=maxf(0.,health-amount)','''# Même sous pression, une touche valide inflige des dégâts.
\tvar plancher123n:float=impact123n*(.22 if source_id>=0 else .45)
\tif get_meta("absorption121s",false) and "sabre" not in cause.to_lower():
\t\tamount=minf(amount,impact123n*.55)
\tvar avant:=health
\thealth=maxf(0.,health-maxf(plancher123n,amount))''')
    patch(prefix+'play/HallGuard.gd','func tick(dt:float):','''func tick(dt:float):
\tif allied and has_meta("equipe123n"):return''')
    patch(prefix+'powers/Actions.gd','\t\tif g.corpse: continue\n\t\tif g==held or g==pull_target or g==game.io.pull_target: continue',
          '''\t\tif g.corpse: continue
\t\tif g.allied and g.has_meta("equipe123n"):continue
\t\tif g==held or g==pull_target or g==game.io.pull_target: continue''')
patch('origine119/play/Adversaire121L.gd','''if op.get("tribune123")!=null and cause=="Tir":
\t\tif op.elapsed<float(get_meta("prochaine123",-1.)):return
\t\tset_meta("prochaine123",op.elapsed+.38)''','''if op.get("tribune123")!=null and cause=="Tir" and source_id>=0:
\t\t# La cadence appartient au tireur, y compris dans la Tribune.
\t\tamount*=.8''')
patch('origine119/characters/Clone.gd','if allied and get_meta("bouclier188",false):return',
      'if allied and get_meta("bouclier188",false):amount*=.5')
patch('v188bis/Soldat.gd','func tick(dt:float):','''func tick(dt:float):
\tif allied and has_meta("equipe123n"):return''')
patch(op,'func passage121n(dt:float):','''func passage121n(dt:float):
\tif is_instance_valid(parvis123g) and not gagne123g:return
\tif is_instance_valid(duel121l) and not duel121l.fini:return''')
patch(op,'if not success and is_instance_valid(duel121l):duel121l.finir(false)','''if not success and is_instance_valid(duel121l):duel121l.finir(false)
\tif not success and is_instance_valid(parvis123g):parvis123g.finir(false)''')
patch(op,'if not parvis123g.vaincu():return','''if not parvis123g.vaincu():
\t\t\t\tvar escorte123n:Array=parvis123g.hostiles121s()
\t\t\t\tdestination=escorte123n[0].position if parvis123g.boss.health<=0. and not escorte123n.is_empty() else parvis123g.boss.position
\t\t\t\twaypoint=destination
\t\t\t\treturn''')
patch(bis,'boss.parade121l=not (suite>.01 and suite<.16)','boss.parade121l=suite>.19 and suite<.36')
patch(bis,'boss.health=minf(100.,boss.health+22.)','boss.health=minf(100.,boss.health+8.)')
patch(tribune,'''\tfor u in op.units:
\t\tif vivant(u) and u.allied and u.get("title")!="IO" and not u.suspended and not u.ragdoll:armee.append(u)
\twhile armee.size()<60:
\t\tarmee.append(op.spawn(Vector3(0,0,40),true))''','''\tfor u in op.units+jeu.guards:
\t\tif vivant(u) and u.allied and u.get("title")!="IO" and not u.suspended and not u.ragdoll and not u.get("deploying") and u not in armee and u not in op.rallied:
\t\t\tarmee.append(u)''')
patch(tribune,'if (en_vol or actif) and is_instance_valid(c):','if (en_vol or actif) and is_instance_valid(c) and c.is_inside_tree():')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='123n-equipe-'+key,requires=['123l-retour-f417d2ee02ff','123m-analyse-00f96714d915'],
    title='123n • Duel en équipe et pouvoirs de la Force',
    summary='Rouvre Godot. Boss à 100 PV, appui des survivants, bouclier partiel et pouvoirs selon la situation.',
    entries=entries)
with ZipFile('correctifs/123n-Equipe.zip','w') as archive:
    for name,data in payloads.items():
        archive.writestr(ZipInfo(name),data)
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
print(manifest['id'])
