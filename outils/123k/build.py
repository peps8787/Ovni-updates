"""Depuis la racine du dépôt. Argument facultatif : dossier de validation 123i."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo
import json, sys

entries = []
sources = {}
def patch(file, old, new):
    path = file + '.gd'
    if len(sys.argv)>1:
        s = sources.get(path, (Path(sys.argv[1])/path).read_text())
        assert s.count(old)==1 and new not in s, (path, old)
        sources[path] = s.replace(old,new)
    entries.append(dict(op='anchor',path=path,anchor=old,replacement=new))

op='origine119/play/Operation'
patch(op,'func securise121k()->bool:', '''func fin_hangar123k()->bool:
	return original123i and entered and (not game.challenge or gagne123g) and zone121k(game.walker.position)

func securise121k()->bool:
	if original123i:
		if finished or frozen or game.pro_hp<=0. or not fin_hangar123k():return false
		var etat:=defense121k()
		return etat.pret and etat.reste==0''')
patch(op,'elif not frozen and game.pro_hp>0.:\n		duel121l=', '''elif original123i:
		if securise121k():
			objective="Hangar sécurisé • Mission accomplie"
			end(true)
	elif not frozen and game.pro_hp>0.:
		duel121l=''')
patch(op,'\n		duel121l.finir(true)','\n		if is_instance_valid(duel121l):duel121l.finir(true)')
patch(op,'if garnison.size()<12:return bilan','if garnison.size()<(24 if original123i else 12):return bilan')
siege='origine119/temple93/Siege'
patch(siege,'deploy("Hangar",Vector3(30,5.75,-26),12)','deploy("Hangar",Vector3(30,5.75,-26),24 if op.original123i else 12)')
patch(siege,'deploy("Hall",Vector3(0,0,11),12)','deploy("Hall",Vector3(0,0,11),20 if op.original123i else 12)')
ai='ovni/Autonomie107'
patch(ai,'func choisir():','''var recul123k:=0.
var riposte123k:=0.

func engagement123k(offres:Dictionary,dt:float):
	riposte123k=maxf(0.,riposte123k-dt)
	if offres.has("repli") and not offres.has("garde") and not epuisee and autonomie in ["Libre","Menaces"] and not epargne:
		offres.garde=0
	if not offres.has("garde"):
		recul123k=0.
		return
	if action=="repli":recul123k+=dt
	else:recul123k=0.
	if recul123k>=1.2:
		riposte123k=3.
		recul123k=0.
	if vie<=22. and riposte123k<=0. and offres.has("repli"):
		offres.erase("garde")
		return
	if vie>40. or riposte123k>0.:offres.erase("repli")
	if autonomie in ["Libre","Menaces"] and not epargne and (vie>40. or riposte123k>0.) and tir_gene121<=0.:
		offres.erase("trajet")
		offres.assaut=12
		if riposte123k>0. or not danger or autonomie=="Menaces":offres.erase("garde")

func choisir():''')
patch(ai,'action=choisir120(offres,nombre)','engagement123k(offres,temps)\n	action=choisir120(offres,nombre)')
patch(ai,'if autonomie!="Défendre" and not options.has("repli"):', 'if vie<=40. and riposte123k<=0. and autonomie!="Défendre" and not options.has("repli"):')
patch(ai,'if tir_gene121>0.:options.trajet+=.22','if tir_gene121>0. and options.has("trajet"):options.trajet+=.22')
cmd='origine119/characters/Commandement'
patch(cmd,'reserve_queue=reserve_manifest()', 'reserve_queue=temple_manifest188() if game.manual and game.manual.original123i else reserve_manifest()')
patch(cmd,'msg="Temple · 30 réservistes descendent !"','msg="Temple · 40 réservistes !" if reserve_queue.size()==40 else "Temple · 30 réservistes descendent !"')
battle='origine119/ztt/Battle53'
patch(battle,'u.set_meta("vague121k",1+floori(charge/10.))','u.set_meta("vague121k",1 if op.original123i else 1+floori(charge/10.))')
patch(battle,'if batch_size>=8:', 'if batch_size>=(40 if op.original123i and charge_clock>=0. and charge<40 else 8):')
patch('origine119/Parvis','for j in 12: cargo.append("heavy" if j%6==0 else "elite" if j%5==0 else "soldat")','for j in (26 if manual and manual.original123i else 12): cargo.append("heavy" if j%6==0 else "elite" if j%5==0 else "soldat")')
vol='embarquement123i/Vol'
patch(vol,'PONT.monter(coque)','''PONT.monter(coque)
	# Le pont physique et les accès jetpack conservent leurs coordonnées.
	var forme=coque.get_child(0)
	if forme is MeshInstance3D:
		var taille:Vector3=forme.get_aabb().size*coque.scale
		if taille.x>0. and taille.y>0. and taille.z>0.:
			forme.scale=Vector3(17.,6.1,17.4)/taille''')
patch(vol,'var but:Vector3=v.world.actions.command_ai.constrain(v.landing+ecart)','''if effectif>16:ecart=Vector3((i%6-2.5)*2.,0.,(floorf(i/6.)-2.)*2.)
		var but:Vector3=v.world.actions.command_ai.constrain(v.landing+ecart)''')
patch(vol,'p.place123i=Vector3(x*cote,0.,z)','''if effectif>16:
			# Deux blocs de 3 x 5 avec une allée centrale.
			x=[1.49,-1.49,1.04,-1.04,.59,-.59][i%6]
			z=[0.,-.5,.5,-1.,1.][floori(i/6.)]
		p.place123i=Vector3(x*cote,0.,z)''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='123k-temple-'+key,title='123k • Alina et renforts du Temple',summary='TEST 188 original • 30 soldats par premier transport, 40 au Temple, victoire au hangar. Ferme et rouvre le projet.',requires=['123i-embarquement-419edddc59bc'],entries=entries)
with ZipFile('correctifs/123k-Temple.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
print(manifest['id'])
