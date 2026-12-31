"""Reprise de la file 123k sans dépendre des détails du choix neuronal."""
import json
from zipfile import ZipFile, ZipInfo

with ZipFile('correctifs/123k-Temple.zip') as archive:
    manifest=json.loads(archive.read('manifest.json'))
path='ovni/Autonomie107.gd'
entries=[e for e in manifest['entries'] if e['path']!=path]
# Le même identifiant permet au lanceur de lever la réservation après l'échec.
anchor='zone_tir=false'
replacement='''# Limiter le repli continu même si le réseau local le préfère.
	var reste123k:=maxf(0.,float(get_meta("riposte123k",0.))-temps)
	var recul123k:=0.
	if is_instance_valid(menace) and permis() and not epuisee and not epargne and autonomie in ["Libre","Menaces"] and action in ["repli","garde","trajet","assaut"]:
		if action=="repli":
			recul123k=float(get_meta("recul123k",0.))+temps
			if recul123k>=1.2:
				reste123k=3.
				recul123k=0.
		if reste123k>0. or (vie>40. and (action=="repli" or autonomie=="Menaces" or not danger)):
			action="assaut"
	else:
		reste123k=0.
	set_meta("recul123k",recul123k)
	set_meta("riposte123k",reste123k)
	zone_tir=false'''
entries.append(dict(op='anchor',path=path,anchor=anchor,replacement=replacement))
manifest.update(entries=entries,title='123k • Reprise Alina et renforts du Temple')
with ZipFile('correctifs/123k-Reprise.zip','w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
