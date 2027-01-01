"""Correctif cumulatif après 136, distribution par Mise facile."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

here = Path(__file__).resolve().parent
packs = here.parents[1] / 'correctifs'
with ZipFile(packs / '136-Mission-Alina.zip') as archive:
    parent = json.loads(archive.read('manifest.json'))['id']
payload = (here / 'EssaisCombat.gd').read_bytes()
name = 'auto134/EssaisCombat.gd'
entries = [dict(op='write', path=name, sha256=hashlib.sha256(payload).hexdigest())]


def patch(old, new, path='auto134/Ecole.gd'):
    entries.append(dict(op='anchor', path=path, anchor=old, replacement=new))


# Conditions de la comparaison
patch('if nom=="Ahsoka":\n\t\tvar avant=suivi.get', '''if nom=="Ahsoka":
		terrain.observer(n)
		var avant=suivi.get''')
patch('elif v and b.points==note and origine!="Qwen":motif="score inchangé"', '''elif v and b.points==note and origine!="Qwen":
		if nom!="Ahsoka" or origine!="Combat local" or candidat.distance>=v.code.distance or not terrain.departage(candidat.distance):
			motif="score inchangé"''')
patch('var tour=0', '''var tour=0
var terrain=preload("res://auto134/EssaisCombat.gd").new()''')
patch('if quoi==NOTIFICATION_APPLICATION_PAUSED and pending:sauver()', '''if quoi==NOTIFICATION_APPLICATION_PAUSED:
		terrain.quitter()
		if pending:sauver()''')
patch('if not is_instance_valid(s) or not s.autorise():\n\t\tif pending:sauver()', '''if not is_instance_valid(s) or not s.autorise():
		terrain.quitter()
		if pending:sauver()''')
patch('maintenant+=dt\n\treserve-=dt', '''maintenant+=dt
	if dt>.12:terrain.ralentir(maintenant)
	reserve-=dt''')
patch('if verrou:\n\t\tetat="Carnet illisible', '''if verrou:
		terrain.quitter()
		etat="Carnet illisible''')
patch('if not actif or not autorise():\n\t\tetat="Auto en pause', '''if not actif or not autorise():
		terrain.quitter()
		etat="Auto en pause''')
patch('''		etat="Combat • programmes en service"
		return''', '''		etat=terrain.pas(self,Engine.get_frames_per_second())
		return
	terrain.quitter()''')
patch('Essais des trois compagnons', 'Essais des trois compagnons • Combat local = tests légers d’Ahsoka', 'auto134/Labo.gd')
patch('une par minute active hors combat au maximum', 'une par minute hors combat au maximum. En combat, seuls les essais tactiques légers continuent.', 'auto134/Labo.gd')
a='titre.text!="CHRONOS   /   136":\n\t\t\t\ttitre.text="CHRONOS   /   136"'
patch(a, a.replace('136', '136a'), 'atelier128/Extension.gd')
key = hashlib.sha256(json.dumps(entries, sort_keys=True).encode()).hexdigest()[:12]
manifest = dict(id='136a-combat-'+key, requires=[parent], entries=entries,
                title='136a • Essais légers en combat',
                summary='Ahsoka • un essai à la fois, au rythme du jeu. Rouvre Godot puis Mes compagnons → Ahsoka • Auto → Journal des essais.')
dest = packs / '136a-Essais-Combat.zip'
with ZipFile(dest, 'w') as archive:
    archive.writestr(ZipInfo('manifest.json'), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    archive.writestr(ZipInfo('payloads/'+name+'.bin'), payload, compress_type=ZIP_DEFLATED)
print(manifest['id'], hashlib.sha256(dest.read_bytes()).hexdigest())
