from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130a-Journal-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def modifier(anchor,replacement):
    entries.append(dict(op='anchor',path='atelier128/Extension.gd',anchor=anchor,replacement=replacement))

modifier('layer=125','layer=132')
modifier('s.g=g','s.layer=layer-1\n\ts.g=g')
modifier('suite=.1\n\tif not s.autorise():','''suite=.1
	if is_instance_valid(s.diag) and s.diag is CanvasLayer:
		if s.layer<=s.diag.layer:
			s.layer=s.diag.layer+1
			layer=s.layer+1
		var nouvelles=s.diag.get("bouton114")
		if is_instance_valid(nouvelles):
			var titre=nouvelles.get_parent().get_child(0)
			if titre is Label and titre.text.begins_with("CHRONOS") and titre.text!="CHRONOS   /   130b":
				titre.text="CHRONOS   /   130b"
	if not s.autorise():''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130b-menu-'+key,requires=[base],title='130b • Panneaux Alina et CHRONOS',
 summary='La galerie et la bibliothèque 3D passent devant CHRONOS. Fermer puis rouvrir le projet après installation.',entries=entries)
with ZipFile(archives/'130b-Menu-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
