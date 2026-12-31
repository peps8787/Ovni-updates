"""Depuis la racine du dépôt, python3 outils/126h/build.py."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

scripts = {'campagne126h/'+p.name: p.read_bytes() for p in sorted(Path(__file__).parent.glob('*.gd'))}
entries = [dict(op='write', path=path, sha256=sha256(content).hexdigest())
           for path, content in scripts.items()]
def patch(path, old, new):
    entries.append(dict(op='anchor', path=path+'.gd', anchor=old, replacement=new))


battle = 'origine119/ztt/Battle53'
actions = 'origine119/powers/Actions'
script = 'preload("res://campagne126h/Campagne.gd")'
patch(battle, 'func waves(dt:float):', f'var flotte126h={script}.new()\n\nfunc waves(dt:float):')
a = 'if not percee126e and g.walker.position.z<=80.:'
patch(battle, a, 'flotte126h.avant(op,dt)\n\t\t'+a)
patch(battle, 'percee126e=load("res://marches126g/Marches.gd").new()', 'percee126e=flotte126h')
patch(battle, 'if not g.pro_mode or not g.io.alive(): return',
      'if not op.original123i and (not g.pro_mode or not g.io.alive()): return')
patch(battle, 'op.say("Duo engagé • 50 renforts bonus")',
      'op.say("Campagne • Renforts activés" if op.original123i else "Duo engagé • 50 renforts bonus")')
patch(battle, 'if cargo<capacite_renforts() and flank==26', 'if not op.original123i and cargo<capacite_renforts() and flank==26')
a = 'actions.command_ai.launch_transport(Vector3(side*18.,-10.8,88.),renforts_temple(cargo) if manual and manual.has_method("construire_bis") else cargo.slice(0,2)+["soldat@Blanc","soldat@Blanc","soldat@Blanc","soldat@Blanc"]+cargo.slice(2),true,side)'
patch('origine119/Parvis', a, 'var lateral126h='+a+'\n\t\tif manual and manual.original123i and not manual.fuite126:'+script+'.travers(lateral126h)\n\tif manual and manual.original123i and not manual.fuite126:'+script+'.face_depart(self)')
a = 's.equipe123.has_method("vol"):originaux123i.append(s)'
patch('origine119/assaut/Escadrille', a, 's.flank_side!=0 and '+a)
a = 'static func face(v,bord:float,dt:float):'
patch('marches126g/Vol', a, a+'\n\tif v.has_meta("travers126h"):return')
a = 'func request_g2_wave(t:float,age:float,anchor:Vector3) -> String:'
patch('origine119/characters/Commandement', a, a+'\n\tif game.manual and game.manual.original123i and not game.manual.fuite126:return ""')
a = 'if g.allied and g!=controlled and pression121k:target=pression121k.couvrir(g,target)'
patch(actions, a, 'if not g.allied and g.has_meta("arrogant126h"):target='+script+'.viser(self,g,target)\n\t\t\t'+a)
patch(actions, 'else 1.95 if g.rank==2', 'else 2.45 if not g.allied and g.has_meta("arrogant126h") else 1.95 if g.rank==2')
a = 'if not is_instance_valid(parvis123g) and (entered or (stage>=2 and pos123.z<=47.)):'
patch('origine119/play/Operation', a, a+'\n\t\t\tif original123i and battle and not battle.flotte126h.pret():\n\t\t\t\tobjective="Repousse les renforts du Temple"\n\t\t\t\treturn')
key = sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id='126h-campagne-'+key, title='126h • Campagne TEST 188',
                summary='Neuf navettes, renforts intégrés, ordres de G2 et pose à plat sur les flancs.',
                requires=['126g-marches-f1a129f9d598'], entries=entries)
with ZipFile('correctifs/126h-Campagne.zip', 'w') as archive:
    archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    for path, content in scripts.items():
        archive.writestr(ZipInfo('payloads/'+path+'.bin'), content, compress_type=ZIP_DEFLATED)
