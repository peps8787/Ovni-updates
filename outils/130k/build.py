"""Construire le correctif commun aux deux branches depuis la racine du dépôt."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo

entries, payloads = [], {}
for name in ['Parvis', 'Cartes', 'Reflexion']:
    path = 'temple130k/' + name + '.gd'
    data = Path(__file__).with_name(name+'.gd').read_bytes()
    payloads['payloads/'+path+'.bin'] = data
    entries.append(dict(op='write', path=path, sha256=sha256(data).hexdigest()))

def patch(path, anchor, replacement):
    entries.append(dict(op='anchor', path=path, anchor=anchor, replacement=replacement))

op='origine119/play/Operation.gd'
bis='v188bis/Mission.gd'
siege='origine119/temple93/Siege.gd'
# Le chargement progressif peut mettre les gardes du hall en veille à 44 m.
# Les acteurs du duel combattent encore dehors à cette distance.
patch('origine119/OVNI_Grace_Temple.gd','if u is Node3D and u.get("indoor")==true: _dormir(u)','''if u is Node3D and u.get("indoor")==true:
					if operation.original123i and is_instance_valid(operation.parvis123g) and not operation.gagne123g:
						if u==operation.parvis123g.boss or u.has_meta("escorte_anakin") or u.has_meta("equipe123n"):continue
					_dormir(u)''')
patch(op,'var parvis123g\n','var renforts130k=preload("res://temple130k/Parvis.gd").new()\nvar parvis123g\n')
patch(op,'if game.challenge and temple121k() and not has_method("construire_bis") and not gagne123g:',
      'if (game.challenge or original123i) and temple121k() and not has_method("construire_bis") and not gagne123g:')
patch(op,'''if not is_instance_valid(parvis123g) and (entered or (stage>=2 and pos123.z<=47.)):
			if original123i and battle and not battle.flotte126h.pret():
				objective="Repousse les renforts du Temple"
				return''','''var sommet130k:bool=original123i and absf(pos123.x)<=21. and pos123.z<=48.
		if not is_instance_valid(parvis123g) and (entered or sommet130k or (stage>=2 and pos123.z<=47.)):''')
patch(op,'if not parvis123g.vaincu():','''if original123i:renforts130k.avancer(self,dt)
			if not parvis123g.vaincu():''')
patch(op,'parvis123g.finir(true)','''if original123i and renforts130k.attendre(self):return
			parvis123g.finir(true)''')
patch(op,'original123i and entered and (not game.challenge or gagne123g) and zone121k(game.walker.position)',
      'original123i and entered and gagne123g and renforts130k.terminee and zone121k(game.walker.position)')
patch(op,'''if u.health<=0. or u.allied or u.escaped or u.get("deserting")==true or u.has_meta("fuite93"):continue
		if u not in garnison and not zone121k(u.position):continue''','''if not renforts130k.menace(self,u):continue
		if u not in garnison and not zone121k(u.position):
			if not original123i:continue
			if u not in units and (u.story_survival() or (u.position.z>79.5 and not u.get("deploying"))):continue''')
# Recalculer le cap si la même marche reste encombrée.
patch('origine119/powers/Actions.gd','g.running=direction.length()>6. or command_ai.assaults.has(g.index)','''if not g.allied and g.has_meta("assaut130k") and not g.deserting and g.position.z>48.:
		var dernier:Vector3=g.get_meta("avance130k",g.position)
		if age>=float(g.get_meta("sonde130k",0.)):
			if g.has_meta("avance130k") and dernier.z-g.position.z<.45:
				var signe:=1. if g.index%2==0 else -1.
				if absf(g.position.x)>7.:signe=-signf(g.position.x)
				g.set_meta("detour130k",Vector3(signe*3.,0.,-.45))
				g.set_meta("jusque130k",age+.65)
			g.set_meta("avance130k",g.position)
			g.set_meta("sonde130k",age+1.25)
		if age<float(g.get_meta("jusque130k",0.)):direction=g.get_meta("detour130k")
	g.running=direction.length()>6. or command_ai.assaults.has(g.index)''')
patch(op,'var gagne123g:=false','''var poursuite130k:=false
var gagne123g:=false''')
patch(op,'if not zone121k(p):\n\t\tif stage<8:return false','''if not zone121k(p):
		if original123i and poursuite130k:
			var reste130k:=defense121k()
			if reste130k.reste>0:
				destination=reste130k.but
				waypoint=destination
				marker.position=destination+Vector3.UP*2.3
				marker.text="GARDE • %d m"%ceili(p.distance_to(destination))
				objective="Temple • ennemis restants • %d"%reste130k.reste
				return true
		if stage<8 and not poursuite130k:return false''')
patch(op,'objective="Hangar • ennemis restants • %d"%etat.reste','''if original123i:poursuite130k=true
		destination=etat.but
		waypoint=destination
		objective=("Temple • ennemis restants • %d" if original123i else "Hangar • ennemis restants • %d")%etat.reste''')
patch(op,'if is_instance_valid(duel121l):duel121l.finir(true)','''if original123i or has_method("construire_bis"):renforts130k.retraite(self)
		if is_instance_valid(duel121l):duel121l.finir(true)''')
patch(siege,'20 if op.original123i else 12','32 if op.original123i else 12')
patch(siege,'24 if op.original123i else 12','36 if op.original123i else 12')
patch(op,'garnison.size()<(24 if original123i else 12)','garnison.size()<(36 if original123i else 12)')
# Réagir à la percée sans rendre invulnérable la garnison visible au fond.
patch(bis,'const RESERVE:=40','''const FOND130K:=48
const RESERVE:=40+FOND130K
var secteur130k:=0''')
patch(bis,'u.attend=attendre','''u.attend=attendre
	if attendre and section==2:u.hide()''')
patch(bis,'''if stage==3 and not restants and not conversion_temporaire():''','''# Franchir la deuxième cloison déclenche aussi la défense des galeries.
	if stage==3 and ((not restants and not conversion_temporaire()) or p.z<=-49.):''')
patch(bis,'''if u.attend and u.get_meta("section_bis")==2:
			u.attend=false''','''if u.attend and u.get_meta("section_bis")==2:
			u.attend=false
			u.show()''')
patch(bis,'manque=mini(manque,reserve_bis)\n\tfor cote in [1,0]:','''manque=mini(manque,reserve_bis)
	# Les places alternent entre les trois axes, du fond vers la nef.
	# On ne consomme la réserve qu'après avoir trouvé une case accessible et libre.
	if reserve_bis>RESERVE-FOND130K-AVANCE:
		manque=mini(8,mini(manque,reserve_bis-(RESERVE-FOND130K-AVANCE)))
		var origine130k:=secteur130k
		for i in 84:
			if manque<=0:break
			var n:=posmod(origine130k+i,84)
			var x:int=[-28,0,28][n%3]+[-5,5,-2,2][floori(n/3.)%4]
			var cle:=Vector2i(x,-99+floori(n/12.)*5)
			if trajets.reseau.is_point_solid(cle):continue
			var but:Vector3=trajets.point(cle)
			if not poste_libre(but) or trajets.chemin(but,Vector3(0,0,-18)).is_empty():continue
			defenseur(but,2,false)
			secteur130k=(n+1)%84
			manque-=1
			reserve_bis-=1
		rappels+=1
		cadence=2.2
		return
	for cote in [1,0]:''')
# Ne pas réutiliser le premier point du chemin si le soldat est déjà dessus.
soldat='v188bis/Soldat.gd'
patch(soldat,'var immobilise:=0.','''var immobilise:=0.
var obstacle130k:=Vector2i(999,999)
var contour130k:=0.''')
patch(soldat,'''chemin=op.trajets.chemin(position,p)
	pas=0''','''var grille=op.trajets.reseau
	var detour:bool=contour130k>op.elapsed and grille.is_in_boundsv(obstacle130k)
	var ancien:float=grille.get_point_weight_scale(obstacle130k) if detour else 1.
	if detour:grille.set_point_weight_scale(obstacle130k,32.)
	chemin=op.trajets.chemin(position,p)
	if detour:grille.set_point_weight_scale(obstacle130k,ancien)
	pas=0
	if chemin.size()>1 and position.distance_squared_to(op.trajets.point(chemin[0]))<.53:pas=1''')
patch(soldat,'''if immobilise>.45:
				prochain=0.''','''if immobilise>.45:
				obstacle130k=chemin[pas]
				contour130k=op.elapsed+2.5
				prochain=0.''')
patch(soldat,'var deplacement:=v.limit_length(vitesse*dt)','var deplacement:=v.limit_length(minf(.65,vitesse*dt))')
# Déplacements dans le hangar de la bataille d'origine, bornés à sa plateforme.
patch('origine119/play/HallGuard.gd','if position.y>2.: goal=position','''if position.y>2.:
			if op.original123i and op.zone121k(position) and op.gagne123g and has_meta("ordre93"):
				goal=goal.clamp(Vector3(18.,5.75,-42.),Vector3(42.,5.75,-22.))
			else:goal=position''')

patch(bis,'duel121l.avancer(dt)','renforts130k.avancer(self,dt)\n\t\tduel121l.avancer(dt)')
patch(bis,'if duel121l.vaincu():\n\t\t\tobjective="Parvis sécurisé"','''if duel121l.vaincu():
			if renforts130k.attendre(self):return
			if conversion_temporaire() or not ennemis().is_empty():
				objective="Parvis • termine le combat et les contrôles temporaires"
				return
			objective="Parvis sécurisé"''')
patch(bis,'stage==6 and super.securise121k()','stage==6 and renforts130k.pret(self) and super.securise121k()')
patch(bis,'if not entered:return game.guards','''if not entered:return game.guards
	if stage==6:return units.filter(func(u):return not u.get("attend"))+game.guards''')
patch('origine119/powers/Actions.gd','var v:Vector3=destination-g.position','''if not g.allied and g.has_meta("assaut130k") and g.position.z>48.:
				destination=command_ai.constrain(g.get_meta("assaut130k"))
			var v:Vector3=destination-g.position''')
patch('combat123n/Equipe.gd','if ennemis.is_empty():return','''var appui=d.op.get("renforts130k")
	if appui and not appui.terminee:
		for u in appui.actifs:
			if is_instance_valid(u) and not u.allied and u.health>0. and not u.escaped and not u.deploying and u.position.z<=60.:ennemis.append(u)
	if ennemis.is_empty():return''')
vue='atelier128/Vue.gd'
ex='examen127/Examen.gd'
ext='atelier128/Extension.gd'
patch(vue,'func initialiser(s):','''func locale130k():
	if immersion or not service.autorise() or not service.diag.verifier68():return
	if g.erreur or g.pause or service.suspendu or service.a.surchauffe():
		service.etat=service.attente()
		return
	service.annuler()
	service.demande130=false
	service.forcer130=false
	var raison=preload("res://temple130k/Cartes.gd").enregistrer(g)
	if raison:
		service.etat=raison
		return
	if partie and partie.visite:clore()
	service.etat="Carte locale prête • "+g.active.nom
	if partie:ajout()
	else:derniere()
	actualiser_etat()

func initialiser(s):''')
patch(vue,'entete.move_child(favori,2)','''entete.move_child(favori,2)
	var local130k=bouton(entete,"Carte locale",locale130k,true)
	entete.move_child(local130k,3)''')
patch(ex,'if not forcer130 and diag.has_method("entre_parties109b")','if not forcer130 and (not vue.visible or vue.partie or vue.get("immersion")) and diag.has_method("entre_parties109b")')
patch(ex,'if association!=a.cle_i:annuler()','''if association!=a.cle_i:annuler()
		elif not commande130k and not vue.visible and diag.has_method("entre_parties109b") and not diag.entre_parties109b():
			annuler()
			etat="Combat repris • priorité aux avis Termux"
		elif Time.get_ticks_msec()-debut<=350000 and etat.begins_with("Alina travaille"):
			etat="Alina travaille sur sa carte • %d s • Carte locale disponible"%floori((Time.get_ticks_msec()-debut)/1000.)''')
patch(ex,'var demande130=false','''var demande130=false
var commande130k=false''')
patch(ex,'''if is_instance_valid(req):return
	if attente():
		etat=attente()
		return
	demande130=true''','''if g.pause or g.erreur or suspendu or not a.auto121i or a.cle_i=="":
		etat=attente()+" • Carte locale disponible"
		return
	if is_instance_valid(req):
		if commande130k:return
		annuler()
	demande130=true''')
patch(ex,'func annuler():\n\tif is_instance_valid(req):','''func annuler():
	commande130k=false
	if is_instance_valid(req):''')
patch(ex,'if not autorise():\n\t\tannuler()','''if not autorise():
		demande130=false
		forcer130=false
		annuler()''')
patch(ex,'association=a.cle_i\n\tforcer130=false','''association=a.cle_i
	commande130k=demande130
	if a.get("prochaine121i")!=null:a.prochaine121i=maxi(a.prochaine121i,Time.get_ticks_msec()+750)
	forcer130=false''')
patch(ex,'''var charge=g.demande({"combats":recents,"lecons":lecons.slice(-5)})
			if demande130:
				charge.messages[0].content+="\\nLe joueur demande une carte visitable. Propose une première étape jouable avec une entrée depart|x|y et un décor. Choisis librement le thème et le plan."
				demande130=false''','''var charge
			if demande130 and g.has_method("normaliser130d"):
				charge=preload("res://temple130k/Cartes.gd").demande(g)
				g.dernier_systeme=charge.messages[0].content
			else:charge=g.demande({"combats":recents,"lecons":lecons.slice(-5)})
			demande130=false''')
patch(ex,'if vue.visible:vue.ajout()','''if vue.visible:
		if commande130k and not g.refus and not g.get("reflexion") and g.active.fini:
			if vue.partie and vue.partie.visite:vue.clore()
			if not vue.partie:vue.derniere()
			else:vue.ajout()
		else:vue.ajout()
	commande130k=false''')
patch(ext,'''titre.text!="CHRONOS   /   130j":
				titre.text="CHRONOS   /   130j"''','''titre.text!="CHRONOS   /   130k":
				titre.text="CHRONOS   /   130k"''')
patch(ext,'var navette130=false','''var navette130=false
var conseil130k=preload("res://temple130k/Reflexion.gd").new()''')
patch(ext,'if not s.autorise():\n\t\tif rayon.visible:', '''if not s.autorise():
		conseil130k.oublier()
		if rayon.visible:''')
patch(ext,'if p and p.actif:\n\t\tvar t=', '''conseil130k.observer(s,p)
	if p and p.actif:
		var t=''')
patch(ext,'if not is_instance_valid(s.a.requete121i):\n\t\t\t\ts.a.echec121i("requête interrompue")','''if not t or not is_instance_valid(s.a.requete121i) or s.a.requete121i.is_queued_for_deletion():
				s.a.echec121i("requête interrompue • nouvel essai")
				s.a.prochaine121i=Time.get_ticks_msec()+1500''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130k-parvis-'+key,requires=['130j-postes-91aa4c90fe6e','126h-campagne-62df4cedd82f'],
    title='130k • Temple, renforts du parvis et cartes',
    summary='Rouvre Godot. V188 et bis • deux navettes pendant le duel, soldats sur les marches, 48 renforts au fond en bis, victoire après les renforts. Atelier • Carte locale et avis Termux.',
    entries=entries)
with ZipFile('correctifs/130k-Parvis.zip','w') as archive:
    for name,data in payloads.items():
        archive.writestr(ZipInfo(name),data)
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
print(manifest['id'])
