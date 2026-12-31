from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130f-Compat-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))
entries=[]
for i,e in enumerate(base['entries']):
    old,new=e['replacement'],e['anchor']
    if i==0:
        new=old.replace('130f','130g')
    if i==1:
        prefix='vue.ouvrir()\n\n'
        old,new=prefix+old,prefix+new
    entries.append(dict(op='anchor',path=e['path'],anchor=old,replacement=new))
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130g-reprise-'+key,requires=[base['id']],title='130g • Rétablissement du fonctionnement 130e',
 summary='Retrait des changements réseau de la 130f. Fermer puis rouvrir le projet sans enregistrer les anciens scripts.',entries=entries)
with ZipFile(archives/'130g-Reprise-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
