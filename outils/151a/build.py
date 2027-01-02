"""Création hors lecture, à partir des deux scripts distribués."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

packs = Path(__file__).resolve().parents[2]/"correctifs"
with ZipFile(packs/"151-Flotte-Iska.zip") as z:
    parent=json.loads(z.read("manifest.json"))["id"]


def plage(s):
    def changer(a,b):
        nonlocal s
        assert s.count(a)==1,a
        s=s.replace(a,b)
    # Conserver le plan validé tant que le nouveau candidat n'a pas passé le banc.
    changer("edition148=chiffres148(plan147)",'''edition148=[]
	depart151a=chiffres148(plan147)
	afficher148({})
	note148.text="Création d’un nouveau plan…"
	lecture150.hide()''')
    changer('var edition148=[]','var edition148=[]\nvar depart151a=[]')
    changer("if edition148==precedent or", "if edition148==depart151a or edition148==precedent or")
    changer("if ticket:stop147(\"Test du projet validé\")","if ticket or bataille:return")
    changer("if bataille or not interface.visible","if ticket or bataille or not interface.visible")
    changer('if ticket:stop147("Mission originale")','')
    changer('func actualiser147():','''func actualiser147():
	essai.disabled=not ticket.is_empty() or plan147.is_empty()
	jouer.disabled=not ticket.is_empty()''')
    changer('\n		essai.disabled=false\n','\n')
    changer('	afficher148(p)\n	ouvrir148()', '	info.text="Vérification du nouveau plan…"')
    changer('	animer148()\n	info.text="Banc 3D • %d s / 90 • vague %d • %d pertes • %d règles déclenchées"%[int(simulation.horloge),simulation.numero,simulation.pertes,simulation.declenchees.size()]',
            '''	simulation.salves.clear()
	info.text="Création • vérification %d %%"%int(simulation.tick/9.)''')
    changer('	afficher148(plan147)\n	if local150:', '	if local150:')
    changer('	fermer148()\n','')
    s=s[:s.index('# Pendant le banc, projeter')]+s[s.index('# Export manuel uniquement'):]
    changer('if bataille:\n		bataille.avancer(dt)','if ticket:return\n	if bataille:\n		bataille.avancer(dt)')
    changer('var plan=Direction150.composer(self,dernier150)', '''var plan=Direction150.composer(self,dernier150)
	plan.nom+=" "+["Azur","Corail","Jade","Ambre","Opale","Sable","Brume","Écume"][dernier150%8]''')
    return s.replace("ATELIER  150","ATELIER  151a")


def observateur(s):
    debut=s.index('	if monde.simulation:')
    fin=s.index('	for i in a.lourds.size():',debut)
    repos=s[debut:fin].split('	else:\n')[1]
    return s[:debut]+''.join(l[1:] for l in repos.splitlines(True))+s[fin:]


entries=[]
files={}
for nom,archive,adapter in [('Plage','150-Iska-Navette',plage),('Observateur','149-Iska-Escouade',observateur)]:
    path='iska/'+nom+'.gd'
    fichier='payloads/'+path+'.bin'
    with ZipFile(packs/(archive+'.zip')) as z:
        data=z.read(fichier)
    old=sha256(data).hexdigest()
    files[fichier]=adapter(data.decode()).encode()
    entries.append(dict(path=path,op='legacy',old=old,normalized=old,new=sha256(files[fichier]).hexdigest()))
m=dict(id='151a-creation-'+entries[0]['new'][:12],requires=[parent],entries=entries,
       title='151a • Nouvelle création Iska',summary='Création génère un plan. Test 3D lance la partie.')
files['manifest.json']=json.dumps(m,ensure_ascii=False).encode()
with ZipFile(packs/'151a-Creation-Iska.zip','w') as z:
    for nom,data in files.items():
        z.writestr(ZipInfo(nom),data,compress_type=ZIP_DEFLATED)
