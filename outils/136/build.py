"""Depuis la racine, python outils/136/build.py [copie du jeu 135 pour test]."""
import json, hashlib, sys
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

entries=[]
sources={}
for f in sorted(Path('correctifs').glob('1[23]*zip')):
    if not '127' <= f.name[:3] <= '135': continue
    with ZipFile(f) as z:
        m=json.loads(z.read('manifest.json'))
        for e in m['entries']:
            p=e['path']
            if p not in ('auto134/Ecole.gd','auto134/Labo.gd','auto134/Programme.gd','examen127/Examen.gd','atelier128/Extension.gd'):continue
            if e['op']=='anchor':
                assert sources[p].count(e['anchor'])==1
                sources[p]=sources[p].replace(e['anchor'],e['replacement'])
            else:sources[p]=z.read('payloads/'+p+'.bin').decode()
assert m['id'].startswith('135-')
def patch(a,b):
    assert sources[p].count(a)==1 and b not in sources[p],a
    sources[p]=sources[p].replace(a,b)
    entries.append(dict(op='anchor',path=p,anchor=a,replacement=b))
def block(a,end,b):
    i=sources[p].index(a)
    patch(sources[p][i:sources[p].index(end,i)],b)

p='auto134/Ecole.gd'
patch('var nom=P.NOMS[suivant%3]', 'var nom=eleve136(suivant)')
patch('func demande():','''const MISSION136=["Ahsoka","Ahsoka","B2","Ahsoka","Ahsoka","212"]

func eleve136(index):
	return MISSION136[index%MISSION136.size()]

func demande():''')
patch('prochaine_idee=maintenant+120.', 'prochaine_idee=maintenant+30.')
patch('chercher(P.NOMS[(tour-1)%3])','chercher(eleve136(tour-1))')
patch('maintenant+(30. if programmes.size()==3','maintenant+(10. if programmes.size()==3')
patch('corps.avancer(self,Time.get_date_string_from_system())','corps.avancer(self,Time.get_datetime_string_from_system().left(16))')
patch('Alina • essais automatiques • ','Mission 1 • Ahsoka 4/6 • B2 et 212 • ')
patch('maintenant+=dt','''# Laisser finir les tickets reçus avant la mise à jour.
	var ancien=s.a.duo117
	if is_instance_valid(ancien) and ancien.initialise and ancien.carnet.etat.ticket=="" and not is_instance_valid(ancien.requete):
		ancien.delai=maxf(3.,ancien.delai)
	maintenant+=dt''')
p='auto134/Labo.gd'
patch('une par jour actif, hors combat','une par minute active hors combat au maximum')
p='auto134/Programme.gd'
patch('Corrige selon les essais.', 'Travaille uniquement sur compagnon134. Compare les résultats du temple et du dernier essai au programme actuel. Adapte les priorités et les mouvements aux difficultés observées.')
p='examen127/Examen.gd'
patch('elif not commande130k and not vue.visible and diag.has_method("entre_parties109b") and not diag.entre_parties109b():','elif not a.hors_combat.call():')
block('\tif now<g.prochaine and not forcer130:', '\tif occupe():','''	var ecole136=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
	if not is_instance_valid(ecole136) or not ecole136.pret():
		etat="Mission 1 • école des compagnons • cartes suspendues"
		return
''')
patch('commande130k=demande130','commande130k=false # priorité école')
block('\t\t\tetat="Alina travaille sur sa carte"','\t\t\tcontexte=JSON.parse_string','''			var formation=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
			if not is_instance_valid(formation) or not formation.pret():
				annuler()
				return
			var charge=formation.demande()
			etat=formation.etat
			demande130=false
''')
p='atelier128/Extension.gd'
block('\tif not g.erreur and not chaud and (g.bib.depot','\tif is_instance_valid(s.acces):','''	# Conserver les imports explicites et suspendre les expériences de carte.
	if not g.erreur and not chaud and g.bib.depot and s.diag.verifier68():
		g.bib.avancer(g)
	rayon.actualiser(chaud)
''')
a='titre.text!="CHRONOS   /   135":\n\t\t\t\ttitre.text="CHRONOS   /   135"'
patch(a,a.replace('135','136'))
key=hashlib.sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='136-mission-'+key,requires=[m['id']],entries=entries,title='136 • Mission 1 d’Alina',summary='Ahsoka prioritaire, B2 et 212 en rotation. Cartes suspendues. Rouvre Godot puis Mes compagnons → Ahsoka • Auto.')
with ZipFile('correctifs/136-Mission-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
if len(sys.argv)>1:
    for name,data in sources.items():(Path(sys.argv[1])/name).write_text(data)
