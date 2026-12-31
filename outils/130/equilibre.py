from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130h-Mobile-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''titre.text!="CHRONOS   /   130h":
				titre.text="CHRONOS   /   130h"''','''titre.text!="CHRONOS   /   130i":
				titre.text="CHRONOS   /   130i"''')
ray='atelier128/Rayon'
edit(ray,'ui.bouton(barre,"Termux léger • Copier",copier130h)','''ui.bouton(barre,"Copier 1,5B",copier130i,true)
	ui.bouton(barre,"Copier 0,5B",copier130h)''')
digest=sha256((archives.parent/'docs/alina130i.sh').read_bytes()).hexdigest()
cmd="""cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && curl -fsSL https://raw.githubusercontent.com/peps8787/Ovni-updates/20ed03415fd9911c790a6a5ca4e7fe62a86eab80/docs/alina130i.sh -o alina130i.sh.part && echo '"""+digest+"""  alina130i.sh.part' | sha256sum -c - && mv alina130i.sh.part alina130i.sh && bash alina130i.sh"""
edit(ray,'func copier130h():','''func copier130i():
	if not visible or not service.autorise() or not service.diag.verifier68():return
	DisplayServer.clipboard_set('''+json.dumps(cmd)+''')
	info.text="Commande 1,5B copiée • Arrête l’ancien relais (Ctrl+C), puis colle dans Termux. Téléchargement de 1,12 Go. Garde ton code."

func copier130h():''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130i-equilibre-'+key,requires=[base],title='130i • Alina 1,5B et secours 0,5B',
 summary='Bibliothèque 3D • Copier 1,5B puis coller dans Termux après arrêt de l’ancien relais. Modèle local de 1,12 Go.',entries=entries)
with ZipFile(archives/'130i-Equilibre-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
