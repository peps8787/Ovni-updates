"""130a · Conserver les réflexions sans fabriquer de carte ni de version."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

archives=Path(__file__).resolve().parents[2]/'correctifs'
base=archives/'130-Libre-Alina.zip'
assert sha256(base.read_bytes()).hexdigest()=='5e52d2afbd554f74e15ac41e5d0264e80d27c7774129e129de43cc8dcf128c87'
with ZipFile(base) as z:
    avant=json.loads(z.read('manifest.json'))
sources={e['path']:e['replacement'] for e in avant['entries'] if e['op']=='anchor'}
entries=[]
def changer(n,anchor,replacement):
    path='atelier128/'+n+'.gd'
    assert sources[path].count(anchor)==1 and replacement not in sources[path]
    entries.append(dict(op='anchor',path=path,anchor=anchor,replacement=replacement))

changer('Galerie','var repli=false','''var repli=false
var reflexion={}''')
changer('Galerie','if ev.type=="creation" and ev.has("plan"):repli=false','''if ev.type=="reflexion":
		reflexion=ev
		index_lecture+=1
		repli=false
	if ev.has("plan"):reflexion={}
	if ev.type=="creation" and ev.has("plan"):repli=false''')
changer('Galerie','''if resultat.has("plan"):
		ev.plan=resultat.plan''','''if resultat.has("plan") and doc.data.actions.is_empty() and (not doc.data.fini or active.fini):
		ev.type="reflexion"
		ev.prochaine=resultat.plan.prochaine
		ev.questions=doc.data.demandes
	elif resultat.has("plan"):
		ev.plan=resultat.plan''')
changer('Galerie','var sortie=Plan128.requete(c,infos,court)','''if reflexion:
		infos.reflexion_sans_action=reflexion.intention.left(160)
		infos.aucune_modification_enregistree=true
	var sortie=Plan128.requete(c,infos,court)''')
changer('Galerie','dernier_systeme=sortie.messages[0].content','''sortie.messages[0].content+="\\nTon projet est autonome, sans instruction à attendre. Invente les noms et identifiants. Pour construire, rends des commandes concrètes. Sans action, seule ta réflexion sera archivée."
	dernier_systeme=sortie.messages[0].content''')
changer('Vue','super.actualiser_etat()','''super.actualiser_etat()
	if g.reflexion and not g.erreur and not g.pause and (service.etat.begins_with("Nouvelle version") or service.etat.begins_with("Enregistré") or service.etat.begins_with("Copie rendue")):
		etat.text="Réflexion sans modification • "+g.reflexion.intention.left(110)''')
changer('Vue','var p=carte.p','''var p=carte.p
	if onglet==1 and g.reflexion:
		texte(pouvoirs,"Réflexion sans modification • "+g.reflexion.intention,17,"90ebd1")
		for question in g.reflexion.questions:texte(pouvoirs,question)''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130a-journal-'+key,requires=[avant['id']],title='130a • Réflexions et véritables créations',
              summary='Une réponse sans action reste au journal. La galerie conserve ses versions.',entries=entries)
out=archives/'130a-Journal-Alina.zip'
with ZipFile(out,'w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
print(manifest['id'],sha256(out.read_bytes()).hexdigest())
