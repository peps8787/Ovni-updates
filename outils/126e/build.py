"""Construit depuis la racine du dépôt. Aucune réécriture des ZIP publiés."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json

entries = []
script = Path('outils/126e/Percee.gd').read_bytes()
path = 'percee126e/Percee.gd'
entries.append(dict(op='write', path=path, sha256=sha256(script).hexdigest()))


def patch(file, anchor, replacement):
    entries.append(dict(op='anchor', path='origine119/'+file+'.gd',
                        anchor=anchor, replacement=replacement))


patch('play/Operation', 'fuite126=load("res://fuite126/Course.gd").new()',
      'fuite126=load("res://percee126e/Percee.gd").new()')
battle = 'ztt/Battle53'
patch(battle, 'func status()->String:\n\tif op.fuite126:return "Mission • G1"',
      '''var percee126e

func status()->String:
	var sequence=op.fuite126 if op.fuite126 else percee126e
	if sequence:
		if charge<45:return "Barrage du Temple • %d/45"%charge
		if sequence.resultat!="":return sequence.resultat
		return sequence.message
	if op.original123i:return "Temple • gagne les marches"''')
patch(battle, 'if charge_clock<0. and breach_ready():', '''if op.original123i:
		# La percée géographique reste possible même si les transports
		# ont maintenu l'effectif ennemi au-dessus du seuil historique.
		if not percee126e and (g.walker.position.z<=80. or breach_ready()):
			percee126e=load("res://percee126e/Percee.gd").new()
			percee126e.installer(op)
		if percee126e:percee126e.avancer(dt)
	elif charge_clock<0. and breach_ready():''')
patch(battle, 'if charge_clock>=0. and charge<40:', 'if not op.original123i and charge_clock>=0. and charge<40:')
patch(battle, 'next_ship=duo+9.', '''if op.original123i and (g.walker.position.z<45. or (percee126e and percee126e.resultat=="")):return
		next_ship=duo+9.''')
patch(battle, 'troops=g.renforts_temple(troops)', '''if op.original123i:point=Vector3(side*12.,0.,clampf(pos.z-15.,41.,85.))
		troops=g.renforts_temple(troops)''')
patch('play/Controls', 'Charge %d/40   •   Flancs', 'Charge %d/%d   •   Flancs')
patch('play/Controls', 'op.battle.charge,op.battle.flank,',
      'op.battle.charge,45 if op.original123i else 40,op.battle.flank,')

# Les deux appels arrière de TEST 188 sont désormais effectués par la
# percée. Ne jamais annuler jardins, navettes d'ouverture ou V188 bis.
patch('Parvis', 'if rear188<0. and t>=35. and (front<98. or active<65)',
      'if not (manual and manual.original123i) and rear188<0. and t>=35. and (front<98. or active<65)')
cmd = 'characters/Commandement'
patch(cmd, 'if not can_order(g,age) or waves>=3 or t<next_wave: return ""',
      '''if not can_order(g,age) or waves>=3 or t<next_wave: return ""
	if game.manual and game.manual.original123i and game.manual.battle:
		var sequence=game.manual.battle.percee126e
		if game.walker.position.z<45. or (sequence and sequence.resultat==""):return ""''')
patch(cmd, 'var behind:bool=game.mission.idle>9. and point.z<84.',
      'var behind:bool=game.mission.idle>9. and point.z<84. and not (game.manual and game.manual.original123i)')
patch(cmd, 'launch_transport(drop,manifest,waves%2==1,s)',
      '''if game.manual and game.manual.original123i:
			drop=constrain(Vector3(s*12.,0.,clampf(point.z-15.,41.,85.)))
		launch_transport(drop,manifest,waves%2==1,s)''')
patch(cmd, 'launch_transport(drop,manifest,waves%2==1)\n\treturn "G%d · Renforts !',
      '''if game.manual and game.manual.original123i:
		launch_transport(constrain(Vector3(12.,0.,clampf(game.walker.position.z-15.,41.,85.))),manifest,waves%2==1,1)
	else:launch_transport(drop,manifest,waves%2==1)
	return "G%d · Renforts !''')

# Priorité au barrage sans contourner le plafond historique de trois tireurs,
# les obstacles, la réaction des soldats ou le mode spectateur.
patch('characters/Formation188', 'var priority:bool=dist<18. and (player_slots.size()<2 or (id+u.salvo+1)%5<2)',
      '''var priority:bool=dist<18. and (player_slots.size()<2 or (id+u.salvo+1)%5<2)
		if u.has_meta("barrage126e") and dist<30.:priority=true''')


def encode(obj):
    return json.dumps(obj, sort_keys=True, ensure_ascii=False).encode()


key = sha256(encode(entries)).hexdigest()[:12]
manifest = dict(id='126e-percee-'+key, title='126e • La percée du Temple',
                summary='TEST 188 et La fuite du général • 45 soldats, deux canonnières et extraction de G1. Ferme et rouvre le projet.',
                requires=['126d-alina-718112ae1eac'], entries=entries)
with ZipFile('correctifs/126e-Percee.zip', 'w') as archive:
    for name, data in [('manifest.json', encode(manifest)), ('payloads/'+path+'.bin', script)]:
        archive.writestr(ZipInfo(name), data, compress_type=ZIP_DEFLATED)
print(manifest['id'])
