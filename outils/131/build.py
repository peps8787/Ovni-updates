"""Construit le module autonome sur 130L, sans jeu ni journaux personnels."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json

here=Path(__file__).resolve().parent
repo=here.parents[1]
patches=repo/'correctifs'
prev=patches/'130l-Fond-Temple.zip'
assert sha256(prev.read_bytes()).hexdigest()=='681fb4efebd4e62c3d77a3e3b46dd9d03c98642cc5c6a56056bcd0c359df702b'
with ZipFile(prev) as z:dep=json.loads(z.read('manifest.json'))['id']
files={p.relative_to(here).as_posix():p.read_bytes() for p in sorted((here/'atelier131').glob('*.gd'))}
entries=[dict(op='write',path=n,sha256=sha256(b).hexdigest()) for n,b in files.items()]
def patch(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path,anchor=anchor,replacement=replacement))

gal='atelier128/Galerie.gd'
vue='atelier128/Vue.gd'
jeu='examen127/Examen.gd'
vm='atelier128/Programme.gd'
ext='atelier128/Extension.gd'
patch("memoire129/Vue.gd","message.text=h.relire_export(a.memoire,path)", """message.text=h.relire_export(a.memoire,path)
	var examen=get_node_or_null("/root/ExamenLibre127")
	if is_instance_valid(examen) and examen.g.get("studio131"):examen.g.studio131.imports+=1""")
patch("atelier128/Rayon.gd",'ui.bouton(barre,"Copier 0,5B",copier130h)','# Le studio demande le profil 1,5B.')
patch(vm,'const LECTURES=["tour",','const LECTURES=["leader","tour",')
patch(vm,'elif op in OPERATIONS:\n\t\t\tif niveau<2:', '''elif op=="choix":
			if niveau<3:return "Choix attend une condition et deux résultats."
			niveau-=2
		elif op in OPERATIONS:
			if niveau<2:''')
patch(vm,'var valeurs={"tour":j.tour,','var valeurs={"leader":ceili(h.case.distance_to(j.heros.case)),"tour":j.tour,')
patch(vm,'elif op in OPERATIONS:\n\t\t\tvar b=pile.pop_back()', '''elif op=="choix":
			var non=pile.pop_back()
			var oui=pile.pop_back()
			var condition=pile.pop_back()
			pile.append(oui if condition else non)
		elif op in OPERATIONS:
			var b=pile.pop_back()''')
patch(gal,'var index_lecture=0','''var index_lecture=0
var studio131=preload("res://atelier131/Studio.gd").new()''')
patch(gal,'super.ranger(ev)','''super.ranger(ev)
	studio131.relire(ev)
	if ev.get("studio131") and not ev.has("erreur"):
		refus=""
		precedent=""
		reflexion={}''')
patch(gal,'func recevoir(brut,now,contexte={}):','''func recevoir(brut,now,contexte={}):
	if contexte.has("atelier131"):return studio131.recevoir(self,brut,now,contexte)''')
patch(gal,'doc.essais_3d=mesures.libres','''doc.essais_3d=mesures.libres
	doc.atelier131={"phase":studio131.phase,"lecons":studio131.lecons,"banc":studio131.trace,"comparaison":studio131.comparaison,"combat":studio131.combat,"programmes_du_temple":studio131.temple,"actif":studio131.actif}
	doc.format="Examen-Alina-131"''')
patch(jeu,'1:erreur=req.request("http://127.0.0.1:18770/health")','''1:erreur=req.request("http://127.0.0.1:18770/health")
		3:erreur=req.request("http://127.0.0.1:18770/v1/models")''')
patch(jeu,'["relais 18771","modèle 18770","création 18770"][phase]', '["relais 18771","modèle 18770","création 18770","profil 18770"][phase]')
patch(jeu,'\t\tlancer(2)\n\t\treturn\n\tassociation=""','''		lancer(3 if g.get("studio131") and g.studio131.actif else 2)
		return
	if phase==3:
		if not g.studio131.profil(d):
			echec("Qwen 1,5B requis • Bibliothèque 3D → Copier 1,5B")
			return
		lancer(2)
		return
	association=""''')
patch(jeu,'if demande130 and g.has_method("normaliser130d"):', '''if g.get("studio131") and g.studio131.actif:
				charge=g.studio131.demander(g,demande130,{"combats":recents,"lecons":lecons.slice(-5)})
				etat="Alina travaille • "+str(g.studio131.phase)
			elif demande130 and g.has_method("normaliser130d"):''')
patch(jeu,'if vue.visible:\n\t\tif commande130k', '''if contexte.has("atelier131"):
		etat=g.studio131.resume
		if vue.visible:
			if not vue.partie and not vue.get("immersion") and not g.refus and g.studio131.dernier and g.active==g.studio131.dernier and vue.retour.text.is_empty():vue.derniere()
			elif not vue.partie and not vue.get("immersion"):vue.rafraichir()
		commande130k=false
		return
	if vue.visible:
		if commande130k''')
patch(jeu,'if now<g.prochaine and not forcer130:', '''if now<g.prochaine and not forcer130:
		if g.get("studio131") and g.studio131.actif and g.studio131.resume:
			etat=g.studio131.resume+" • reprise dans %d s"%(g.prochaine-now)
			return''')
patch(jeu,'if phase==0 and (http==0 or http in [408,429,502,503,504]):', '''if phase==2 and contexte.has("atelier131") and resultat==OK and http==400:
			etat="Format refusé par le modèle • nouvel essai sans grammaire"
			g.studio131.secours=true
			if commande130k:
				demande130=true
				forcer130=true
			annuler()
			prochain=int(Time.get_unix_time_from_system())+20
			return
		if phase==0 and (http==0 or http in [408,429,502,503,504]):''')
patch(jeu,'if not d.get("choices") is Array or not d.choices or not d.choices[0] is Dictionary or not d.choices[0].get("message") is Dictionary or not d.choices[0].message.get("content") is String:', '''if not d.get("choices") is Array or not d.choices or not d.choices[0] is Dictionary or not d.choices[0].get("message") is Dictionary or not d.choices[0].message.get("content") is String or d.choices[0].message.content.length()>48000:''')
patch(ext,'add_child(preload("res://atelier128/Postes130j.gd").new())','''add_child(preload("res://atelier128/Postes130j.gd").new())
	add_child(preload("res://atelier131/Compagnons.gd").new())
	add_child(preload("res://atelier131/Reactions.gd").new())''')
title='''titre.text!="CHRONOS   /   130L":
				titre.text="CHRONOS   /   130L"'''
patch(ext,title,title.replace('130L','131'))
patch(vue,'bouton(choix.get_parent(),"Demander une carte",service.demander130)','''lancer131=bouton(choix.get_parent(),"Créer de zéro",service.demander130,true)''')
patch(vue,'var libre130\n','''var libre130
var lancer131

func changer131():
	if not service.autorise() or not service.diag.verifier68() or partie or immersion:return
	service.annuler()
	service.demande130=false
	service.forcer130=false
	if g.noter({"type":"option131","actif":not g.studio131.actif,"prochaine":0}):
		service.prochain=0
		service.etat="Création autonome" if g.studio131.actif else "Atelier classique"
		rafraichir()
''')
patch(vue,'super.actualiser_etat()', '''super.actualiser_etat()
	lancer131.disabled=partie!=null or immersion!=null or g.pause
	lancer131.text="Créer de zéro" if g.studio131.actif else "Demander une carte"''')
patch(vue,'var p=carte.p\n\tif onglet==1 and g.reflexion:', '''var p=carte.p
	if onglet==1 and not partie:
		var studio=g.studio131
		var section131=VBoxContainer.new()
		pouvoirs.add_child(section131)
		pouvoirs.move_child(section131,0)
		bouton(section131,"Création libre • "+("ON" if studio.actif else "OFF"),changer131,true)
		texte(section131,studio.resume if studio.resume else "Alina dessine le terrain, programme les compagnons puis teste sa mission sur copie.",17,"85ebd5")
		if studio.comparaison:
			texte(section131,"Missions réussies sur 3 essais fixes • avant %d • après %d"%[studio.comparaison.avant,studio.comparaison.apres],17,"85ebd5")
		if studio.combat:
			texte(section131,"Mémoire • %d combats détaillés • %d observations reliées à une décision"%[studio.combat.archives,studio.combat.exemples],17)
		if studio.temple:texte(section131,"Conduites du Temple • "+", ".join(studio.temple.keys()),17)
		for s in studio.lecons.slice(-3):texte(section131,"• "+s,16,"ffcf7e")
		if p.version:
			for id in p.objets:
				var o=p.objets[id]
				if o.get("conduite"):
					texte(section131,o.nom+"   /   "+" ".join(o.conduite),16,"a9c5ff")
					if o.get("talent"):texte(section131,o.talent.nom+"   /   "+" ".join(o.talent.programme),16)
	if onglet==1 and g.reflexion:''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='131-studio-'+key,title='131 • Création autonome d’Alina',
 summary='Carte de zéro, programmation des compagnons, tests sur copie et correction des erreurs. Rouvre Godot.',
 requires=[dep],entries=entries)
patchfile=patches/'131-Studio-Alina.zip'
with ZipFile(patchfile,'w') as archive:
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
    for n,b in files.items():archive.writestr(ZipInfo('payloads/'+n+'.bin'),b,compress_type=ZIP_DEFLATED)
with ZipFile(patchfile) as archive:assert not archive.testzip()
print(manifest['id'],sha256(patchfile.read_bytes()).hexdigest())
