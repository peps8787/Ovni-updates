from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

root=Path(__file__).resolve().parents[2]
packs=root/"correctifs"
ref="f7a19ad3a6f08a9f9d499a34b4ad2e6e5c07a64a"
digest=sha256((root/"docs/alina151c.sh").read_bytes()).hexdigest()
assert digest=="3b965d59aba63ac6e014650d02170f73aeeb5e9f1fecafd75800349c92b34c40"

def plage(s):
    s=s[:s.index('	# Construire immédiatement')]+s[s.index('	suivant148()\n\nfunc preparer150'):]
    s=s[:s.index('	elif code==3 and not retenu148:')]+s[s.index('	elif tour148<limite148:'):]
    s=s.replace('		lancer150(true)','		fin147("120B • aucun plan validé • "+texte)')
    s=s.replace('	else:lancer150(true)','	else:fin147(raison)')
    s=s.replace('		lancer150()\n		return','		info.text=raison if raison else "120B • vérifie le relais Termux"\n		return')
    s=s.replace('var attente150=1.5','var attente150=-1.')
    s=s.replace('"Création"','"Création 120B"').replace('creer147,19','creer147,16')
    s=s.replace('ATELIER  151b','ATELIER  151c').replace('relais 150','relais 151c').replace('Commande 150','Commande 151c')
    s=s.replace('"version_jeu":"150"','"version_jeu":"151c"')
    s=s.replace('		"reseau":secours150("120B indisponible • dernier essai conservé")','''		"reseau":
			var causes={"acces":"accès Cloudflare refusé","format":"requête refusée","modele":"modèle inaccessible","debit":"limite de débit","dns":"DNS indisponible","connexion":"connexion impossible","delai":"délai dépassé","tls":"certificat ou TLS","taille":"réponse trop longue","service":"service indisponible"}
			secours150("120B • "+causes.get(r.get("motif",""),"indisponible • vérifie le relais 151c"))''')
    s=s.replace('info.text="Création • vérification %d %%"%int(simulation.tick/9.)','info.text=("Alina locale" if local150 else "GPT-OSS 120B")+" • vérification %d %%"%int(simulation.tick/9.)')
    assert "lancer150(true)" not in s and "var brouillon=" not in s and 'var causes=' in s
    return s

def modeles(s):
    return s.replace("3bc3daad8d8f4f8301dbe5b839c2b395c39e3938",ref).replace("103aae5681e71ba6bf9587e596ade97ae682a43ae91074e789fcac4da59c66da",digest).replace("alina150.sh","alina151c.sh").replace("Commande 150","Commande 151c").replace("Alina 150","Alina 151c")

files={}
entries=[]
for path,archive,adapt in [('iska/Plage.gd','151b-Iska-Carte',plage),('auto134/Modeles.gd','150-Iska-Navette',modeles)]:
    payload="payloads/"+path+".bin"
    with ZipFile(packs/(archive+'.zip')) as z:
        if not entries:parent=json.loads(z.read('manifest.json'))['id']
        data=z.read(payload)
    old=sha256(data).hexdigest()
    files[payload]=adapt(data.decode()).encode()
    entries.append(dict(path=path,op='legacy',old=old,normalized=old,new=sha256(files[payload]).hexdigest()))
manifest=dict(id='151c-iska-'+entries[0]['new'][:12],requires=[parent],entries=entries,
              title='151c • Iska • Création 120B',summary='Copier 120B met à jour le relais. Alina locale reste séparée.')
files['manifest.json']=json.dumps(manifest,ensure_ascii=False).encode()
with ZipFile(packs/'151c-Iska-120B.zip','w') as z:
    for nom,data in files.items():
        z.writestr(ZipInfo(nom),data,compress_type=ZIP_DEFLATED)
