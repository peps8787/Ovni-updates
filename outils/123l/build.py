"""Depuis la racine du dépôt. Inverser uniquement les changements des transports."""
import json
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo

vol = 'embarquement123i/Vol.gd'
parvis = 'origine119/Parvis.gd'
with ZipFile('correctifs/123i-Embarquement.zip') as z:
    source = z.read('payloads/'+vol+'.bin').decode()
entries = []
for name in ['Temple','Reprise']:
    with ZipFile('correctifs/123k-'+name+'.zip') as z:
        patch = json.loads(z.read('manifest.json'))
    inverse = []
    for e in patch['entries']:
        if e['path'] not in (vol,parvis):
            continue
        old, new = e['anchor'], e['replacement']
        if e['path']==vol:
            # Mise facile saute une opération si la cible figure déjà dans le script.
            # Inclure les deux lignes voisines pour distinguer ajout et absence.
            before, after = source.split(old)
            left = before.rstrip('\t').splitlines(keepends=True)[-1] + before[len(before.rstrip('\t')):]
            right = ''.join(after.splitlines(keepends=True)[:2])
            old,new = left+old+right,left+new+right
        assert old not in new
        inverse.append(dict(op='anchor',path=e['path'],anchor=new,replacement=old))
    assert len(inverse)==4 and (not entries or entries==inverse)
    entries=inverse

key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='123l-retour-'+key,requires=[patch['id']],entries=entries,
    title='123L • Retour des canonnières 123i',
    summary='TEST 188 • Taille et placement d’origine, 16 soldats par premier transport. Ferme et rouvre le projet.')
with ZipFile('correctifs/123l-Canonnieres.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
print(manifest['id'])
