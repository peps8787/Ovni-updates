"""Construire sur le module 133, y compris les installations manuelles de ce module."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json
here=Path(__file__).resolve().parent
repo=here.parents[1]
files={p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'auto134').glob('*.gd'))}
entries=[dict(op='write',path=n,sha256=sha256(b).hexdigest()) for n,b in files.items()]
def patch(path,a,b):
    entries.append(dict(op='anchor',path=path,anchor=a,replacement=b))
def add(path,a,b):patch(path,a,a+'\n'+b)
with ZipFile(repo/'correctifs/133-Ahsoka.zip') as archive:
    dep=json.loads(archive.read("manifest.json"))["id"]
assert dep=='133-ahsoka-756fbb3a9e7e'
ext='atelier128/Extension.gd'
title='titre.text!="CHRONOS   /   133":\n\t\t\t\ttitre.text="CHRONOS   /   133"'
patch(ext,title,title.replace("133","134"))
add(ext,'add_child(preload("res://ahsoka133/Service.gd").new())','\tadd_child(preload("res://auto134/Ecole.gd").new())')
ex='examen127/Examen.gd'
patch(ex,'if g.get("studio131") and g.studio131.actif:\n\t\t\t\tcharge=g.studio131.demander', '''var formation=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
			if not demande130 and not commande130k and g.get("studio131") and g.studio131.actif and is_instance_valid(formation) and formation.pret():
				charge=formation.demande()
				etat=formation.etat
			elif g.get("studio131") and g.studio131.actif:
				charge=g.studio131.demander''')
add(ex,'contexte.fin_generation=d.choices[0].get("finish_reason","")','''	if contexte.has("compagnon134"):
		var formation=get_node_or_null("/root/BibliothequeAlina128/Ecole134")
		if is_instance_valid(formation) and contexte.fin_generation=="stop":
			formation.reponse(contexte.compagnon134,brut)
		etat="Essai des compagnons terminé" if contexte.fin_generation=="stop" else "Essai interrompu"
		contexte={}
		prochain=int(Time.get_unix_time_from_system())+2
		return''')
serv='ahsoka133/Service.gd'
patch(serv,'alliee.jouer(c,dt)','''var ecole=get_parent().get_node_or_null("Ecole134")
	var avant=alliee.metres
	if ecole:alliee.programme=ecole.code("Ahsoka")
	alliee.jouer(c,dt)
	if ecole and alliee.programme:ecole.noter_pas("Ahsoka",alliee,alliee.metres-avant)''')
al='ahsoka133/Alliee.gd'
add(al,'var blocages=0','''const Programme=preload("res://auto134/Programme.gd")
var programme={}
var consigne=""

func portee134():
	return programme.get("distance",16.4)*.1''')
patch(al,'if p.distance_to(u.global_position)<1.36:but=p','''consigne=""
		if programme:
			consigne=Programme.decider(Programme.regles(programme,"Ahsoka"),c.vie,distance,p.distance_to(u.global_position),repetitions>3)
			var cote=1. if programme.flanc=="droite" else -1.
			if programme.approche=="alternee" and int(duree/1.5)%2:cote=-cote
			if consigne=="flanc":but=p+face.rotated(Vector3.UP,cote*1.1)*1.6
			elif consigne=="suivre":but=chef
			elif consigne=="couvrir":but=chef+vers*minf(1.3,chef.distance_to(u.global_position)*.55)
			elif consigne=="frapper":but=p if p.distance_to(u.global_position)<1.22 else u.global_position-face*.85
			elif consigne=="approcher":
				var angle=0. if programme.approche=="directe" else cote*.48
				but=u.global_position-vers.rotated(Vector3.UP,angle)*.74
				if chef.distance_to(u.global_position)>5.:but=chef+vers.rotated(Vector3.UP,angle*.35)*4.65
		elif p.distance_to(u.global_position)<1.36:but=p''')
add(al,'vitesse=6.4 if distance>5. else (4.8 if cible else 3.8)','\tif programme and distance<=5.:vitesse=1.25+.65*programme.vitesse')
patch(al,'if cadence<=0. and global_position.distance_to(cible.global_position)<1.64:', '''if cadence<=0. and global_position.distance_to(cible.global_position)<=portee134() and (not programme or consigne in ["frapper","couvrir"]):''')
patch(al,'cadence=.63\n\t\t\tmain=1-main','''cadence=programme.get("tempo",6.3)*.1
			var choix=programme.get("main","alternance")
			main=1-main if choix=="alternance" else int(choix=="droite")''')
patch(al,'geste+=minf(dt,.04)/.46','geste+=minf(dt,.04)/(programme.get("coupe",46)*.01)')
patch(al,'"main":main,"hauteur":hauteur','"main":main,"hauteur":hauteur,"code":programme')
rig='ahsoka133/Corps.gd'
add(rig,'var vitesse=etat.get("vitesse",0.)','\tvar code=etat.get("code",{})')
patch(rig,'dt*clampf(vitesse*3.35,5.,15.)','dt*code.get("rythme",100)*.01*clampf(vitesse*3.35,5.,15.)')
patch(rig,'*k)*.96+.12*attaque','*k)*deg_to_rad(code.get("genou",55))+.12*attaque')
patch(rig,'-.62*foul-.40*plie','-deg_to_rad(code.get("pas",35.5))*foul-.40*plie')
patch(rig,'var balaye=cos(PI*frappe)','var balaye=cos(PI*frappe)*code.get("elan",100)*.01')
# Les acteurs propriétaires de leurs fichiers protègent leurs scripts avec Guardian.
# Poser les consignes via la liaison existante et restaurer ses anciennes références.
duo='atelier131/Compagnons.gd'
add(duo,'if is_instance_valid(n) and is_same(n.plan.regles,item.pose):n.plan.regles=item.initial',
    '\t\tif is_instance_valid(n) and item.has("gestes") and is_same(n.plan.gestes,item.auto):n.plan.gestes=item.gestes')
patch(duo,'func _physics_process(dt):','''var ecole_active=false

func ordonner134(n,action,code,soin):
	var cle=n.get_instance_id()
	if not anciens.has(cle):anciens[cle]={"lien":weakref(n),"initial":n.plan.regles}
	var item=anciens[cle]
	if not item.has("gestes"):
		item.gestes=n.plan.gestes
		item.auto=item.gestes.duplicate()
		n.plan.gestes=item.auto
	item.auto.tir=preload("res://auto134/Programme.gd").geste(code,"Tir")
	item.auto.marche=preload("res://auto134/Programme.gd").geste(code,"Marche")
	if soin:item.auto.repos=preload("res://auto134/Programme.gd").geste(code,"Soin")
	elif item.gestes.has("repos"):item.auto.repos=item.gestes.repos
	else:item.auto.erase("repos")
	item.pose={"toujours":{"nom":"Alina • auto","faire":action,"vitesse":code.vitesse}}
	n.plan.regles=item.pose

func _physics_process(dt):
	var ecole=get_parent().get_node_or_null("Ecole134")
	if ecole and ecole.en_combat():
		if not ecole_active:restaurer()
		ecole_active=true
		return
	if ecole_active:
		restaurer()
		ecole_active=false''')
# Les ordres de la galerie tactique et ceux de la vue libre passent par agir().
part='atelier128/Partie.gd'
patch(part,'func agir(u):','''func aide134(u):
	var partenaire=null
	var manque=0
	for v in unites:
		if v==u or not actif(v) or v.camp!=u.camp:continue
		var perte=effectif(v)*v.profil[0]-v.pv
		if perte>manque:
			manque=perte
			partenaire=v
	if not partenaire:return false
	if u.case.distance_to(partenaire.case)>2 or not voir(u.case,partenaire.case):
		return avancer(u,partenaire.case)
	partenaire.pv+=1
	essais.append({"groupe":u.id,"tour":tour,"soin":1,"pour":partenaire.nom})
	return true

func agir(u):''')
patch(part,'''			1:
				if cible:avancer(u,cible.case)
				return''','''			1:
				if cible and peut_tirer(u,cible):tirer(u,cible)
				elif cible:avancer(u,cible.case)
				return''')
patch(part,'''			3:
				if cible and peut_tirer(u,cible):tirer(u,cible)
				return''','''			3:
				if cible and peut_tirer(u,cible):tirer(u,cible)
				elif cible:avancer(u,cible.case)
				return
			7:
				if aide134(u):return''')
patch(part,'''	if u.role=="soutien":
		for v in unites:
			if actif(v) and v.camp==u.camp and u.case.distance_to(v.case)<=2 and v.pv<effectif(v)*v.profil[0]:
				v.pv+=1
				return''','''	if u.role=="soutien" and aide134(u):return''')
patch('atelier131/Projet.gd','"suivre":5,"agir":6','"suivre":5,"agir":6,"soigner":7')
patch('atelier131/Projet.gd','test.choix>6:return {"erreur":"Décision hors de 0 à 6','test.choix>7:return {"erreur":"Décision hors de 0 à 7')
lang='atelier131/Langue.gd'
patch(lang,'action ::= [0-6]','action ::= [0-7]')
patch(lang,'5 suivre 6 agir.','5 suivre 6 agir 7 soigner.')
patch(lang,'"tirer" | "suivre" | "agir"','"tirer" | "suivre" | "agir" | "soigner"')
patch(lang,'Actions suivre, approcher, tirer, reculer, agir, attendre.','Actions suivre, approcher, tirer, reculer, agir, attendre, soigner. Pour aider le joueur, avance puis tire à portée et soigne les blessés. Évite une attente permanente.')
assert all(e.get("anchor")!=e.get("replacement") for e in entries if e['op']=='anchor')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='134-auto-'+key,title='134 • Mes compagnons en automatique',summary='Alina crée et teste les programmes de combat. Rouvre Godot puis Mes compagnons → Ahsoka • Auto.',requires=[dep],entries=entries)
dest=repo/'correctifs/134-Compagnons.zip'
with ZipFile(dest,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    for n,b in files.items():archive.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
print(manifest['id'],dep)
