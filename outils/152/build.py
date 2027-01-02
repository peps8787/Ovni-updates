from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

root=Path(__file__).resolve().parents[2]
packs=root/"correctifs"
ref="ecd7e474a235e0468b7b970829d92e8a79409b77"
digest=sha256((root/"docs/alina152.sh").read_bytes()).hexdigest()
assert digest=="3d8613866b9cac225e2293a17b0065de008888e153a7f3c5af47052d56793125"
op='preload("res://iska/Operation152.gd")'

def plage(s):
    s=s.replace('151c','152').replace('[3,7]','[3,7,8]')
    s=s.replace('	if p.size()==3:return true','''	if p.size()==3:return true
	if p.size()==8 and not Op152.valide(self,p.get("operation")):return false''')
    s=s.replace('	return entiers148(a)','	if p.has("operation"):a.append(p.operation)\n	return entiers148(a)')
    s=s.replace('			essayer148(r.plan)','''			if not r.plan.has("operation"):
				fin147("Relais 152 nécessaire • Copier 120B")
				return
			essayer148(r.plan)''')
    s=s.replace('var fixes148','const Op152='+op+'\nvar fixes148')
    s=s.replace('	terrain148=[]','''	if not local150 and disponible147():fixes148=fixes148.slice(base.chars_debut)
	terrain148=[]''')
    s=s.replace('	if not placer148(p.abris,fixes148):','''	var fixes=fixes148
	if p.has("operation"):
		p.operation=entiers148(p.operation)
		fixes=fixes148+Op152.sol(p.operation,fixes148,[])
		var cible=p.operation[0]
		fixes.append(AABB(Vector3(cible[0]-2,-.3,cible[1]-2),Vector3(4,3,4)))
	if not placer148(p.abris,fixes):''')
    s=s.replace('	for z in range(-29,15):','''	if not simulation.deploiement_ok or (p.has("operation") and not simulation.libre(simulation.POSTE,.6)):
		conclure148(1,"Déploiement bloqué")
		return
	for z in range(-29,15):''')
    s=s.replace('		if not simulation.libre(s.pos,.36):','		if s.vague>=0 and not simulation.libre(s.pos,.36):')
    s=s.replace('func afficher148(projet):','''func afficher148(projet,combat=false):
	var campagne=projet.has("operation")
	$Littoral.visible=not campagne
	armee.visible=not campagne
	fx.visible=not campagne or combat''')
    s=s.replace('afficher148(plan147 if test147 else {})','afficher148(plan147 if test147 else {},true)')
    s=s.replace('	var pieces=[]','''	var pieces=[]
	var terrain=null
	if campagne:
		terrain=preload("res://iska/Front146.gd").new()
		terrain.plan=projet
		terrain.reunir(armee)
		Op152.sol(projet.operation,terrain.obstacles.slice(0,4),pieces)''')
    s=s.replace('	add_child(relief148)','	add_child(relief148)\n	if campagne and not combat:Op152.apercu(relief148,terrain)')
    s=s.replace('	var b=projet.abris[0]','''	if projet.has("operation"):
		cadrer(0)
		centre=Vector3(0,0,-7)
		distance=86.
		elevation=1.08
		lacet=0.
		placer()
		return
	var b=projet.abris[0]''')
    s=s.replace('	var g=p.get("groupes"','	if plan147.has("operation"):p.operation=entiers148(plan147.operation)\n	var g=p.get("groupes"')
    s=s.replace('	return doc\n','''	if p.has("operation"):
		doc.carte=p.nom
		doc.legende.objectif_xz=p.operation[0].slice(0,2)
		doc.legende.renfort="Arrivée anticipée dès %d pertes"%p.operation[5][5]
		doc.legende.operation="Mission [x,z,KO,tenue,durée,chars,biome], 4 formations, flotte, 8 rangées de terrain"
	return doc
''')
    s=s.replace('"titre":"titre"','"operation":"carte ou déploiement","titre":"titre"')
    s=s.replace('if plan147.intention:note148.text+', 'if plan147.has("operation"):note148.text=plan147.nom+" • %d KO • %d chars • tenir %d s"%[plan147.operation[0][2],plan147.operation[0][5],plan147.operation[0][3]]\n		if plan147.intention:note148.text+')
    return s.replace('if not local150 and disponible147():fixes148','if distant152:fixes148').replace('func preparer150():','func preparer150(distant152=false):').replace('	preparer150()\n	suivant148()','	preparer150(true)\n	suivant148()')

def front(s):
    s=s.replace('const POSTE','var deploiement_ok=true\nvar POSTE')
    a=s.index('	# Demi-largeurs')
    b=s.index('	chars_debut=',a)
    s=s[:a]+'	if plan.has("operation"):\n		POSTE=Vector3(plan.operation[0][0],0,plan.operation[0][1])\n	else:\n'+''.join('	'+line for line in s[a:b].splitlines(True))+s[b:]
    s=s.replace('	for b in plan.get("abris",[]):','	if plan.has("operation"):obstacles.append_array('+op+'.sol(plan.operation,obstacles,[]))\n	for b in plan.get("abris",[]):')
    return s.replace('	vague()\n\nfunc case_libre','	if plan.has("operation"):deploiement_ok='+op+'.deployer(self,plan.operation)\n	vague()\n\nfunc case_libre')

def flotte(s):
    s=s.replace('	var axe=plan.vagues','''	if plan.has("operation"):
		var n=plan.operation[5][0]
		var choix=[0,1,2,3]
		var suite=[]
		for facteur in [6,2,1,1]:
			suite.append(choix.pop_at(floori(float(n)/facteur)))
			n=n%facteur
		return suite
	var axe=plan.vagues''')
    s=s.replace('dès 24 pertes','dès %d pertes').replace('plan.renfort,NOMS','plan.renfort,plan.operation[5][5] if plan.has("operation") else 24,NOMS')
    s=s.replace('		for x in [15.,19.,23.,27.]:','''		var cible=f.plan.operation[5][(3 if renfort else 1)+(1 if cote>0 else 0)] if f.plan.has("operation") else 0
		for x in ([cible,15.,19.,23.,27.] if cible else [15.,19.,23.,27.]):''')
    s=s.replace('				for ennemi','				if cible:score+=absf(x-cible)*3.\n				for ennemi')
    s=s.replace('Vector3.UP*(6. if renfort else 8.)','Vector3.UP*(f.plan.operation[5][6] if cible else (6. if renfort else 8.))')
    return s.replace('f.pertes>=24','f.pertes>=(f.plan.operation[5][5] if f.plan.has("operation") else 24)')

def mission(s):
    s=s.replace('const Duree','var tenue=4.\nvar Duree').replace('Front.POSTE','front.POSTE')
    s=s.replace('	front.reunir(armee)','''	front.reunir(armee)
	if front.plan.has("operation"):
		tenue=float(front.plan.operation[0][3])
		Duree=float(front.plan.operation[0][4])''')
    s=s.replace('func pret():','''func pret():
	if front.plan.has("operation"):
		var but=front.plan.operation[0]
		return front.morts>=but[2] and front.chars.count(0)>=but[5]''')
    return s.replace('capture=minf(4.,','capture=minf(tenue,').replace('capture>=3.999','capture>=tenue-.001').replace('Vector2(position_pilote.x,position_pilote.z-front.POSTE.z)','Vector2(position_pilote.x-front.POSTE.x,position_pilote.z-front.POSTE.z)')

def viseur(s):
    return s.replace('func objectif():','''func objectif():
	if m.front.plan.has("operation"):
		var but=m.front.plan.operation[0]
		if not m.pret():return "KO %d/%d   •   AAT %d/%d"%[m.front.morts,but[2],m.front.chars.count(0),but[5]]
		return "Poste • %d m • tenir %.1f s"%[ceili(m.distance_poste()),m.tenue-m.capture]''').replace('m.capture/4.','m.capture/m.tenue')

def modeles(s):
    return s.replace('f7a19ad3a6f08a9f9d499a34b4ad2e6e5c07a64a',ref).replace('3b965d59aba63ac6e014650d02170f73aeeb5e9f1fecafd75800349c92b34c40',digest).replace("151c","152")

def journal(s):
    return s.replace('+" Objectif au nord, en (0, −29)."','+(" Poste (%d, %d) • %d KO • tenir %d s • limite %d s • %d AAT"%plan.operation[0].slice(0,6) if plan.has("operation") else " Objectif au nord, en (0, −29).")')

def atelier(s):
    s=plage(s)
    s=s.replace('func afficher148(projet,combat=false):','var carte152=null\n\nfunc afficher148(projet,combat=false):\n	carte152=null\n	interface.queue_redraw()')
    s=s.replace('if campagne and not combat:Op152.apercu(relief148,terrain)','''if campagne and not combat:
		carte152=terrain
		Op152.apercu(relief148,terrain)''')
    s=s.replace('Alina • je prépare la plage hors ligne','Création 120B • inventer une carte et sa mission').replace('Alina aménage la plage, écrit les ordres et teste trois vagues dans le jeu.', 'Le 120B crée le terrain, la mission, les formations et les vols.').replace('Plage lue • %d obstacles','Terrain • %d obstacles').replace('Retour à la plage','Retour à la carte')
    return s.replace('if p.size()==8 and not Op152.valide(self,p.get("operation"))','if (p.size()==8 or p.has("operation")) and not Op152.valide(self,p.get("operation"))')

def observateur(s):
    return s.replace('	var cam=monde.cam','''	var cam=monde.cam
	if monde.carte152:
		var f=monde.carte152
		for u in f.tous:
			if u.vague<0:continue
			point(cam.unproject_position(u.initiale),BLEU if u.allie else ROUGE,2.4)
		var cible=cam.unproject_position(f.POSTE)
		draw_arc(cible,14,0,TAU,32,OR,3)
		texte(cible+Vector2(18,5),"POSTE",16,OR)
		plaque(24,105,227,132)
		texte(Vector2(40,132),"DÉPLOIEMENT",16,OR)
		texte(Vector2(40,163),"157 au sol",17,BLEU)
		texte(Vector2(40,192),"46 en transport",17,BLEU)
		texte(Vector2(40,220),"350 adversaires",17,ROUGE)
		return''').replace('"ISKA   /   PLAGE DE NACRE",19','monde.carte152.plan.nom.left(21) if monde.carte152 else "ISKA   /   PLAGE DE NACRE",19')

files={}
entries=[]
for name,archive,adapt in [('Plage','151c-Iska-120B',atelier),('Observateur','151a-Creation-Iska',observateur),('Modeles','151c-Iska-120B',modeles),('Front146','151-Flotte-Iska',front),('Mission146','151-Flotte-Iska',mission),('Flotte151','151-Flotte-Iska',flotte),('Direction150','151-Flotte-Iska',journal),('Viseur146','149-Iska-Escouade',viseur)]:
    path=('auto134/' if name=='Modeles' else 'iska/')+name+'.gd'
    payload="payloads/"+path+".bin"
    with ZipFile(packs/(archive+'.zip')) as z:
        if not entries:parent=json.loads(z.read('manifest.json'))['id']
        data=z.read(payload)
    old=sha256(data).hexdigest()
    files[payload]=adapt(data.decode()).encode()
    assert files[payload]!=data
    entries.append(dict(path=path,op='legacy',old=old,normalized=old,new=sha256(files[payload]).hexdigest()))
data=Path(__file__).with_name('Operation152.gd').read_bytes()
files['payloads/iska/Operation152.gd.bin']=data
entries.append(dict(path='iska/Operation152.gd',op='write',sha256=sha256(data).hexdigest()))
manifest=dict(id='152-iska-'+sha256(b''.join(files.values())).hexdigest()[:12],requires=[parent],entries=entries,
              title='152 • Cartes et missions du 120B',summary='Relais 152 via Copier 120B. Terrain, objectifs, formations et flotte.')
files['manifest.json']=json.dumps(manifest,ensure_ascii=False).encode()
with ZipFile(packs/'152-Iska-Operation.zip','w') as z:
    for nom,data in files.items():
        z.writestr(ZipInfo(nom),data,compress_type=ZIP_DEFLATED)
