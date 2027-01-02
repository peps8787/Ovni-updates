from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

root=Path(__file__).resolve().parents[2]
packs=root/"correctifs"
ref="b50701f0df90d0bccabb4473eca8607a780a51cb"
digest=sha256((root/"docs/alina152b.sh").read_bytes()).hexdigest()
assert digest=="e0dc644edc137f979f750c1dff113d3a2292814d1a41988054c62ab95cdbb0b5"

def plage(s):
    s=s.replace('152a','152b')
    s=s.replace('if r.get("motif")=="debit":','''var motifs={"capacite3040":"3040 • 120B saturé","capacite":"120B saturé","debit":"429 • débit","attente":"Délai Cloudflare","inconnu":"429 • cause inconnue"}
			if motifs.has(r.get("motif","")):
				var diagnostic=motifs[r.motif]''')
    s=s.replace('tracer148("Cloudflare 429 • reprise dans %d s"%secondes)','tracer148(diagnostic+" • reprise dans %d s"%secondes)')
    s=s.replace('info.text="Cloudflare 429 • reprise dans %d s • STOP pour annuler"%','info.text=diagnostic+" • reprise dans %d s • STOP"%')
    s=s.replace('"quota":secours150("Quota partagé épuisé • reprise à minuit UTC")','''"quota":
			secours150(("3036 • " if r.get("motif")=="quota3036" else "")+"Quota journalier • réessaie après 0 h UTC")''')
    s=s.replace('info.text="Alina • demande au 120B"','info.text="120B • attente de Cloudflare"')
    assert "3040" in s and "3036" in s and "Cloudflare 429" not in s
    return s

def modeles(s):
    return s.replace("c5f5a9202d6302f1a2d3a483a1bc024c981f31d0",ref).replace("48be98809eab7fa8758428d921aa629f3b6c49eef053c3da51d0c933d268677c",digest).replace("152a","152b")
files={}
entries=[]
for path,adapt in [('iska/Plage.gd',plage),('auto134/Modeles.gd',modeles)]:
    payload="payloads/"+path+".bin"
    with ZipFile(packs/"152a-Iska-Reprise.zip") as z:
        parent=json.loads(z.read('manifest.json'))['id']
        data=z.read(payload)
    old=sha256(data).hexdigest()
    files[payload]=adapt(data.decode()).encode()
    entries.append(dict(path=path,op='legacy',old=old,normalized=old,new=sha256(files[payload]).hexdigest()))
manifest=dict(id='152b-iska-'+entries[0]['new'][:12],requires=[parent],entries=entries,
              title='152b • Iska • Diagnostic Cloudflare 120B',summary='Reprise automatique après HTTP 429 • Copier 120B')
files['manifest.json']=json.dumps(manifest,ensure_ascii=False).encode()
with ZipFile(packs/'152b-Iska-Cloudflare.zip','w') as z:
    for nom,data in files.items():
        z.writestr(ZipInfo(nom),data,compress_type=ZIP_DEFLATED)
