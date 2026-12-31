"""Construit le ZIP sur les sources publiées 128 + ancrages 129."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json, tempfile, subprocess

here=Path(__file__).resolve().parent
repo=here.parents[1]
patches=repo/'correctifs'
previous=patches/'129-Memoire-Alina.zip'
assert sha256(previous.read_bytes()).hexdigest()=='ebb4bb23f4a8dc3aa03720ee00b3ffb4287881f7bfeba396978cf9a7f483dc82'
with ZipFile(previous) as z:
    prev=json.loads(z.read('manifest.json'))
files={p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'libre130').glob('*.gd'))}
files['libre130/Exporter.gd.txt']=(here/'Exporter.gd.txt').read_bytes()
entries=[dict(op='write',path=n,sha256=sha256(b).hexdigest()) for n,b in files.items()]
with tempfile.TemporaryDirectory() as tmp:
    root=Path(tmp)
    with ZipFile(patches/'128-Packs-Alina.zip') as z:
        for k in z.namelist():
            if k.endswith('.gd.bin'):(root/Path(k).stem).write_bytes(z.read(k))
    for e in prev['entries']:
        if e['op']=='anchor':
            p=root/Path(e['path']).name
            assert p.read_text().count(e['anchor'])==1
            p.write_text(p.read_text().replace(e['anchor'],e['replacement']))
    sources={p.name:p.read_text() for p in root.glob('*.gd')}
    subprocess.run(['patch','-s','-p1','--fuzz=0','-i',here/'atelier.patch'],cwd=root,check=True)
    for name,before in sorted(sources.items()):
        after=(root/name).read_text()
        if before!=after:entries.append(dict(op='anchor',path='atelier128/'+name,anchor=before,replacement=after))
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130-libre-'+key,requires=[prev['id']],title='130 • Test map à Lina et création 3D libre',summary='Rouvre sans enregistrer. Galerie, essais en 3D, comportements, missions et mesures par correction.',entries=entries)
out=patches/'130-Libre-Alina.zip'
with ZipFile(out,'w') as z:
    for name,b in [('manifest.json',json.dumps(manifest,ensure_ascii=False).encode())]+[('payloads/'+n+'.bin',b) for n,b in files.items()]:
        z.writestr(ZipInfo(name),b,compress_type=ZIP_DEFLATED)
with ZipFile(out) as z:
    assert z.testzip() is None and sum(i.file_size for i in z.infolist())<67108864 and out.stat().st_size<33554432
print(manifest['id'],sha256(out.read_bytes()).hexdigest())
