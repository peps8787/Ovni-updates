from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130c-Termux-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''titre.text!="CHRONOS   /   130c":
				titre.text="CHRONOS   /   130c"''','''titre.text!="CHRONOS   /   130d":
				titre.text="CHRONOS   /   130d"''')
edit(gal,'func recevoir(brut,now,contexte={}):',r'''# Métadonnées souples, commandes toujours contrôlées par Plan128.
func normaliser130d(r):
	if not r is Dictionary or not r.has("actions"):return
	var actions=r.actions
	if actions is String:actions=Array(actions.split("\n",false))
	if not actions is Array:return
	var lignes=[]
	for ligne in actions:
		if not ligne is String:return
		if ligne.strip_edges().is_empty():continue
		var champs=ligne.split("|")
		for i in champs.size():champs[i]=champs[i].strip_edges()
		lignes.append("|".join(champs))
	r.actions=lignes
	var note=r.get("note")
	if not note is String:note=""
	note=note.replace("\n"," ").replace("\r"," ").strip_edges().left(640)
	r.note=note if note else ("Étape sans note" if lignes else "Réflexion sans note")
	var questions=r.get("demandes")
	if questions is String:questions=[questions]
	r.demandes=[]
	if questions is Array:
		for q in questions:
			if q is String:
				q=q.replace("\n"," ").replace("\r"," ").strip_edges().left(400)
				if q:r.demandes.append(q)
	var attente=r.get("attendre")
	if attente is String:attente=attente.strip_edges().to_float()
	r.attendre=clampi(int(attente),60,315360000) if (attente is float or attente is int) and is_finite(attente) and attente>=0 and attente<=315360000 else 60
	if not active.version:r.attendre=mini(120,r.attendre)
	r.fini=str(r.get("fini",false)).strip_edges().to_lower() in ["true","1","oui"]

func recevoir(brut,now,contexte={}):''')
edit(gal,'var resultat=construire(doc.data,now) if doc.parse(brut)==OK else','''var lisible=doc.parse(brut)==OK
	if lisible:normaliser130d(doc.data)
	var resultat=construire(doc.data,now) if lisible else''')
edit(gal,'if resultat.has("avant"):ev.avant=resultat.avant','''if lisible and doc.data is Dictionary and doc.data.get("actions") is Array and doc.data.actions and doc.data.get("fini") and resultat.has("erreur"):
		# Une mission incomplète peut rester un brouillon si toutes les actions sont valides.
		doc.data.fini=false
		var brouillon=construire(doc.data,now)
		if brouillon.has("plan"):
			ev.fin_reportee=resultat.erreur
			resultat=brouillon
	if resultat.has("avant"):ev.avant=resultat.avant''')
edit(gal,'ev.prochaine=now+120','ev.prochaine=now+60')
edit(gal,'sortie.messages[0].content=Plan128.Libre.PREMIER','''sortie.messages[0].content=Plan128.Libre.PREMIER+" Commence maintenant une carte visitable. Choisis un nom, une entrée depart|x|y et un décor. Donne une note courte non vide, demandes [], attendre 60, fini false. Dans actions, écris les commandes avec des valeurs concrètes."''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130d-cartes-'+key,requires=[base],title='130d • Création autonome des cartes',
 summary='Tolérance aux erreurs de format, sauvegarde des brouillons valides et reprise automatique.',entries=entries)
with ZipFile(archives/'130d-Cartes-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
