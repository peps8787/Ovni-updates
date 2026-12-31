"""Depuis la racine du dépôt, construire le correctif incrémental de la 130k."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo

entries = []
def patch(path, anchor, replacement):
    entries.append(dict(op='anchor', path=path, anchor=anchor, replacement=replacement))

siege = 'origine119/temple93/Siege.gd'
op = 'origine119/play/Operation.gd'
patch(siege, 'func tick(dt):', Path(__file__).with_name('Fond.gd').read_text() + '\nfunc tick(dt):')
patch(siege, 'next_order-=dt', 'fond130l(dt)\n\tnext_order-=dt')
patch('origine119/play/HallGuard.gd',
      'if op.original123i and op.zone121k(position) and op.gagne123g and has_meta("ordre93"):',
      '''if has_meta("fond130l") and op.zone121k(position):
				# Même après la perte du commandant, conserver deux axes de progression.
				var poste130l:Vector3=get_meta("fond130l")
				goal=Vector3(poste130l.x,5.75,clampf(player.z-3.-float(index%4)*1.8,-41.,-26.))
			elif op.original123i and op.zone121k(position) and op.gagne123g and has_meta("ordre93"):''')
patch(op, 'return etat.pret and etat.reste==0',
      'return etat.pret and etat.reste==0 and (fuite126!=null or siege93.reserve130l==0)')
patch(op, 'elif original123i:\n\t\tif securise121k():',
      '''elif original123i and not fuite126 and siege93.reserve130l>0:
		objective="Fond du Temple • renforts en approche • %d en réserve"%siege93.reserve130l
		destination=Vector3(30.,5.75,-40.)
		waypoint=destination
		marker.position=destination+Vector3.UP*2.3
		marker.text="RENFORTS"
	elif original123i:
		if securise121k():''')
patch(op, 'marker.text="GARDE • %d m"%ceili(p.distance_to(etat.but))',
      '''marker.text="GARDE • %d m"%ceili(p.distance_to(etat.but))
		if original123i and not fuite126 and siege93.reserve130l>0:objective+=" • réserve %d"%siege93.reserve130l''')
titre='''titre.text!="CHRONOS   /   130k":
				titre.text="CHRONOS   /   130k"'''
patch('atelier128/Extension.gd', titre, titre.replace('130k','130L'))
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130l-fond-'+key,requires=['130k-parvis-92585c894d80'],
    title='130L • 48 renforts au fond du Temple original',
    summary='TEST 188 • 48 soldats supplémentaires dans le hangar, par groupes de huit selon les pertes. Rouvre Godot et commence une nouvelle bataille.',
    entries=entries)
with ZipFile('correctifs/130l-Fond-Temple.zip','w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
print(manifest['id'])
