from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

root=Path(__file__).resolve().parents[2]
packs=root/"correctifs"
ref="c5f5a9202d6302f1a2d3a483a1bc024c981f31d0"
digest=sha256((root/"docs/alina152a.sh").read_bytes()).hexdigest()
assert digest=="48be98809eab7fa8758428d921aa629f3b6c49eef053c3da51d0c933d268677c"

def plage(s):
    s=s.replace('var limite148=2','var continu152a=false\nvar repli152a=60')
    s=s.replace('120B × 2",changer148','Auto",changer148').replace('Ajuste les appels avec 120B × 2 puis lance Création','Création 120B • jusqu’au premier plan validé')
    a=s.index('		journal148.text="Plafond')
    b=s.index('\n',a)
    s=s[:a]+'''		journal148.text="Continu • STOP garde le meilleur projet." if continu152a else "Auto • jusqu’au premier plan validé. STOP pour arrêter."'''+s[b:]
    a=s.index('	limite148=')
    b=s.index('	resumer148()',a)
    s=s[:a]+'''	continu152a=not continu152a
	budget148.text="Continu" if continu152a else "Auto"
	info.text="Appels 120B jusqu’à STOP • consommation Cloudflare" if continu152a else "Arrêt au premier plan validé"
'''+s[b:]
    s=s.replace('	tour148=0','	repli152a=60\n	tour148=0')
    s=s.replace('ESSAI  %d SUR %d"%[tour148,limite148]','ESSAI  %d"%tour148')
    s=s.replace('elif tour148<limite148:', 'elif continu152a or not retenu148:')
    s=s.replace('[3,350,203,5000','[9223372036854775807,350,203,5000')
    s=s.replace('		"termine":\n			if r.get("atelier148")','		"termine":\n			repli152a=60\n			if r.get("atelier148")')
    s=s.replace('			var causes=', '''			if r.get("motif")=="debit":
				var secondes=int(r.get("attente",0))
				if secondes<=0:
					secondes=repli152a
					repli152a=mini(3600,repli152a*2)
				tracer148("Cloudflare 429 • reprise dans %d s"%secondes)
				var fin=Time.get_ticks_msec()+secondes*1000
				while ticket==id and Time.get_ticks_msec()<fin:
					if not autorise150() or not disponible147():
						fin147("Création suspendue")
						return
					info.text="Cloudflare 429 • reprise dans %d s • STOP pour annuler"%ceili((fin-Time.get_ticks_msec())/1000.)
					await get_tree().create_timer(1.).timeout
				if ticket==id and autorise150() and disponible147():
					tour148-=1
					suivant148()
				elif ticket==id:fin147("Création suspendue")
				return
			var causes=''')
    for texte in ['ATELIER  152','Commande 152','relais 152','Relais 152','"version_jeu":"152']:
        s=s.replace(texte,texte+'a')
    assert "limite148" not in s and "Cloudflare 429" in s
    return s

def modeles(s):
    return s.replace("ecd7e474a235e0468b7b970829d92e8a79409b77",ref).replace("3d8613866b9cac225e2293a17b0065de008888e153a7f3c5af47052d56793125",digest).replace("alina152.sh","alina152a.sh").replace("Alina 152","Alina 152a").replace("Commande 152","Commande 152a")

files={}
entries=[]
for path,adapt in [('iska/Plage.gd',plage),('auto134/Modeles.gd',modeles)]:
    payload="payloads/"+path+".bin"
    with ZipFile(packs/"152-Iska-Operation.zip") as z:
        parent=json.loads(z.read('manifest.json'))['id']
        data=z.read(payload)
    old=sha256(data).hexdigest()
    files[payload]=adapt(data.decode()).encode()
    entries.append(dict(path=path,op='legacy',old=old,normalized=old,new=sha256(files[payload]).hexdigest()))
manifest=dict(id='152a-iska-'+entries[0]['new'][:12],requires=[parent],entries=entries,
              title='152a • Création 120B sans plafond de trois essais',summary='Reprise automatique après HTTP 429 • Copier 120B')
files['manifest.json']=json.dumps(manifest,ensure_ascii=False).encode()
with ZipFile(packs/'152a-Iska-Reprise.zip','w') as z:
    for nom,data in files.items():
        z.writestr(ZipInfo(nom),data,compress_type=ZIP_DEFLATED)
