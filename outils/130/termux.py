from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130b-Menu-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''if titre is Label and titre.text.begins_with("CHRONOS") and titre.text!="CHRONOS   /   130b":
				titre.text="CHRONOS   /   130b"''','''if titre is Label and titre.text.begins_with("CHRONOS") and titre.text!="CHRONOS   /   130c":
				titre.text="CHRONOS   /   130c"''')
edit(ext,'rayon.actualiser(chaud)','''rayon.actualiser(chaud)
	if not navette130 and not chaud and not g.pause and not g.erreur and not g.bib.depot and s.diag.verifier68():
		navette130=true
		var chemin="res://models/NavetteV188.glb"
		if FileAccess.file_exists(chemin) and not g.bib.fiches.values().any(func(f):return f.nom.get_file()=="NavetteV188.glb" and f.type=="modèle"):
			g.bib.commencer(chemin,"fichier","Navette OVNI")
	if is_instance_valid(s.acces):
		s.acces.text="test map à Lina • %d cartes • "%g.cartes.size()+s.etat.left(70)
	var p=s.a.get("parcours")
	if p and p.actif:
		var t=s.a.get("tentative121i")
		if p.etat in ["avis en attente","vérification du relais","vérification du modèle"]:
			if not is_instance_valid(s.a.requete121i):
				s.a.echec121i("requête interrompue")
			elif t and Time.get_ticks_msec()-t.envoi>23000:
				s.a.echec121i("délai dépassé")
		if p.etat=="prêt" and p.avis!="":
			s.a.etat121i("avis reçu et validé")
		elif p.etat=="en attente" and not p.bataille:
			s.a.etat121i("en attente de combat")

var navette130=false''')
edit(gal,'reflexion=ev','''reflexion=ev
		refus=""
		precedent=""''')
edit(gal,'if ev.has("plan"):reflexion={}','if ev.has("plan") or ev.has("erreur"):reflexion={}')
edit(exam,'if now<g.prochaine:', '''if now<g.prochaine and not forcer130:
		if g.get("reflexion"):
			etat="Réponse reçue sans modification • nouvel essai dans %d s"%(g.prochaine-now)
			return''')
edit(exam,'if occupe():\n		etat="Alina est occupée • reprise automatique"','''if occupe():
		etat="Modèle occupé • reprise automatique"''')
edit(exam,'association=a.cle_i','''association=a.cle_i
	forcer130=false''')
edit(exam,'if association!=a.cle_i:annuler()', '''if association!=a.cle_i:annuler()
		elif Time.get_ticks_msec()-debut>350000:echec("Délai de création dépassé")''')
edit(exam,'var charge=g.demande({"combats":recents,"lecons":lecons.slice(-5)})','''var charge=g.demande({"combats":recents,"lecons":lecons.slice(-5)})
			if demande130:
				charge.messages[0].content+="\\nLe joueur demande une carte visitable. Propose une première étape jouable avec une entrée depart|x|y et un décor. Choisis librement le thème et le plan."
				demande130=false''')
edit(exam,'etat=g.refus if g.refus else "Nouvelle version enregistrée"','''etat="Réponse refusée • "+g.refus if g.refus else ("Réponse reçue sans modification" if g.get("reflexion") else "Version enregistrée • "+g.active.nom+" v"+str(g.active.version))''')
edit(exam,'func pause():','''var forcer130=false
var demande130=false

func demander130():
	if not autorise() or not diag.verifier68():return
	if is_instance_valid(req):return
	if attente():
		etat=attente()
		return
	demande130=true
	forcer130=true
	prochain=0
	cycle()

func pause():''')
edit('atelier128/Vue','zoom=bouton(mode.get_parent(),"Zoom",zoomer)','''bouton(choix.get_parent(),"Demander une carte",service.demander130)
	zoom=bouton(mode.get_parent(),"Zoom",zoomer)''')
edit(exam,'req=a.requete_i(self)','''req=a.requete_i(self)
	req.timeout=15 if phase==0 else 30
	if phase==1:etat="Vérification du modèle local"''')
edit(exam,'echec("Termux • connexion %d, HTTP %d"%[resultat,http])','''var service130=["relais 18771","modèle 18770","création 18770"][phase]
		var cause130="délai dépassé" if resultat==HTTPRequest.RESULT_TIMEOUT else "erreur %d, HTTP %d"%[resultat,http]
		echec("Termux • connexion "+service130+" • "+cause130)''')
edit(gal,'if not active.version and not bib.fiches and not refus and not index_lecture:', '''if not active.version and (not index_lecture or repli or refus or reflexion):
		sortie.max_tokens=200
		sortie.messages[1].content=JSON.stringify({"taille":[24,16],"dernier_refus":refus.left(100),"intention":str(reflexion.get("intention","")).left(80),"avis":avis.left(80)})''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130c-termux-'+key,requires=[base],title='130c • Termux et création de cartes',
 summary='Suivi des avis et des cartes, demande de création et import de la navette locale.',entries=entries)
with ZipFile(archives/'130c-Termux-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
