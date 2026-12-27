extends RefCounted
# Les identifiants sont fermés. Une leçon, une statistique ou une sortie de
# modèle ne peut fournir ni nom de méthode à appeler ni code.
const FICHIER="user://alina107.json"
const Catalogue={
	"soutien":["Appui188.soutien107, ancien soutien38","pression durable","effectif et PV","déclenchement du bonus",55,"une analyse/s",["garde"]],
	"pistolet":["Operation.bullet + vétéran Actions","hostile visible, ligne libre","visée et énergie","impact mesuré",63,"contrôle des alliés au tir",["assaut","garde"]],
	"halte":["Corps70.demander","attente ou geste","ordre","vitesse nulle",100,"constant",[]],
	"trajet":["Corps70.voie + PlayerV2.ground_at","destination autorisée","point","direction sûre",40,"sondes locales",["detour","rex"]],
	"detour":["Corps70.voie + test_move","obstacle","normale","tangente",45,"jusqu’à 7 sondes de secours",["trajet"]],
	"rex":["Parvis.jedi_support_goal","Rex actif, allié et dehors","ordre et position Rex","point de soutien",50,"parcours des gardes",["trajet","garde"]],
	"garde":["BattleSense.jedi_danger + Sabre.world_blade","menace et réserve","danger, alliés","interposition ou parade",65,"12 tirs au plus",["trajet","parade"]],
	"parade":["Actions.shots et OBO.release_object","tir hostile visible","segment de tir","tir absorbé",80,"12 segments au plus",["garde"]],
	"assaut":["zt/01_decide_personnalite + Operation.slice_target","hostile visible, combat autorisé","distance et énergie","approche et frappe",64,"un contact par arc",["trajet","frappe"]],
	"frappe":["Sabre.active_sweep + Operation.slice_target","arc à portée sans mur","segment et cible","perte de vie constatée",75,"un contact",["garde"]],
	"repli":["BattleSense.jedi_danger (IO et PRO)","danger, réserve basse","menace et joueur","retraite",70,"local",["trajet"]],
	"veille":["zt/03_memoire_ennemi","contact perdu","dernière position","observation sans tir",52,"constant",["garde"]],
	"repos":["Corps70 + réserve propre","fatigue","énergie","récupération",90,"constant",[]]
}
const TEMOINS=["Rex","IO","PRO"]
var bilan:={}
var session:={}
var zone:="parvis"
var contextes:={}
var liens:={}
var dirty:=false

func _init():
	var lu={}
	if FileAccess.file_exists(FICHIER):
		var f:=FileAccess.open(FICHIER,FileAccess.READ)
		if f and f.get_length()<8192:
			var x=JSON.parse_string(f.get_as_text())
			if x is Dictionary and x.get("version")==1 and x.get("bilan") is Dictionary:
				lu=x.bilan
				if x.get("contextes") is Dictionary:
					for lieu in ["hall","marches","parvis"]:
						for id in Catalogue:
							var cle:String=lieu+"/"+id
							var n=x.contextes.get(cle)
							if typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(n):contextes[cle]=clampi(int(n),-6,6)
	for k in Catalogue.keys()+TEMOINS:
		var v=lu.get(k)
		bilan[k]=[0,0]
		if v is Array and v.size()==2:
			for i in 2:
				if typeof(v[i]) in [TYPE_FLOAT,TYPE_INT] and is_finite(v[i]):bilan[k][i]=clampi(int(v[i]),0,1000000)

func fiche(k:String)->Dictionary:
	if not Catalogue.has(k):return {}
	var a=Catalogue[k]
	return {"id":k,"source":a[0],"condition":a[1],"entree":a[2],"resultat":a[3],"priorite":a[4],"cout":a[5],"combinaisons":a[6],"succes":bilan[k][0],"echecs":bilan[k][1]}

func resultat(k:String,ok:bool):
	if not bilan.has(k):return
	var i:=0 if ok else 1
	var v=bilan[k]
	if v[i]>=1000000:
		for j in 2:v[j]=int(v[j]*.5)
	v[i]+=1
	if not session.has(k):session[k]=[0,0]
	session[k][i]+=1
	if Catalogue.has(k):
		var cle:=zone+"/"+k
		contextes[cle]=clampi(int(contextes.get(cle,0))+(1 if ok else -1),-6,6)
	dirty=true

func confiance(k:String)->float:
	var v=bilan[k]
	return float(v[0]-v[1])/(v[0]+v[1]+4.)

# Seules les candidatures autorisées arrivent ici. Les influences apprises
# restent bornées et ne peuvent pas réactiver une action interdite.
func elire(offres:Dictionary)->String:
	var best:=-INF
	var retenue:=""
	for k in offres:
		if not Catalogue.has(k):continue
		var note:=float(Catalogue[k][4])+float(offres[k])+confiance(k)*4.+float(liens.get(k,0))
		note+=.4*float(contextes.get(zone+"/"+k,0))
		if k=="garde":note+=2.*confiance("IO")+2.*confiance("parade")
		if k=="assaut":note+=2.*confiance("frappe")
		if k=="repli":note+=2.*confiance("PRO")
		if note>best:
			best=note
			retenue=k
	return retenue

func suggestion()->String:
	var choix:=elire({"garde":0,"assaut":0,"repli":-5})
	return "Je propose %s avec %s. Bilan local de cette action • %d réussites, %d échecs. Aucun ordre changé."%[choix,", ".join(Catalogue[choix][6]),bilan[choix][0],bilan[choix][1]]

func enregistrer()->bool:
	if not dirty:return true
	var tmp:=FICHIER+".tmp"
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify({"version":1,"bilan":bilan,"contextes":contextes}))
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	if not ok or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(FICHIER))!=OK:return false
	dirty=false
	return true
