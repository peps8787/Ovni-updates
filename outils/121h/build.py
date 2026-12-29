"""Construit 121h à partir du paquet 121g publié. Python 3 standard."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json,re,base64,zlib

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
PACKS=ROOT/'correctifs'
BASE='121g-relais-10e32a6c17b8'
DIAG='ovni/Diagnostic47.gd'
LAB='ovni/Atelier109.gd'
DUO='ovni/Duo117.gd'
GAL='ovni/Galerie117.gd'
B2='ovni/Droide109t.gd'

def h(data):return sha256(data).hexdigest()
def swap(s,a,b):
    assert s.count(a)==1,(a,s.count(a))
    return s.replace(a,b)
def section(s,a,b,texte):
    i=s.index(a);j=s.index(b,i)
    return s[:i]+texte+s[j:]
def local(path):return (HERE/path).read_text()

archive=PACKS/'121g-Alina.zip'
assert h(archive.read_bytes())=='f3af0bb5d36edd39474ce26e79f863ef3633e6322802df0f2fb538ce81214a38'
base={}
with ZipFile(archive) as z:
    m=json.loads(z.read('manifest.json'))
    assert m['id']==BASE
    for e in m['entries']:
        k=e['path']
        base[k]=z.read('payloads/'+k+'.bin')
        assert h(base[k])==e.get('new',e.get('sha256'))
out={}

s=base[LAB].decode().replace('Laboratoire 121g','Laboratoire 121h').replace('Alina 121g •','Alina 121h •')
s=section(s,'var etat_relais121g','func copier_i()',local('options.gdpart')+'\n')
s=section(s,'func associer_i():','func empreinte_i(',local('activation.gdpart')+'\n')
s=swap(s,'\t\tcle_i=""\n\t\tstatut="Mode direct.', '''		oublier121h()
		cle_i=""
		statut="Mode direct.''')
s=swap(s,'func annuler_c(garder:=false,arreter_calcul:=false):','''func annuler_c(garder:=false,arreter_calcul:=false):
	suite121h=false
	reprise121h=false''')
s=swap(s,'func reprendre_i():','func reprendre_i(suivre:=false):')
s=swap(s,'demarrer_i(t,"")','demarrer_i(t,"",suivre)')
s=swap(s,'func demarrer_i(t:Dictionary,prompt:String):','func demarrer_i(t:Dictionary,prompt:String,suivre:=false):')
s=swap(s,'\tlecture_seule_i=prompt.is_empty()', '\tlecture_seule_i=prompt.is_empty() and not suivre')
s=swap(s,'\tstatut=prefixe+message+', '''	if garder:suite121h=false
	if suite121h:suivant121h.call_deferred()
	statut=prefixe+message+''')
s=swap(s,'\tpage=i\n\traccourci.visible=', '''	if i!=16:suite121h=false
	page=i
	raccourci.visible=''')
s=swap(s,"Relance bash ~/alina121g.sh puis touche Récupérer.","Relance ton relais dans Termux puis touche Récupérer.")
out[LAB]=s.encode()

s=base[DUO].decode()
cmd=next(l for l in s.splitlines() if l.startswith('const COMMANDE='))
script=zlib.decompress(base64.b64decode(re.search("' (eN[a-zA-Z0-9/+]+=*) ",cmd)[1]))
assert h(script) in cmd
sh=script.decode().replace('121g','121h')
sh=section(sh,'        raise SystemExit("Ancien relais','    if not modele_present():','''        print("Relais Alina vérifié. Dans le laboratoire 121h, touche Réactiver tout. Garde le jeu ouvert pour les compagnons.")
    else:
        print("Relais Alina déjà actif et vérifié. Touche Réactiver tout dans le laboratoire.")
''')
sh=swap(sh,'    print("Si nécessaire, saisis ce code privé uniquement dans le jeu :", key.decode())','    print("Garde ton association et la session existante. Aucun service arrêté.")')
(ROOT/'docs/alina121h.sh').write_bytes(sh.encode())
cmd2=cmd.replace('alina121g.sh','alina121h.sh').replace(h(script),h(sh.encode()))
cmd2=re.sub("' eN[a-zA-Z0-9/+]+=* ","' "+base64.b64encode(zlib.compress(sh.encode(),9)).decode()+' ',cmd2)
s=swap(s,cmd,cmd2)
s=swap(s,'func occupe()->bool:',local('duo.gdpart')+'\n'+'func occupe()->bool:')
s=swap(s,'(is_instance_valid(a.vue_s) and not a.vue_s is VUE)','b2_occupe121h()')
s=swap(s,'\tancien_relais=false\n\tcarnet.noter','\treste121h=0\n\tcarnet.noter')
s=swap(s,'if not initialise or en_veille:return','if not initialise or en_veille or attendre121h:return')
s=swap(s,'\tif is_instance_valid(requete) or occupe():return','''	if is_instance_valid(requete) or occupe():return
	if a.suite121h and carnet.etat.ticket=="":
		a.suivant121h()
		return''')
s=swap(s,'\telif etat.libre and not ancien_relais', '''	elif ancien_relais:
		serie121h()
	elif etat.libre''')
s=swap(s,'\t\tstatut="Essai direct interrompu ou incomplet"', '''		if direct121h:delai=1.
		statut="Essai direct interrompu ou incomplet"''')
s=swap(s,'Ancien relais • installe le relais 121g ou lance un essai ici.', 'Relais ancien • touche Réactiver tout dans Relais Termux.')
s=swap(s,'\tancien_relais=false\n\tvar contenus','\tvar contenus')
out[DUO]=s.encode()

s=base[GAL].decode().replace('121g','121h')
s=swap(s,'if not a.cle_i or labo.ancien_relais:', 'if not a.cle_i or (labo.ancien_relais and not labo.direct121h):')
s=swap(s,'Le relais 121h prépare trois idées par série.', 'Le relais 121h prépare trois idées par série. Avec un ancien relais, garde le jeu ouvert.')
out[GAL]=s.encode()
s=base[B2].decode()
s=swap(s,'titre.text="MES PROPOSITIONS   /   B2   "', 'titre.text="B2 • Termux" if a.termux121h else "MES PROPOSITIONS   /   B2   "')
out[B2]=s.encode()

s=base[DIAG].decode().replace('CHRONOS 121g','CHRONOS 121h').replace('CHRONOS   /   121g','CHRONOS   /   121h')
for p,data in out.items():s=swap(s,h(base[p]),h(data))
s=swap(s,'\tatelier109.duo117.configurer(atelier109,self)','\tatelier109.duo117.configurer(atelier109,self)\n\tatelier109.configurer121h()')
s=swap(s,'func choisir75():',local('menu.gdpart')+'\n'+'func choisir75():')
s=swap(s,'\tif present75():\n\t\tlancer75(false)', '''	if present75():
		if is_instance_valid(atelier109):atelier109.oublier121h()
		lancer75(false)''')
s=swap(s,'if charger_modele and not manuel75 and chat75==null and present75():lancer75(false)', '''if charger_modele and not manuel75 and chat75==null and present75() and not (is_instance_valid(atelier109) and atelier109.termux121h):lancer75(false)''')
s=swap(s,'		studio77.make(self)', """		studio77.make(self)
		if is_instance_valid(atelier109) and atelier109.termux121h:
			studio77.online.set_pressed_no_signal(true)""")
out[DIAG]=s.encode()

diag=h(out[DIAG])
uid='121h-termux-'+diag[:12]
copies={LAB:'AtelierSecours109k-121h.dat',DIAG:'Secours109-D121h.dat'}
for path,name in copies.items():out['ovni/'+name]=out[path]
for script in ('AtelierSecours109k','RechercheSecours109g','Secours109'):
    path='ovni/'+script+'.gd'
    s=base[path].decode()
    start=s.index('[',s.index('const VERSIONS'))+1
    entry=json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
    assert entry['id']==BASE
    entry.update(id=uid,version='121h',diag=diag)
    if script=='AtelierSecours109k':
        entry.update(sha=h(out[LAB]),source=copies[LAB])
    elif script=='Secours109':
        s=swap(s,'"121f","121g"]','"121f","121g","121h"]')
        s=swap(s,'const SOURCES := {','const SOURCES := {\n  "'+diag+'": "'+copies[DIAG]+'",')
        s=swap(s,'if v.version=="121g" and v.diag==disque','if v.version in ["121g","121h"] and v.diag==disque')
        s=swap(s,'preuve121g(v.id,source,EXP_SHA121G)','preuve121g("'+BASE+'",source,EXP_SHA121G)')
    else:
        for i in (4,22,28):s=swap(s,f'VERSIONS[{i}]',f'VERSIONS[{i+1}]')
        s=swap(s,'"121f","121g"]','"121f","121g","121h"]')
    out[path]=(s[:start]+'\n  '+json.dumps(entry)+','+s[start:]).encode()
manifest=dict(id=uid,requires=[BASE],title='121h • Reconnexion d’Alina à Termux',summary='Ferme puis rouvre sans enregistrer. Laisse Termux ouvert puis touche Laboratoire → Relais Termux → Réactiver tout.',entries=[])
archive=PACKS/'121h-Alina.zip'
with ZipFile(archive,'w') as z:
    def write(name,data):
        z.writestr(ZipInfo(name,(2026,1,1,0,0,0)),data,compress_type=ZIP_DEFLATED)
    for k,data in sorted(out.items()):
        entry=dict(path=k,op='write',sha256=h(data))
        if k in base:
            old=h(base[k])
            entry=dict(path=k,op='legacy',old=old,normalized=old,new=h(data))
        manifest['entries'].append(entry)
        write('payloads/'+k+'.bin',data)
    write('manifest.json',json.dumps(manifest,ensure_ascii=False).encode())
print(uid,h(archive.read_bytes()))
