"""Construit la branche consultative sans modifier le candidat 121e."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

HERE=Path(__file__).resolve().parent
PACKS=HERE.parents[1]/'correctifs'
BASE='121e-direct-f8620680463b'
AUTO='Autonomie107.gd'
LAB='Atelier109.gd'
DIAG='Diagnostic47.gd'
NEU='NeuronesAlina.gd'
NEW='Innovation121f.gd'
def sha(b):
    return sha256(b).hexdigest()

def once(s,a,b):
    assert s.count(a)==1,a
    return s.replace(a,b)

archive=PACKS/'121e-Alina.zip'
assert sha(archive.read_bytes())=='c510748a99d415c4d932441893e8ba9739c0bab386999bda611cb9614dd56f6c'
with ZipFile(archive) as z:
    assert json.loads(z.read('manifest.json'))['id']==BASE
    base={k.split('/')[-1][:-4]:z.read(k) for k in z.namelist() if k.endswith('.gd.bin')}
out={NEW:(HERE/'Innovation.gd').read_bytes()}
s=base[NEU].decode().replace('Pilotage 121e','Pilotage 121f')
s=once(s,'var pilote=Pilotage.new()', '''var pilote=Pilotage.new()
var innovation=preload("res://ovni/Innovation121f.gd").new()''')
s=once(s,'commencer121e(numero:int):','commencer121e(numero:int):\n\tinnovation.commencer(numero)')
s=once(s,'return {"direct121e":preuve,','return {"innovation121f":innovation.exporter(),"direct121e":preuve,')
out[NEU]=s.encode()
# Garder les numéros de ligne des corrections déjà validées.
s=base[AUTO].decode()
expr='choix_marche121=neurones120.decider("Déplacement",options)'
assert s.count(expr)==2
s=s.replace(expr,'choix_marche121=marche121f(options)')
s=once(s,'neurones120.programmer(p.s,action,echec)','resultat121f(p,echec)')
s+="""
func marche121f(options:Dictionary)->String:
	var choix:String=neurones120.decider("Déplacement",options)
	if attente120.is_empty() and not neurones120.lecture_seule:
		neurones120.innovation.proposer(savoir.zone,action,choix,options.keys(),neurones120.pilote,blocage>.15,tir_gene121>0.)
	return choix

func resultat121f(p:Dictionary,echec:bool):
	neurones120.programmer(p.s,action,echec)
	if not neurones120.lecture_seule and p.s.zone==savoir.zone:
		neurones120.innovation.apprendre(p.s.zone,action,p.traces,not echec)
"""
out[AUTO]=s.encode()
s=base[LAB].decode().replace('Laboratoire 121e','Laboratoire 121f').replace('Alina 121e •','Alina 121f •')
s=once(s,'"Performances et optimisation"]','"Performances et optimisation","Innovation"]')
s=once(s,'20: panneau116()','20: panneau116()\n\t\t21: page_innovation121f()')
s=once(s,'texte.text=progression()','texte.text=progression()\n\t\t\tbouton(actions,"Innovation",afficher.bind(21),"09685e")')
out[LAB]=(s+(HERE/'atelier.gdpart').read_text()).encode()
for name in ['Revision109.gd','Memoire109.gd']:
    out[name]=once(base[name].decode(),sha(base[AUTO]),sha(out[AUTO])).encode()
menu=base[DIAG].decode().replace("CHRONOS 121e","CHRONOS 121f").replace("CHRONOS   /   121e","CHRONOS   /   121f")
menu=once(menu,'const SCRIPTS70={','const SCRIPTS70={"res://ovni/'+NEW+'":"'+sha(out[NEW])+'",')
for path,data in out.items():
    if path!=NEW: menu = once(menu,sha(base[path]),sha(data))
# Garder le contrôleur quand le joueur a déjà suspendu le combat.
# rendre_pause121e respecte op.frozen, y compris si STOP intervient entre-temps.
menu=once(menu,'and not prive79 and not get_tree().paused and not hud109b',
          'and not prive79 and not hud109b')
menu=once(menu,'not op.finished and not op.frozen and not (is_instance_valid(atelier109)',
          'not op.finished and (op.frozen or not get_tree().paused) and not (is_instance_valid(atelier109)')
out[DIAG]=menu.encode()
diag=sha(out[DIAG])
uid='121f-innovation-'+diag[:12]
copies={LAB:'AtelierSecours109k-121f.dat',DIAG:'Secours109-D121f.dat',AUTO:'Secours109-A121f.dat'}
for path,name in copies.items():
    out[name]=out[path]
for script in ('AtelierSecours109k','RechercheSecours109g','Secours109'):
    path=script+'.gd'
    text=base[path].decode()
    start=text.index('[',text.index('const VERSIONS'))+1
    entry=json.JSONDecoder().raw_decode(text[start:].lstrip())[0]
    assert entry['id']==BASE
    entry.update(id=uid,version='121f',diag=diag)
    if script=='AtelierSecours109k':
        entry.update(sha=sha(out[LAB]),source=copies[LAB])
    elif script=='Secours109':
        entry.update(auto=sha(out[AUTO]))
        text=once(text,'"121c","121d","121e"]','"121c","121d","121e","121f"]')
        for k in (AUTO,DIAG):
            text=once(text,'const SOURCES := {','const SOURCES := {\n  "'+sha(out[k])+'": "'+copies[k]+'",')
    else:
        for i in (2,20,26):
            text=once(text,f'VERSIONS[{i}]',f'VERSIONS[{i+1}]')
        text=once(text,'if version.version in ["121d","121e"]:','if version.version in ["121d","121e","121f"]:')
    out[path]=(text[:start]+'\n  '+json.dumps(entry)+','+text[start:]).encode()

manifest=dict(id=uid,requires=[BASE],title='121f • Alina • Innovation',summary='Ferme puis rouvre le projet sans enregistrer. Menu IA puis Laboratoire et Innovation. Les idées restent consultatives.',entries=[])
archive=PACKS/'121f-Alina.zip'
with ZipFile(archive,'w') as z:
    def write(name,data):
        z.writestr(ZipInfo(name,(2026,1,1,0,0,0)),data,compress_type=ZIP_DEFLATED)
    for k,data in sorted(out.items()):
        path='ovni/'+k
        entry=dict(path=path,op='write',sha256=sha(data))
        if k in base:
            old=sha(base[k])
            entry=dict(path=path,op='legacy',old=old,normalized=old,new=sha(data))
        manifest['entries'].append(entry)
        write('payloads/'+path+'.bin',data)
    write('manifest.json',json.dumps(manifest,ensure_ascii=False).encode())
print(uid,sha(archive.read_bytes()))
