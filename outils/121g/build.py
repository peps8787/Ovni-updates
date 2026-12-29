from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json,re,base64,zlib
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
PACKS=ROOT/'correctifs'
def h(data):return sha256(data).hexdigest()
def swap(s,a,b):
    assert s.count(a)==1,(a,s.count(a))
    return s.replace(a,b)
def section(s,a,b,texte):
    i=s.index(a);j=s.index(b,i)
    return s[:i]+texte+s[j:]
def local(path):return (HERE/path).read_text()
def original(release,path):
    with ZipFile(PACKS/release) as z:
        data=z.read('payloads/'+path+'.bin')
        entry=next(x for x in json.loads(z.read('manifest.json'))['entries'] if x['path']==path)
        assert h(data)==entry.get('new',entry.get('sha256'))
        return data
BASE='121f-innovation-3f305052e9c4'
assert h((PACKS/'121f-Alina.zip').read_bytes()).startswith('ef43855421cec551')
DIAG='ovni/Diagnostic47.gd'; LAB='ovni/Atelier109.gd'; DUO='ovni/Duo117.gd'; GAL='ovni/Galerie117.gd'
B2='ovni/Droide109t.gd'; MEM='ovni/Memoire109.gd'; EXP='ovni/Experience121c.gd'; LEC='origine119/Lecon.gd'
base={p:original('121f-Alina.zip',p) for p in (DIAG,LAB,MEM,'ovni/Secours109.gd','ovni/AtelierSecours109k.gd','ovni/RechercheSecours109g.gd')}
base.update({DUO:original('117-Alina.zip',DUO),GAL:original('117-Alina.zip',GAL),B2:original('109u-Alina.zip',B2),LEC:original('119-Test188.zip',LEC)})
experience=original('121d-Alina.zip',EXP)
assert h(experience) in base[DIAG].decode()
out={}
s=base[DUO].decode()
cmd=next(l for l in s.splitlines() if l.startswith('const COMMANDE='))
script=zlib.decompress(base64.b64decode(re.search("' (eN[a-zA-Z0-9/+]+=*) ",cmd)[1]))
assert h(script) in cmd
sh=script.decode().replace('Alina 109q','Alina 121g').replace('Alina 117 •','Alina 121g •')
sh=swap(sh,'return {"etat": "pret", "duo": 117}','return {"etat": "pret", "duo": 117, "version": "121g", "modele": modele_present()}')
sh=section(sh,'try:\n    server = HTTPServer','model = None',local('sonde.py.inc'))
(ROOT/'docs/alina121g.sh').write_bytes(sh.encode())
cmd2=cmd.replace('alina117.sh','alina121g.sh').replace(h(script),h(sh.encode()))
cmd2=re.sub("' eN[a-zA-Z0-9/+]+=* ","' "+base64.b64encode(zlib.compress(sh.encode(),9)).decode()+' ',cmd2)
s=swap(s,cmd,cmd2)
s=swap(s,'statut="Relais désactivé • les créations enregistrées restent disponibles."','statut="Relais non associé • ouvre Relais Termux et saisis ton code privé."')
s=swap(s,'cle_presente=true\n\t\tcarnet.etat.prochain=0','''cle_presente=true
		if statut.begins_with("Relais non associé"):statut="Code enregistré. Touche Relais Termux puis Vérifier."
		if not ancien_relais:carnet.etat.prochain=0''')
s=swap(s,'elif etat.libre and Time','elif etat.libre and not ancien_relais and Time')
s=swap(s,'statut="Relais inaccessible • ticket conservé, nouvelle lecture dans 30 s."','statut=a.erreur_relais121g(resultat,http)+" Ticket conservé."')
s=s.replace("installe le relais 117","installe le relais 121g")
out[DUO]=s.encode()
s=base[GAL].decode().replace('Copier le relais 117','Copier le relais 121g').replace('Le relais 117 prépare','Le relais 121g prépare')
s=swap(s,'\tlabo.activer(not labo.carnet.etat.libre)','''	if not labo.carnet.etat.libre:
		if not a.cle_i or labo.ancien_relais:
			relais()
			return
		if not labo.autorise() or not a.verifier.call() or a.surchauffe():return
	labo.activer(not labo.carnet.etat.libre)''')
s=section(s,'\tif labo.ancien_relais and','\tmaj()\n\nfunc relais', '''	labo.statut="Commande copiée. Colle-la dans Termux. Un relais compatible déjà actif sera reconnu."
''')
out[GAL]=s.encode()
s=base[B2].decode()
s=swap(s,'\tif not req and not donnees.file.is_empty() and donnees.auto:bouton', '''	if not req and libre:bouton("Relais Termux",a.afficher.bind(16))
	if not req and not donnees.file.is_empty() and donnees.auto:bouton''')
s=swap(s,'\t\tinterrompre("Relais associé indisponible ou signature invalide.")','''		annuler()
		etat.text=a.erreur_relais121g(resultat,http)
		actualiser()
		return
	if a.cle_i!=cle or not autorise() or not donnees.auto:
		annuler()''')
s=swap(s,'\tvar taille=2048\n\tvar j=JSON.new()', '''	if resultat!=OK or http==0:
		interrompre("Modèle 18770 inaccessible. Vérifie Chronos 70.")
		return
	var taille=2048
	var j=JSON.new()''')
out[B2]=s.encode()
s=base[LAB].decode().replace('Laboratoire 121f','Laboratoire 121g').replace('Alina 121f •','Alina 121g •')
s=section(s,'const INSTALL_I:=','var cle_i:=','')
s=section(s,'func options_i():','func copier_i():',local('relais.gdpart'))
s=section(s,'func associer_i():','func empreinte_i(',local('associer.gdpart'))
s=swap(s,'DisplayServer.clipboard_set(INSTALL_I)','DisplayServer.clipboard_set(duo117.COMMANDE)')
s=s.replace('bash ~/alina109i.sh','bash ~/alina121g.sh')
s=swap(s,'\tif DirAccess.remove_absolute(ProjectSettings.globalize_path(CLE_I))==OK:', '''	if is_instance_valid(duo117.requete) or not duo117.carnet.etat.ticket.is_empty():
		statut="Suspends l’atelier des compagnons ou attends la fin de la série."
		actualiser()
		return
	if DirAccess.remove_absolute(ProjectSettings.globalize_path(CLE_I))==OK:
		etat_relais121g=""
		if duo117.carnet.etat.libre:duo117.activer(false)
		duo117.cle_presente=false''')
s=swap(s,'\t\t\tbouton(actions,"Innovation",afficher.bind(21),"09685e")','''			bouton(actions,"Innovation",afficher.bind(21),"09685e")
			bouton(actions,"Leçons enregistrées",consulter121g)''')
s=swap(s,'Exporte avant le prochain combat ou l’arrêt de l’IA.', 'Retenir ou écarter inscrit ton avis dans Leçons enregistrées.')
s=swap(s,'\tneurones120.innovation.avis(numero,id,retenir)', '''	var innovation=neurones120.innovation
	if innovation.tour!=numero:return
	for f in innovation.idees:
		if f.id!=id or f.avis!="à examiner":continue
		var titre_l:="Combat %d • Innovation %s"%( [numero,"retenue" if retenir else "écartée"] )
		if not consigner121g(titre_l,"%s • %s • %s\\n%s\\n%s"%[f.zone,f.action,f.signal_jeu,f.plan,f.critere]):
			statut="Enregistrement impossible. Avis inchangé."
			actualiser()
			return
		innovation.avis(numero,id,retenir)
		statut="Avis enregistré dans le carnet local."
		break''')
s+=local('lecons.gdpart')
out[LAB]=s.encode()
CAT='ovni/Catalogue109.gd'
base[CAT]=original('109-Chronos.zip',CAT)
s=base[CAT].decode()
s=swap(s,'var stats: Dictionary = d.lecons','var precedent:Dictionary=d.lecons.duplicate(true)\n\tvar stats: Dictionary = d.lecons')
s=swap(s,'\tm.sauver()\n\tvar s :=','\tif not m.sauver():\n\t\td.revisions-=1\n\t\td.lecons=precedent\n\t\treturn "Leçon non enregistrée. Vérifie le stockage et la mémoire."\n\tvar s :=')
s=swap(s,'\tm.sauver()\n\treturn "Fiche ajoutée','\tif not m.sauver():\n\t\tm.d.creations.pop_back()\n\t\treturn "Fiche non enregistrée. Vérifie le stockage et la mémoire."\n\treturn "Fiche ajoutée')
out[CAT]=s.encode()
s=base[MEM].decode()
s=swap(s,'\treturn DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(chemin))==OK','''	var attendu:=texte.sha256_text()
	if FileAccess.get_sha256(tmp)!=attendu:return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(chemin))!=OK:return false
	return FileAccess.get_sha256(chemin)==attendu''')
out[MEM]=s.encode()
s=base[LEC].decode()
s=swap(s,'var resultats:={}', 'var resultats:={}\nvar sauvegarde121g:=""')
s=swap(s,'\t\t\tessais.text="Allures observées   %d / 3"%resultats.size()', '''			if resultats.size()==3 and sauvegarde121g=="" and a.has_method("consigner121g"):
				var mesures:="Vitesse et foulée au repos, à la marche et à la course"
				for vitesse in [0.,1.45,5.3]:mesures+="\\n%.2f m/s • %.2f"%resultats[vitesse]
				sauvegarde121g=" • enregistré" if a.consigner121g("Impératrice • trois allures",mesures) else " • non enregistré"
			essais.text="Allures observées   %d / 3"%resultats.size()+sauvegarde121g''')
s=swap(s,'if m is Dictionary and m.get("content") is String:texte.text="Alina • hypothèse à vérifier\\n\\n"+m.content.left(4500)','''if m is Dictionary and m.get("content") is String:
			var contenu:String=m.content.left(4500)
			var garde:bool=a.has_method("consigner121g") and a.consigner121g("Impératrice • hypothèse à vérifier",contenu)
			texte.text="Alina • hypothèse à vérifier"+(" • enregistrée" if garde else " • non enregistrée")+"\\n\\n"+contenu''')
out[LEC]=s.encode()
s=base[DIAG].decode().replace('CHRONOS 121f','CHRONOS 121g').replace('CHRONOS   /   121f','CHRONOS   /   121g')
for p,data in out.items():
    if p!=LEC:s=swap(s,h(base[p]),h(data))
s=swap(s,'if ok and DirAccess.rename_absolute(chemin+".tmp",chemin)==OK:return true','if ok and DirAccess.rename_absolute(chemin+".tmp",chemin)==OK:return FileAccess.get_sha256(chemin)==JSON.stringify(copie).sha256_text()')
s=swap(s,'func activer68(reparer:bool):','''func autre_menu121g()->bool:
	var chemin:String=get_script().resource_path
	return OS.has_feature("editor") and get_script().has_source_code() and FileAccess.file_exists(chemin) and FileAccess.get_sha256(chemin)!=get_script().source_code.sha256_text()

func activer68(reparer:bool):''')
s=swap(s,'\tif not verrou or reparer!=(raison!=OFF):return','''	if not verrou or reparer!=(raison!=OFF):return
	if autre_menu121g():
		etat.text="Le menu chargé diffère du disque. Ferme et rouvre le projet sans enregistrer. Guardian reste verrouillé."
		return''')
s=swap(s,'\tretablir68.visible=incident','''	retablir68.visible=incident
	if incident and autre_menu121g():
		position62.text="Menu différent sur le disque • ferme et rouvre le projet sans enregistrer les anciens scripts. Vérifie ensuite Guardian."
		retablir68.disabled=true
	else:retablir68.disabled=false''')
s=swap(s,'\tif FileAccess.file_exists(nom):\n\t\tstatut69.text="Déjà appris • /solutions"','''	if FileAccess.file_exists(nom):
		statut69.text="Leçon existante illisible. Original préservé."
		for l in lire84():
			if l.nom==cle+".json" and l.code==code and l.lang==langue:
				statut69.text="Déjà appris • /solutions"
				break''')
s=swap(s,'\tstatut69.text="Appris sur cet appareil • "+cle.left(12)+" • /solutions pour consulter"','''	statut69.text="Leçon non confirmée après relecture. Garde ton original."
	for l in lire84():
		if l.nom==cle+".json" and l.code==code and l.lang==langue:
			statut69.text="Appris sur cet appareil • "+cle.left(12)+" • /solutions pour consulter"
			break''')
out[DIAG]=s.encode()
diag=h(out[DIAG])
uid='121g-relais-'+diag[:12]
copies={LAB:'AtelierSecours109k-121g.dat',DIAG:'Secours109-D121g.dat',EXP:'Secours109-E121g.dat'}
for path,name in copies.items():out['ovni/'+name]=experience if path==EXP else out[path]
for script in ('AtelierSecours109k','RechercheSecours109g','Secours109'):
    path='ovni/'+script+'.gd'
    s=base[path].decode()
    start=s.index('[',s.index('const VERSIONS'))+1
    entry=json.JSONDecoder().raw_decode(s[start:].lstrip())[0]
    assert entry['id']==BASE
    entry.update(id=uid,version='121g',diag=diag)
    if script=='AtelierSecours109k':
        entry.update(sha=h(out[LAB]),source=copies[LAB])
    elif script=='Secours109':
        s=swap(s,'"121d","121e","121f"]','"121d","121e","121f","121g"]')
        s=swap(s,'const SOURCES := {','const EXP121G := "Experience121c.gd"\nconst EXP_SHA121G := "'+h(experience)+'"\nconst SOURCES := {\n  "'+diag+'": "'+copies[DIAG]+'",\n  EXP_SHA121G: "'+copies[EXP]+'",')
        s=swap(s,'if nom not in [AUTO,DIAG]','if nom not in [AUTO,DIAG,EXP121G]')
        s=swap(s,'\t\tif actuel==voulu:', '''		if actuel==voulu:
			if v.version=="121g" and v.diag==disque and empreinte(RACINE+EXP121G)!=EXP_SHA121G:
				return experience121g(v)''')
        s=s.replace('109 corrigée • ','Secours • ')
        s+=local('secours.gdpart')
    else:
        for i in (3,21,27):s=swap(s,f'VERSIONS[{i}]',f'VERSIONS[{i+1}]')
        s=swap(s,'if version.version in ["121d","121e","121f"]:','if version.version in ["121d","121e","121f","121g"]:')
    out[path]=(s[:start]+'\n  '+json.dumps(entry)+','+s[start:]).encode()
manifest=dict(id=uid,requires=[BASE],title='121g • Relais Termux, Guardian et leçons',summary='Ferme puis rouvre le projet sans enregistrer. Vérifie Guardian puis Laboratoire → Relais Termux → Réactiver tout.',entries=[])
archive=PACKS/'121g-Alina.zip'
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
