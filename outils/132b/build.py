"""Depuis le dépôt, python3 outils/132b/build.py [Scout.dat]."""
from pathlib import Path
import hashlib,sys,json,zipfile

HERE=Path(__file__).parent
OUTPUT=HERE.parents[1]/'correctifs'/'132b-Navettes.zip'
entries=json.loads((HERE/'modifications.json').read_text(encoding="utf-8"))
files={}
for name in ['Renfort.gd','Propulsion.gd','Scout.gd','Scout.dat','Credits.txt']:
    path='vol132b/'+name
    payload='payloads/'+path+'.bin'
    if name=='Scout.dat' and len(sys.argv)==1:
        with zipfile.ZipFile(OUTPUT) as z:
            source=z.read(payload)
    else:
        source=(Path(sys.argv[1]) if name=='Scout.dat' else HERE/name).read_bytes()
    if name=='Scout.dat':
        assert hashlib.sha256(source).hexdigest()=='b0d3edc1c92af1894725f45c3bef21691a7ffeb206f4a92f95616244e50dfb60'
    files[payload]=source
    entries.append(dict(op='write',path=path,sha256=hashlib.sha256(source).hexdigest()))

identifier="132b-navettes-"+hashlib.sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id=identifier,requires=['132a-reprise-7d1e67df6347','130l-fond-994b1f804833'],
              title='132b • Navettes, renforts jetpack et tenue de G2',
              summary='Ferme puis rouvre Godot. Vise une navette avec Jetpack. Premier Appel Rex sur le parvis • quatre alliés en renfort. Tenue de G2 par thomas_125, CC BY 4.0.',
              entries=entries)
files['manifest.json']=json.dumps(manifest,ensure_ascii=False,indent=2).encode()
with zipfile.ZipFile(OUTPUT,'w') as z:
    for name,payload in files.items():
        z.writestr(zipfile.ZipInfo(name,(2027,1,1,0,0,0)),payload,compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)
with zipfile.ZipFile(OUTPUT) as z:
    assert z.testzip() is None and set(z.namelist())==set(files)
print(identifier,OUTPUT.stat().st_size,hashlib.sha256(OUTPUT.read_bytes()).hexdigest())
