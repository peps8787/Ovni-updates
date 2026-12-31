from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130d-Cartes-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''titre.text!="CHRONOS   /   130d":
				titre.text="CHRONOS   /   130d"''','''titre.text!="CHRONOS   /   130e":
				titre.text="CHRONOS   /   130e"''')
edit(exam,'func echec(texte):','''var echecs18771=0
var reprise18771=0
var motif18771=""

func reporter18771(motif):
	annuler()
	echecs18771=mini(echecs18771+1,5)
	var secondes=[3,8,15,30,60][echecs18771-1]
	reprise18771=Time.get_ticks_msec()+secondes*1000
	motif18771="Relais 18771 • "+motif
	etat=motif18771+" • reprise dans %d s"%secondes

func echec(texte):''')
edit(exam,'if now<prochain:return','''if reprise18771>Time.get_ticks_msec():
		etat=motif18771+" • reprise dans %d s"%ceili((reprise18771-Time.get_ticks_msec())/1000.0)
		return
	if now<prochain:return''')
edit(exam,'elif what==NOTIFICATION_APPLICATION_RESUMED:suspendu=false','''elif what==NOTIFICATION_APPLICATION_RESUMED:
		suspendu=false
		if reprise18771:reprise18771=Time.get_ticks_msec()+1000''')
edit(exam,'req.timeout=15 if phase==0 else 30','''# Le relais séquentiel attend le corps HTTP même si le rendu ralentit.
	if phase==0 and req is HTTPRequest:
		req.use_threads=true
	req.timeout=15 if phase==0 else 30''')
edit(exam,'if erreur!=OK:echec("Termux indisponible")','''if erreur!=OK:
		if phase==0:reporter18771("envoi impossible")
		else:echec("Termux indisponible")''')
edit(exam,'echec("Termux • connexion "+service130+" • "+cause130)','''if phase==0 and (http==0 or http in [408,429,502,503,504]):
			reporter18771(cause130)
		else:echec("Termux • connexion "+service130+" • "+cause130)''')
edit(exam,'		lancer(1)\n		return','''		echecs18771=0
		reprise18771=0
		lancer(1)
		return''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130e-relais-'+key,requires=[base],title='130e • Reconnexion du relais des cartes',
 summary='Reprise progressive du relais 18771 et vérification indépendante du rendu.',entries=entries)
with ZipFile(archives/'130e-Relais-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
