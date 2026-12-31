extends "res://ovni/Pilotage121.gd"
# Extension du pilote. Le jeu reste propriétaire des options légales,
# du choix prioritaire de survie et du verdict de chaque action.
const Lecons=preload("res://tactique132/Lecons.gd")
const CHAMP="tactique132"
const ETAT=["poids","risques","prudence121k","entrees","derniers","comptes","resultats","comparaisons121e",
	"influences121e","dernier_ecart121e","sons121l","lu121l","erreur121l","empreinte121l","signal121l",
	"delta121l","mesures121l","changements121l","derniere121l"]
var acquis=Lecons.new()
var lien
var reseau_actif
var reglage={}
var cle=""
var situation=""
var choix_actuel=""
var combat=-1
var jetons=[]
var analyses=0
var modifications=0
var succes_directs=0
var echecs_directs=0
var dernier_changement={}
var dernier_resultat={}
var autorisation=false

static func restaurer(brut):
	var propre={}
	if not brut is Dictionary or brut.size()>54:return propre
	for k in brut:
		if not k is String:continue
		var parts=k.split("/")
		if parts.size()!=4 or parts[0] not in Lecons.ZONES or parts[1] not in ["0","1","2"] or parts[2] not in ["0","1"] or parts[3] not in ["0","1","2"]:continue
		var v=brut[k]
		if not v is Array or v.size()!=2:continue
		if not (v[0] is int or v[0] is float) or not is_finite(v[0]) or absf(v[0])>2.:continue
		if not (v[1] is int or v[1] is float) or v[1] not in [-2,-1,0,1,2]:continue
		propre[k]=[float(v[0]),int(v[1])]
	return propre

func installer(n,service):
	reseau_actif=weakref(n)
	var initial=n.pilote
	for k in ETAT:set(k,initial.get(k))
	if service:lien=weakref(service)
	reglage=restaurer(n.cerveau.get(CHAMP))
	n.pilote=self

func charger(n,lecons):
	acquis=lecons
	acquis.etudier(n.cerveau.memoire)

func permis():
	if not lien:return true
	var s=lien.get_ref()
	if not is_instance_valid(s) or s.suspendu or not s.autorise() or s.g.pause or not s.g.studio131.tactique:return false
	var c=s.diag.get("corps70")
	return is_instance_valid(c) and not c.rendu and not c.conclu and not c.suspendue and c.autonomie in ["Libre","Menaces"] and c.permis()

func percevoir(reseau, s:Dictionary, distance:float, danger:bool, degats:float):
	super.percevoir(reseau,s,distance,danger,degats)
	var numero=int(reseau.depart121e.get("combat",0))
	if numero!=combat:
		jetons.clear()
		combat=numero
	autorisation=not reseau.lecture_seule and s.get("zone") in Lecons.ZONES and s.pv>22 and s.energie>13 and distance>0 and permis()
	choix_actuel=""
	if not autorisation:return
	cle=Lecons.contexte(s.zone,s.pv,s.groupe)
	situation=cle+"/"+str(0 if distance<3 else (1 if distance<7 else 2))

func score(k,bonus):
	var w=SORTIES[k]
	var x=entrees[w[0]]
	var ajustement=poids.get(k,[])
	var z=float(bonus)
	if k=="repli":z+=prudence121k
	for i in DIM:z+=x[i]*(w[i+1]+(0. if ajustement.is_empty() else ajustement[i]))
	return z

func choisir(domaine:String, options:Dictionary)->String:
	if domaine!="Action" or not autorisation or not options.has_all(["assaut","garde"]):
		if domaine=="Action":choix_actuel=""
		return super.choisir(domaine,options)
	var premier=""
	var haut=-INF
	for k in options:
		var v=score(k,options[k])
		if v>haut:
			haut=v
			premier=k
	choix_actuel=""
	if premier not in Lecons.ACTIONS:return super.choisir(domaine,options)
	var historique=acquis.avantage(cle)
	var retour=reglage.get(situation,[0.,0])
	var direct=retour[0]
	var avantage=direct if abs(retour[1])>=2 else clampf(historique+direct,-2.,2.)
	var alternative="garde" if avantage>0 else "assaut"
	var ajustes=options.duplicate()
	ajustes[alternative]+=absf(avantage)
	choix_actuel=super.choisir(domaine,ajustes)
	analyses+=1
	if choix_actuel!=premier:
		modifications+=1
		dernier_changement={"combat":combat,"situation":situation,"avant":premier,"apres":choix_actuel,
			"historique":historique,"direct":direct,"combats_similaires":acquis.repetitions.get(cle,0)}
	return choix_actuel

# Conserver l'identité de la trace d'origine. Une autre cible, un changement
# de zone ou un résultat incertain ne valent jamais un échec.
func trace(k:String)->Array:
	var valeur=super.trace(k)
	if autorisation and k==choix_actuel and k in Lecons.ACTIONS:
		jetons.append([valeur,situation,combat])
		if jetons.size()>32:jetons.pop_front()
	return valeur

func apprendre(essai:Array, succes:bool, intensite:=1.):
	super.apprendre(essai,succes,intensite)
	if essai[0] not in Lecons.ACTIONS or not permis():return
	for i in range(jetons.size()-1,-1,-1):
		if not is_same(jetons[i][0],essai):continue
		var preuve=jetons.pop_at(i)
		var n=reseau_actif.get_ref()
		if not n or n.lecture_seule or preuve[2]!=combat or combat!=int(n.depart121e.get("combat",0)):return
		var k=preuve[1]
		var precedent=reglage.get(k,[0.,0])
		var signe=1 if essai[0]=="garde" else -1
		var serie=0 if succes else signe
		if not succes and precedent[1]*signe>0:serie=2*signe
		var delta=.86*precedent[0]+signe*(.45 if succes else -.60)
		if abs(serie)>=2:delta=-signe*1.85
		reglage[k]=[clampf(delta,-2.,2.),serie]
		n.cerveau[CHAMP]=reglage
		if succes:succes_directs+=1
		else:echecs_directs+=1
		dernier_resultat={"combat":combat,"situation":k,"action":essai[0],"succes":succes,"ajustement":reglage[k][0]}
		return

func rapport():
	var stats=acquis.bilan()
	stats.merge({"arbitrages":analyses,"changements":modifications,"succes":succes_directs,"echecs":echecs_directs,
		"dernier_changement":dernier_changement,"dernier_resultat":dernier_resultat})
	return stats

func bilan()->String:
	return super.bilan()+"\nTactique • %d bilans relus • %d changements sur %d choix • %d succès et %d échecs confirmés"%[acquis.bilans,modifications,analyses,succes_directs,echecs_directs]
