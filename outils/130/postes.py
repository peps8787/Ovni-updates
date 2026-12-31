from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130i-Equilibre-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''titre.text!="CHRONOS   /   130i":
				titre.text="CHRONOS   /   130i"''','''titre.text!="CHRONOS   /   130j":
				titre.text="CHRONOS   /   130j"''')
edit(ext,'\tlayer=132\n\tbrancher.call_deferred()', '''	layer=132
	add_child(preload("res://atelier128/Postes130j.gd").new())
	brancher.call_deferred()''')
n='atelier128/Postes130j.gd'
b=Path(__file__).with_name('Postes130j.gd').read_bytes()
entries.append(dict(op='write',path=n,sha256=sha256(b).hexdigest()))
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130j-postes-'+key,requires=[base],title='130j • Les cinq soldats d’Alina',
 summary='Alina prépare et teste les cinq programmes de formation. Programmation affiche les consignes du dernier combat. Les brouillons et retraits sont respectés.',entries=entries)
with ZipFile(archives/'130j-Postes-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    z.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
