from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

source=Path(__file__).resolve().parent
repo=source.parents[1]
packs=repo/"correctifs"
rev="aed582f5152c596a9f2f45451fb71c8e43abddbd"
digest=sha256((repo/"docs/alina154.sh").read_bytes()).hexdigest()
url=f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{rev}/docs/alina154.sh"
commande=f"""cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && curl -fsS --proto '=https' {url} -o alina154.sh.part && echo '{digest}  alina154.sh.part' | sha256sum -c - && mv alina154.sh.part alina154.sh && bash ~/alina154.sh"""

def plage(s):
    s=s.replace('Vector3(-10,16,43),Vector3(-2,3.8,-2),46.', 'Vector3(0,22,58),Vector3(0,2,-8),48.')
    s=s.replace('Vector3(0,93,0),Vector3(0,0,0)','Vector3(0,120,-9),Vector3(0,0,-9)')
    s=s.replace('centre.z,-42.,40.', 'centre.z,-108.,40.')
    s=s.replace('armee.reunir(self)', """for camp in [$Republique,$Confederation]:
		for groupe in camp.get_children():
			for unit in groupe.get_children():
				if unit is MeshInstance3D and unit.get_meta("vague","plage")=="plage":
					unit.global_position.x+=7.5*sin(clampf(unit.global_position.x/30.,-1.,1.)*PI*.5)
	armee.reunir(self)""")
    s=s.replace("interface.installer(self)", """interface.installer(self)
	interface.resized.connect(aligner154)
	aligner154()""")
    s+="""
func aligner154():
	var echelle=clampf((interface.size.x-680.)/interface.largeur,.55,1.)
	var x=round((interface.size.x-interface.largeur*echelle)*.5)-14
	for b in interface.choix:
		b.scale=Vector2(echelle,1.)
		b.position.x=x
		x+=(b.size.x+5.)*echelle
"""
    s=s.replace('preload("res://auto134/Modeles.gd").COMMANDE_32B',json.dumps(commande))
    for a,b in [('Copier 120B','Copier Groq'),('Commande 152b copiée • Ctrl+C dans Termux puis colle une fois','Groq copié • Termux → Ctrl+C puis colle la commande'),('Création 120B','Création IA'),('consommation Cloudflare','quota du relais'),('attente de Cloudflare','attente du relais'),('accès Cloudflare','accès distant'),('Délai Cloudflare','Délai serveur'),('relais 152b','relais 154'),('Relais 152b','Relais 154'),('ATELIER  152b','ATELIER  154'),('"version_jeu":"152b"','"version_jeu":"154"')]:
        s=s.replace(a,b)
    assert 'Copier Groq' in s and digest in s and 'cam.look_at(centre,Vector3.FORWARD)' in s
    return s

def rendu(s):
    i=s.index('func cadrage():')
    j=s.index('func installer_ombres()',i)
    s=s[:i]+'''func cadrage():
	if plage.index==0 and not plage.bataille:plage.cadrer(0)

'''+s[j:]
    return s.replace("foret.dat","foret154.dat").replace('installer_ombres()\n','installer_ombres()\n\tsous_bois154()\n',1)+(source/"Flore.gdpart").read_text()

def front(s):
    s=s.replace('var POSTE=Vector3(0,0,-29)','var POSTE=Vector3(0,0,-101)')
    s=s.replace('La ville au nord est hors mission.', 'Le poste marque le seuil de la ville.')
    s=s.replace('p.x+d.x,-37.,37.', 'p.x+d.x,-37. if plan.has("operation") else -48.,37. if plan.has("operation") else 48.')
    s=s.replace('p.z+d.z,-38.,24.', 'p.z+d.z,-38. if plan.has("operation") else -105.,24.')
    s=s.replace('if libre(Vector3(x,p.y,p.z)):',"""if not plan.has("operation") and z < -39.:
		var largeur=3.9+43.1*clampf((z+49.)/10.,0.,1.)
		if absf(x)>largeur:z=p.z
		if absf(x)>largeur and absf(x)>absf(p.x):x=p.x
	if libre(Vector3(x,p.y,p.z)):""")
    s=s.replace('s.initiale.x*.69','s.initiale.x*(.69 if plan.has("operation") else .87)').replace('s.initiale.x*.79','s.initiale.x*(.79 if plan.has("operation") else .92)')
    return s

def mission(s):
    return s.replace("suivant.z,-34.,22.",'suivant.z,-34. if front.plan.has("operation") else -105.,22.').replace("var libre=true\n\t\tfor i in (front.flotte",'''var libre=front.plan.has("operation") or suivant.z>=-39. or absf(suivant.x)<3.9
		for i in (front.flotte''')

def rivage(s):
    a=s.index("	float rive=")
    b=s.index("	float eau=",a)
    s=s[:a]+"""	float rive=29.-q.y+1.3*sin(q.x*.13)+.52*sin(q.x*.43)+.19*sin(q.x*1.04+heure*.65);
	rive+=.83*sin(heure*1.02+q.x*.082)+.24*sin(heure*1.87+q.x*.44);
"""+s[b:]
    s=s.replace("float mousse=", """float vaguelette=sin(zone*1.38-heure*1.75+1.3*courant+.27*sin(q.x*.51));
		float ecume=smoothstep(.72,.99,vaguelette)*smoothstep(.21,.76,vrac+ride*.45)*exp(min(0.,zone*.094));
		float mousse=ecume+""").replace("vec3(.033,.204,.31),vec3(.158,.526,.504)","vec3(.011,.096,.19),vec3(.065,.55,.49)")
    s=s.replace("sec*=.89+.21*vrac;", """float stries=sin(q.y*22.+sin(q.x*2.7)+banc*4.+vrac*3.);
		sec*=.89+.21*vrac+.054*stries*(1.-smoothstep(3.,16.,zone));
		pente.y+=.075*stries*exp(-zone*.12);""")
    a=s.index("	float foret=")
    b=s.index("	float pied=",a)
    return s[:a]+"""	float foret=max(smoothstep(42.,55.,abs(q.x)+cel),smoothstep(36.,49.,-q.y+cel*2.))*(1.-.84*sentier);
	float bord=max(foret,smoothstep(40.,51.,abs(q.x)+cel));
"""+s[b:]

def pierre(s):
    return s.replace("ROUGHNESS=.88;", """if(nature==2 && p.z< -99.){
		float joint=smoothstep(.43,.5,abs(fract(p.y*.82+.015*bois.r)-.5));
		vec3 pierre=vec3(.72,.52,.33)*(.78+.36*bois.r-.19*joint);
		float metal=smoothstep(16.8,17.1,p.y);
		vec3 facade=mix(pierre,vec3(.045,.31,.29),metal);
		if(COLOR.r<.37)facade=vec3(.035,.081,.094);
		ALBEDO=facade*COLOR.r;
		EMISSION=facade*.14;
	}
	ROUGHNESS=.88;""")

def journal(s):
    return s.replace("Objectif au nord, en (0, −29).","Traverse la forêt au nord. Porte de la ville (0, −101).")

entries=[]
files={}
for archive,path,adapt in [('152-Iska-Operation','iska/Direction150.gd',journal),('153-Iska-Nacre','iska/nacre153/Lisiere.gdshader',pierre),('152-Iska-Operation','iska/Front146.gd',front),('152-Iska-Operation','iska/Mission146.gd',mission),('153-Iska-Nacre','iska/nacre153/Rivage.gdshader',rivage),('152b-Iska-Cloudflare','iska/Plage.gd',plage),('153-Iska-Nacre','iska/nacre153/Rendu.gd',rendu)]:
    with ZipFile(packs/(archive+'.zip')) as z:
        parent=json.loads(z.read('manifest.json'))['id']
        name='payloads/'+path+'.bin'
        data=z.read(name)
        files[name]=adapt(data.decode()).encode()
        old=sha256(data).hexdigest()
        entries.append(dict(path=path,op='legacy',old=old,normalized=old,new=sha256(files[name]).hexdigest()))
mesh="iska/nacre153/foret154.dat"
blob=(source/"foret154.dat").read_bytes()
files["payloads/"+mesh+".bin"]=blob
entries.insert(0,dict(path=mesh,op="write",sha256=sha256(blob).hexdigest()))
manifest=dict(id='154-iska-'+sha256(b''.join(files.values())).hexdigest()[:12],requires=[parent],entries=entries,title='154 • Iska • Groq et la plage de face',summary='Plage élargie, traversée de la forêt et porte de la ville. Après redémarrage, Copier Groq puis coller dans Termux.')
files['manifest.json']=json.dumps(manifest,ensure_ascii=False).encode()
with ZipFile(packs/'154-Iska-Groq.zip','w') as z:
    for name,data in files.items():
        z.writestr(ZipInfo(name),data,compress_type=ZIP_DEFLATED)
