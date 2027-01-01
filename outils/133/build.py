from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json,sys
here=Path(__file__).resolve().parent
repo=here.parents[1]
files={p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'ahsoka133').iterdir()) if p.suffix in ('.gd','.dat')}
if 'ahsoka133/Ahsoka.dat' not in files:
    with ZipFile(repo/'correctifs/133-Ahsoka.zip') as archive:
        files['ahsoka133/Ahsoka.dat']=archive.read('payloads/ahsoka133/Ahsoka.dat.bin')
    files=dict(sorted(files.items()))
entries=[dict(op='write',path=n,sha256=sha256(b).hexdigest()) for n,b in files.items()]
def patch(path,a,b):
    entries.append(dict(op='anchor',path=path,anchor=a,replacement=b))
def pilote(a,b):patch('tactique132/Pilote.gd',a,b)
with ZipFile(repo/'correctifs/132a-Memoire-Tactique.zip') as archive:
    dep=json.loads(archive.read("manifest.json"))["id"]
ext='atelier128/Extension.gd'
title='titre.text!="CHRONOS   /   132a":\n\t\t\t\ttitre.text="CHRONOS   /   132a"'
patch(ext,title,title.replace('132a','133'))
patch(ext,'brancher.call_deferred()','add_child(preload("res://ahsoka133/Service.gd").new())\n\tbrancher.call_deferred()')
pilote('var autorisation=false','var autorisation=false\n'+(here/'Guide.gdpart').read_text())
pilote('n.pilote=self','reprendre133(n)\n\tn.pilote=self')
pilote('super.percevoir(reseau,s,distance,danger,degats)','''super.percevoir(reseau,s,distance,danger,degats)
	soutien133=0
	cible133=0
	if lien and permis():
		var u=lien.get_ref().diag.corps70.menace
		if is_instance_valid(u):cible133=u.get_instance_id()''')
pilote('if premier not in Lecons.ACTIONS:return super.choisir(domaine,options)','''soutien133=soutien_possible133()
	if premier not in Lecons.ACTIONS and (premier!="repli" or not soutien133):return super.choisir(domaine,options)''')
pilote('ajustes[alternative]+=absf(avantage)','''if premier in Lecons.ACTIONS:ajustes[alternative]+=absf(avantage)
	if soutien133:
		var bonus=clampf(1.10+1.25*lecons133.get(situation,0.),0.,2.2)
		ajustes.assaut+=bonus''')
pilote('analyses+=1','''if soutien133 and choix_actuel=="assaut":
		donnees133.assauts+=1
		if premier=="repli":donnees133.replis_evites+=1
	analyses+=1''')
pilote('jetons.append([valeur,situation,combat])','jetons.append([valeur,situation,combat,soutien133 if k=="assaut" else 0])')
pilote('var k=preuve[1]','var k=preuve[1]\n\t\tretour133(preuve,succes)')
pilote('var stats=acquis.bilan()','var stats=acquis.bilan()\n\tstats.ahsoka=donnees133.duplicate(true)\n\tstats.ahsoka.contextes=lecons133.duplicate()')
patch('atelier128/Vue.gd','var v=b.dernier_changement','''var duo=b.get("ahsoka",{})
			if duo:
				texte(section131,"Ahsoka • %d frappes et %d parades observées"%[duo.frappes,duo.parades],17,"85ebd5")
				texte(section131,"Alina • %d choix d’assaut avec appui, dont %d replis évités • %d réussites et %d échecs confirmés"%[duo.assauts,duo.replis_evites,duo.succes,duo.echecs],17)
			var v=b.dernier_changement''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='133-ahsoka-'+key,title='133 • Ahsoka et Alina',summary='Ahsoka accompagne Alina en Libre et Menaces. Rouvre Godot.',requires=[dep],entries=entries)
dest=Path(sys.argv[1])
with ZipFile(dest,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    for n,b in files.items():archive.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
print(manifest['id'],dep)
if dest.parent.resolve()==(repo/'correctifs').resolve():sys.exit()
with ZipFile(dest.parent/'Ovni-Ahsoka.zip','w') as archive:
    for name in ['Installer.gd','Installer.tscn']:
        archive.writestr(ZipInfo('Installer-Ahsoka/'+name),(here/name).read_bytes())
    archive.writestr(ZipInfo('Installer-Ahsoka/Ahsoka.pak'),dest.read_bytes())
