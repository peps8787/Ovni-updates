from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

packs = Path(__file__).resolve().parents[2]/"correctifs"
with ZipFile(packs/"153-Iska-Nacre.zip") as z:
    parent=json.loads(z.read("manifest.json"))["id"]
entries=[]
files={}
with ZipFile(packs/"152b-Iska-Cloudflare.zip") as z:
    for path in ["iska/Plage.gd","auto134/Modeles.gd"]:
        name="payloads/"+path+".bin"
        data=z.read(name)
        s=data.decode()
        if path.startswith("iska"):
            assert s.count('r.get("origine")!="GPT-OSS 120B"')==1
            s=s.replace('r.get("origine")!="GPT-OSS 120B"','r.get("origine") not in ["GPT-OSS 120B","Gemini"]')
            s=s.replace('GPT-OSS 120B • ','Atelier distant • ').replace('else "GPT-OSS 120B"','else "Atelier distant"').replace('return "GPT-OSS 120B"','return "Atelier distant"').replace('120B • attente de Cloudflare','En attente du relais distant')
        else:
            assert '["Qwen 32B","GPT-OSS 120B"]' in s
            s=s.replace('["Qwen 32B","GPT-OSS 120B"]','["Qwen 32B","GPT-OSS 120B","Gemini"]')
        files[name]=s.encode()
        old=sha256(data).hexdigest()
        entries.append(dict(path=path,op="legacy",old=old,normalized=old,new=sha256(files[name]).hexdigest()))
manifest=dict(id="153g-iska-"+sha256(b"".join(files.values())).hexdigest()[:12],requires=[parent],entries=entries,title="153g • Alina et Gemini",summary="Compatibilité du relais Termux Gemini pour les gestes et les opérations Iska. Cloudflare reste disponible.")
files["manifest.json"]=json.dumps(manifest,ensure_ascii=False).encode()
with ZipFile(packs/"153g-Iska-Gemini.zip","w") as z:
    for name,data in files.items():
        z.writestr(ZipInfo(name),data,compress_type=ZIP_DEFLATED)
