extends "res://examen127/Galerie.gd"
# Les écritures et le journal vérifié appartiennent à la galerie 127.
const Plan128=preload("res://atelier128/Plan.gd")
var favoris={}
var service
var bib=preload("res://atelier128/Bibliotheque.gd").new()
var mesures=preload("res://atelier128/Mesures.gd").new()
var dernier_rejeu={}
var dernier_systeme=""
var derniere_action={}
var idees=[]
var court=false
var index_lecture=0


func brancher(examen):
	service=weakref(examen)
	var initial=examen.g
	dossier=initial.dossier
	erreur=initial.erreur
	for ev in initial.journal:ranger(ev)

func ranger(ev):
	super.ranger(ev)
	if ev.type=="favori":favoris[mesures.cle({"id":ev.carte,"version":ev.version})]=ev.garder
	bib.ranger(ev)
	mesures.relever(ev)
	if ev.type=="creation":index_lecture+=1
	if ev.type=="import":index_lecture=0
	if ev.type=="comparaison":dernier_rejeu=ev
	if ev.type in ["tour","action impossible","bug"]:derniere_action=ev
	if ev.has("erreur"):idees.append({"intention":ev.get("intention",""),"instruction":ev.reponse,"manque":ev.erreur})
	if ev.has("plan"):idees.append_array(ev.plan.get("idees",[]).filter(func(i):return not i in idees))

func construire(r,now):
	if not bib.fiches and not active.get("extension128"):return super.construire(r,now)
	var base=active
	if r is Dictionary and r.get("actions") is Array and r.actions and r.actions[0] is String and r.actions[0].begins_with("carte|"):
		r=r.duplicate(true)
		var a=r.actions.pop_front().split("|")
		if a.size()!=4 or not Plan128.texte(a[1],32) or not Plan128.texte(a[2],64) or " " in a[1]:return {"erreur":"Format carte|id|nom|source attendu."}
		if a[3]=="ici" and cartes.has(a[1]):base=cartes[a[1]].duplicate(true)
		elif a[3] in ["vide","temple"] and not cartes.has(a[1]):
			base=Plan128.vierge()
			if a[3]=="temple":
				var souci=Plan128.Creation.temple(base)
				if souci:return {"erreur":souci}
		elif cartes.has(a[3]) and not cartes.has(a[1]):
			base=cartes[a[3]].duplicate(true)
			base.version=0
			base.parent=[a[3],cartes[a[3]].version]
		else:return {"erreur":"Identifiant déjà pris ou carte absente. Pour modifier, utilise ici."}
		base.id=a[1]
		base.nom=a[2]
	var resultat=Plan128.appliquer(base,r,now,bib,cartes)
	if base.version:resultat.avant=[base.id,int(base.version)]
	elif base.has("parent"):resultat.avant=base.parent
	return resultat

func recevoir(brut,now,contexte={}):
	var doc=JSON.new()
	var resultat=construire(doc.data,now) if doc.parse(brut)==OK else {"erreur":"JSON incomplet à la ligne %d • "%doc.get_error_line()+doc.get_error_message()}
	var ev={"type":"creation","auteur":"Alina / Termux local","source":[active.id,active.version],"reponse":brut,"contexte":contexte}
	if resultat.has("avant"):ev.avant=resultat.avant
	if doc.data is Dictionary:ev.intention=str(doc.data.get("note",""))
	if dernier_systeme:ev.consigne=dernier_systeme
	if resultat.has("plan"):
		ev.plan=resultat.plan
		ev.prochaine=ev.plan.prochaine
	else:
		ev.erreur=resultat.erreur
		ev.prochaine=now+120
	return noter(ev)

func demande(experience):
	if not bib.fiches and not active.get("extension128"):
		dernier_systeme=Plan.CONSIGNE
		return super.demande(experience)
	var parent=service.get_ref() if service else null
	var menu=parent.diag if parent else null
	if is_instance_valid(menu) and menu.get_script().get_script_constant_map().has("TERM109"):
		court=menu.get_script().get_script_constant_map().TERM109.contexte<=2048
	var c=active.duplicate(true)
	c.refus=refus+" "+precedent if refus else ""
	c.retour=retour
	c.tentatives=numero
	var catalogue=[]
	for p in cartes.values():catalogue.append([p.id,p.nom,p.version,p.fini])
	var debut=numero%maxi(1,catalogue.size())
	var selection=(catalogue+catalogue).slice(debut,debut+mini(catalogue.size(),4 if court else 16))
	var infos={"galerie":selection,"experience":experience,"avis_du_joueur":avis,"bibliotheque":bib.extrait(index_lecture,2 if court else 6),"mesures":mesures.resume(c)}
	if c.get("etudes"):
		var etude=c.etudes[numero%c.etudes.size()]
		infos.lecture=bib.page(etude[0],int(etude[1]),240 if court else 900)
	if derniere_action:
		var a=derniere_action.get("action",{})
		infos.observation=[derniere_action.carte,derniere_action.version,derniere_action.type,derniere_action.get("motif",""),a.get("navigation",[]).slice(0,2)]
	if dernier_rejeu:infos.comparaison=dernier_rejeu
	var retenues=[]
	for p in liste:
		if favoris.get(mesures.cle(p),false):retenues.append([p.id,p.version,p.nom])
	if retenues:infos.retenues=retenues.slice(-2 if court else -5)
	if court:
		infos.experience={"combat":experience.get("combats",[]).slice(-1),"lecon":str(experience.get("lecons",[]).slice(-1)).left(100)}
		infos.avis_du_joueur=avis.left(100)
	var sortie=Plan128.requete(c,infos,court)
	dernier_systeme=sortie.messages[0].content
	if parent and is_instance_valid(parent.a) and parent.a.cle_i:
		sortie.messages[1].content=sortie.messages[1].content.replace(parent.a.cle_i,"[code masqué]")
	return sortie

func reprendre_version(p):
	if not cartes.has(p.id) or p==cartes[p.id]:return false
	var copie=p.duplicate(true)
	copie.parent=[p.id,p.version]
	copie.version=int(cartes[p.id].version)+1
	copie.date=Time.get_datetime_string_from_system(true)
	copie.diff=["Retour à la version %d"%p.version]
	copie.corrections=[]
	copie.classements={}
	return noter({"type":"restauration","auteur":"Joueur","plan":copie,"source":copie.parent})

func exporter(corrections,bugs):
	var parent=service.get_ref() if service else null
	if parent:
		var j=parent.get_node_or_null("/root/AlinaJournal123h")
		if is_instance_valid(j) and j.permis():
			for e in j.erreurs.values():
				if "atelier128/" in str(e):bugs.append(e)
	bugs.append_array(bib.incidents)
	var reperes={}
	for fichier in ["examen127/Partie.gd","examen127/Carte.gd","examen127/Relief.gd","examen127/Plan.gd","examen127/Galerie.gd","examen127/Examen.gd","examen127/Vue.gd","alina123m/Analyse.gd","ovni/Autonomie107.gd","atelier128/Extension.gd","atelier128/Vue.gd","atelier128/Plan.gd","atelier128/Partie.gd","atelier128/Relief.gd","atelier128/Galerie.gd","atelier128/Depot.gd","atelier128/Formats.gd","atelier128/Bibliotheque.gd","atelier128/Creation.gd","atelier128/Programme.gd","atelier128/Mesures.gd","atelier128/Rayon.gd","atelier128/Modeles.gd"]:
		if not FileAccess.file_exists("res://"+fichier):continue
		var lignes=FileAccess.get_file_as_string("res://"+fichier).split("\n")
		var index={}
		for i in lignes.size():
			if lignes[i].begins_with("func ") or lignes[i].begins_with("static func "):index[lignes[i].get_slice("(",0)]=i+1
		reperes[fichier]={"sha256":FileAccess.get_sha256("res://"+fichier),"lignes":index}
	for correction in corrections:
		var meilleur=0
		var fonctions=reperes.get(correction.source,{}).get("lignes",{})
		for nom in fonctions:
			if fonctions[nom]<=int(correction.ligne) and fonctions[nom]>meilleur:
				meilleur=fonctions[nom]
				correction.fonction=nom
	var doc={"reperes_moteur":reperes,"format":"Examen-Alina-128","nom":Plan128.TITRE,"godot":Engine.get_version_info().string,"utc":Time.get_datetime_string_from_system(true),"consigne":Plan128.CONSIGNE,"cartes":cartes,"journal":journal,"corrections":corrections,"incidents":bugs,"anomalie_archive":erreur}
	doc.merge({"versions_retenues":favoris,"packs":bib.packs,"bibliotheque":bib.fiches,"utilisations":bib.usages,"categories":bib.categories,"idees_a_realiser":idees,"essais_joueur":mesures.resultats,"corrections_experimentales":mesures.corrections(journal),"profils_par_defaut":preload("res://atelier128/Partie.gd").PROFILS,"scripts_experimentaux":"Programmes déclaratifs dans journal[].plan.objets[].programme. Réponses originales dans journal[].reponse."})
	var nom="Examen_Alina_"+doc.utc.replace(":","-")+"_"+str(Time.get_ticks_msec())+".json"
	var s=JSON.stringify(doc,"\t",false,true)
	for rep in [OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS),"res://","user://"]:
		if not rep:continue
		var chemin=rep.path_join(nom)
		if not FileAccess.file_exists(chemin) and ecrire(chemin,s):return ProjectSettings.globalize_path(chemin)
	return ""
