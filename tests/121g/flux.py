"""Construit un flux hors ligne pour Chaine.gd. Aucun accès réseau."""
from hashlib import sha256
import json
from pathlib import Path
import shutil
import sys

packs=Path(__file__).resolve().parents[2]/"correctifs"
dest=Path(sys.argv[1])
dest.mkdir(exist_ok=True)
page=[]
for i, version in enumerate(("121d", "121e", "121f","121g")):
    f=packs/(version+"-Alina.zip")
    digest=sha256(f.read_bytes()).hexdigest()
    shutil.copy(f,dest)
    url="https://github.com/peps8787/Ovni-updates/releases/download/maj-"+digest[:16]+"/"+f.name
    asset=dict(name=f.name,size=f.stat().st_size,digest="sha256:"+digest,browser_download_url=url)
    page.append(dict(published_at=f"2026-12-29T04:0{i}:00Z",draft=False,prerelease=False,assets=[asset]))
(dest/"page1.json").write_text(json.dumps(page),encoding="utf-8")
