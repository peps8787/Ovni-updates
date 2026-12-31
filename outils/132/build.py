"""Construit le module autonome sur 131, sans jeu ni journaux personnels."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json

here=Path(__file__).resolve().parent
repo=here.parents[1]
patches=repo/'correctifs'
prev=patches/'131-Studio-Alina.zip'
assert sha256(prev.read_bytes()).hexdigest()=='ca5431d3a363485d4c1f4be2c80b71d7d020adeecccfb48a19e58006f94f9dd9'
with ZipFile(prev) as z:dep=json.loads(z.read('manifest.json'))['id']
files={p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'tactique132').glob('*.gd'))}
entries=[dict(op='write',path=n,sha256=sha256(b).hexdigest()) for n,b in files.items()]
def patch(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path,anchor=anchor,replacement=replacement))

ref='atelier131/Reactions.gd'
studio='atelier131/Studio.gd'
vue='atelier128/Vue.gd'
patch(ref,'var travail\nvar ticket=[]','''const Lecons132=preload("res://tactique132/Lecons.gd")
const Pilote132=preload("res://tactique132/Pilote.gd")
var travail
var ticket=[]''')
patch(ref,'if h.conflit:return []','''if h.conflit:return {"conflit":true}
	var lecons=Lecons132.new()
	lecons.analyser(h)''')
patch(ref,'lots.reverse()\n\treturn lots\n\nfunc appliquer(a,lots):','''lots.reverse()
	return {"lots":lots,"lecons":lecons}

func appliquer(a,dossier):
	if dossier.get("conflit"):
		nombre=int(a.memoire.d.nombre)
		horodatage=FileAccess.get_modified_time(Hist.RACINE)
		if a.neurones120.pilote is Pilote132:a.neurones120.pilote.acquis=Lecons132.new()
		return
	var lots=dossier.lots''')
patch(ref,'resultats.exemples=n.experience.exemples','''resultats.exemples=n.experience.exemples
	if not n.pilote is Pilote132:Pilote132.new().installer(n,get_parent().s if get_parent() else null)
	n.pilote.charger(n,dossier.lecons)''')
patch(ref,'if ticket==cle and lots is Array and s.diag.verifier68():appliquer(a,lots)','if ticket==cle and lots is Dictionary and s.diag.verifier68():appliquer(a,lots)')
patch(ref,'''or s.g.pause or not s.g.studio131.actif:return
	var a=s.a
	if not a.get("neurones120") or not a.hors_combat.call() or a.actif or a.surchauffe():return''','''or s.g.pause or not (s.g.studio131.tactique or s.g.studio131.actif):return
	var a=s.a
	if not a.get("neurones120") or a.memoire.recuperation or a.neurones120.lecture_seule:return
	if not a.neurones120.pilote is Pilote132:
		if not s.diag.verifier68():return
		Pilote132.new().installer(a.neurones120,s)
		nombre=-1
	s.g.studio131.mesures132=a.neurones120.pilote.rapport()
	if not a.hors_combat.call() or a.actif or a.surchauffe():return''')
patch(ref,'s.g.studio131.combat=resultats.duplicate()','''s.g.studio131.combat=resultats.duplicate()
	s.g.studio131.mesures132=a.neurones120.pilote.rapport()''')
patch(studio,'var imports=0','''var imports=0
var tactique=true
var mesures132={}''')
patch(studio,'func relire(ev):','''func relire(ev):
	if ev.type=="option132":
		tactique=ev.actif
		return''')
patch(vue,'func changer131():','''func changer132():
	if partie or immersion or not service.autorise() or not service.diag.verifier68():return
	if g.noter({"type":"option132","actif":not g.studio131.tactique}):rafraichir()

func changer131():''')
patch(vue,'pouvoirs.move_child(section131,0)','''pouvoirs.move_child(section131,0)
		bouton(section131,"Tactique adaptative • "+("ON" if studio.tactique else "OFF"),changer132,true)
		var b=studio.mesures132
		if b:
			texte(section131,"Combat • %d bilans relus • %d combats avec impact en début d’assaut"%[b.bilans,b.combats_avec_impact],17,"85ebd5")
			texte(section131,"%d changements sur %d arbitrages • %d succès et %d échecs confirmés"%[b.changements,b.arbitrages,b.succes,b.echecs],17)
			var v=b.dernier_changement
			if v:texte(section131,"Dernier changement • %s → %s • %s • %d combats similaires"%[v.avant,v.apres,v.situation.get_slice("/",0),v.combats_similaires],17,"ffcf7e")''')
patch('atelier128/Galerie.gd','doc.format="Examen-Alina-131"','''doc.tactique132={"actif":studio131.tactique,"mesures":studio131.mesures132}
	doc.format="Examen-Alina-132"''')
titre='''titre.text!="CHRONOS   /   131":
				titre.text="CHRONOS   /   131"'''
patch('atelier128/Extension.gd',titre,titre.replace("131","132"))
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='132-tactique-'+key,title='132 • Tactique adaptative',
 summary='Alina relit les bilans et adapte garde et assaut aux résultats confirmés. Rouvre Godot.',
 requires=[dep],entries=entries)
patchfile=patches/'132-Tactique-Alina.zip'
with ZipFile(patchfile,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    for n,b in files.items():archive.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
with ZipFile(patchfile) as archive:assert not archive.testzip()
print(manifest['id'],sha256(patchfile.read_bytes()).hexdigest())
