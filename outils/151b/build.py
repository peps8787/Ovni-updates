"""Construit le correctif à partir de la 151a publiée."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

packs = Path(__file__).resolve().parents[2]/"correctifs"
path = "iska/Plage.gd"
payload = "payloads/"+path+".bin"
with ZipFile(packs/"151a-Creation-Iska.zip") as z:
    parent = json.loads(z.read("manifest.json"))["id"]
    data = z.read(payload)
s = data.decode()


def change(a,b):
    global s
    assert s.count(a)==1,a
    s=s.replace(a,b)


change('	afficher148({})\n	note148.text="Création d’un nouveau plan…"', '''	note148.text="Création d’un nouveau terrain…"''')
change('	preparer150()\n	suivant148()', '''	preparer150()
	# Construire immédiatement le même terrain local que le secours réseau.
	var brouillon=prochain151b()
	if valide147(brouillon):construire151b(brouillon)
	suivant148()''')
change('	cycle150+=1\n	var n=', '''	cycle150+=1
	var plan=prochain151b()
	dernier150=numero151b()
'''+s[s.index('	tracer148("Je prépare'):].rstrip()+'''

func numero151b():
	var n=''')
s=s[:s.rindex('	dernier150=n%')]+'''	return n%100000+cycle150+(0 if local150 else 1)

func prochain151b():
	var numero=numero151b()
	var plan=Direction150.composer(self,numero)
	plan.nom+=" "+["Azur","Corail","Jade","Ambre","Opale","Sable","Brume","Écume"][numero%8]
	return plan

func construire151b(projet):
	afficher148(projet)
	# Vue oblique sur la première construction, sans démarrer la mission.
	var b=projet.abris[0]
	cadrer(0)
	centre=Vector3(b[0],b[4]*.45,b[1])
	distance=12.
	elevation=.72
	lacet=.36 if b[0]<0 else -.36
	placer()
'''
change('	note148.text=p.nom+', '	construire151b(p)\n	note148.text=p.nom+')
change('	afficher148(plan147)\n	entete148.text=', '''	if retenu148 and plan147.has("abris"):construire151b(plan147)
	else:afficher148(plan147)
	entete148.text=''')
change('		pieces.append([p+Vector3.UP*h*.48', '''		# Chaque volume occupe le même espace que son obstacle dans Front146.
		if h<=1.:
			# Palettes de fret avec cerclages et couvercles indépendants.
			for j in b[2]:
				var caisse=p+Vector3(j+.5-w*.5,0,0)
				pieces.append([caisse+Vector3.UP*.48,Vector3(.97,.96,d),Color("354053")])
				pieces.append([caisse+Vector3.UP*.92,Vector3(.98,.16,d),teinte])
				for sens in [-1,1]:
					pieces.append([caisse+Vector3(.32*sens,.5,0),Vector3(.09,1,d),Color("b1c6c9")])
			continue
		if w<=3.:
			# Groupe électrogène à ailettes sur socle blindé.
			pieces.append([p+Vector3.UP*h*.5,Vector3(w*.94,h,d*.96),Color("233345")])
			for j in 5:
				pieces.append([p+Vector3.UP*h*(.1+.2*j),Vector3(w,h*.11,d),teinte if j==4 else Color("678797")])
			for j in 3:
				pieces.append([p+Vector3((j-1)*w*.26,h*.96,0),Vector3(w*.16,h*.08,d*.74),Color("97babe")])
			continue
		pieces.append([p+Vector3.UP*h*.48''')
s=s.replace("ATELIER  151a","ATELIER  151b")
new=s.encode()
old=sha256(data).hexdigest()
digest=sha256(new).hexdigest()
entry=dict(path=path,op='legacy',old=old,normalized=old,new=digest)
manifest=dict(id='151b-terrain-'+digest[:12],requires=[parent],entries=[entry],
              title='151b • Construction directe sur Iska',
              summary='Création construit sur la plage. Test 3D démarre le combat.')
with ZipFile(packs/'151b-Iska-Carte.zip','w') as z:
    for nom,content in [(payload,new),('manifest.json',json.dumps(manifest,ensure_ascii=False).encode())]:
        z.writestr(ZipInfo(nom),content,compress_type=ZIP_DEFLATED)
