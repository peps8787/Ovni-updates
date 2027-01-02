from pathlib import Path
from zipfile import ZipFile,ZipInfo,ZIP_DEFLATED
from hashlib import sha256
import json,re,subprocess
repo=Path(__file__).resolve().parents[2]
packs=repo/'correctifs'
script='docs/alina155.sh'
rev=subprocess.check_output(['git','log','-1','--format=%H','--',script],cwd=repo,text=True).strip()
data=(repo/script).read_bytes()
assert data==subprocess.check_output(['git','show',rev+':'+script],cwd=repo)
path='iska/Plage.gd'
name='payloads/'+path+'.bin'
with ZipFile(packs/'154-Iska-Groq.zip') as z:
    parent=json.loads(z.read('manifest.json'))['id']
    old=z.read(name)
s=old.decode()
s,n=re.subn(r'Ovni-updates/[a-f0-9]{40}/docs/alina154.sh','Ovni-updates/'+rev+'/'+script,s)
assert n==1
s,n=re.subn(r'[a-f0-9]{64}  alina154.sh.part',sha256(data).hexdigest()+'  alina154.sh.part',s)
assert n==1
for a,b in [('alina154.sh','alina155.sh'),('Copier Groq','Copier relais'),('Groq copié','Relais 155 copié'),('relais 154','relais 155'),('Relais 154','Relais 155'),('ATELIER  154','ATELIER  155'),('"version_jeu":"154"','"version_jeu":"155"'),('Le 120B crée le terrain, la mission, les formations et les vols.','Cloudflare → Groq → Qwen local selon les quotas.'),('Appels 120B','Créations'),('120B • attente du relais','Cloudflare → Groq → local'),('debut147>125000','debut147>1150000'),('120B • vérifie le relais','IA • vérifie le relais'),('120B • aucun plan','IA • aucun plan')]:
    s=s.replace(a,b)
s=s.replace('var debut147=0','var debut147=0\nvar moteur155="GPT-OSS 120B"')
s=s.replace('info.text="Alina • 120B en cours • %d s"%int((Time.get_ticks_msec()-debut147)/1000.)','''var actif155=r.get("fournisseur","Relais")
			if actif155 not in ["Cloudflare","Groq","Qwen 3B"]:actif155="Relais"
			info.text="Alina • %s • %d s"%[actif155,int((Time.get_ticks_msec()-debut147)/1000.)]''')
s=s.replace('r.get("origine")!="GPT-OSS 120B"','r.get("origine") not in ["GPT-OSS 120B","Qwen 3B"]')
s=s.replace('			essayer148(r.plan)','''			moteur155="Qwen 3B" if r.origine=="Qwen 3B" else "GPT-OSS 120B"
			if moteur155=="GPT-OSS 120B" and r.get("fournisseur") in ["Cloudflare","Groq"]:
				moteur155=r.fournisseur+" • 120B"
			tracer148("Plan reçu • "+moteur155)
			essayer148(r.plan)''')
s=s.replace('"local":secours150("120B requis • lance Copier relais dans Termux")','''"local":
			if retenu148:fin147("Modèle indisponible • projet conservé")
			else:
				tracer148("3B indisponible • création locale du jeu")
				preparer150()
				tour148=1
				lancer150(true)''')
s=s.replace('else "GPT-OSS 120B")+" • vérification','else moteur155)+" • vérification').replace('fin147("GPT-OSS 120B • "+plan147.nom','fin147(source150()+" • "+plan147.nom')
s=s.replace('		plan147=simulation.plan','''		plan147=simulation.plan
		if not local150:
			carnet.set_value("iska","source155",[plan147,moteur155])''')
s=s.replace('	return "GPT-OSS 120B"','''	var dernier=carnet.get_value("iska","source155",[])
	if dernier is Array and dernier.size()==2 and dernier[0]==plan147 and dernier[1] in ["Cloudflare • 120B","Groq • 120B","Qwen 3B"]:return dernier[1]
	return "GPT-OSS 120B"''')
assert 'lancer150(true)' in s and 'Plan reçu' in s and 'alina154.sh' not in s
new=s.encode()
a,b=sha256(old).hexdigest(),sha256(new).hexdigest()
manifest=dict(id='155-iska-'+b[:12],requires=[parent],entries=[dict(path=path,op="legacy",old=a,normalized=a,new=b)],
    title="155 • Alina • Relais automatique",summary="Cloudflare puis Groq puis Qwen 3B local. Après redémarrage, utiliser Copier relais dans Iska et coller la commande dans Termux.")
with ZipFile(packs/'155-Alina-Relais.zip','w') as z:
    for key,value in [(name,new),('manifest.json',json.dumps(manifest,ensure_ascii=False).encode())]:
        z.writestr(ZipInfo(key),value,compress_type=ZIP_DEFLATED)
