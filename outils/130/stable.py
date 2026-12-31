from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130g-Reprise-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''titre.text!="CHRONOS   /   130g":
				titre.text="CHRONOS   /   130g"''','''titre.text!="CHRONOS   /   130h":
				titre.text="CHRONOS   /   130h"''')
edit(exam,'''process_mode=Node.PROCESS_MODE_ALWAYS
	g.ouvrir()''','''process_mode=Node.PROCESS_MODE_ALWAYS

func charger_cartes():
	g.ouvrir()''')
edit(exam,'''vue.hide()

func _notification''','''vue.hide()
	var extension_cartes=get_node_or_null("/root/BibliothequeAlina128")
	if is_instance_valid(extension_cartes) and not is_instance_valid(extension_cartes.rayon):
		extension_cartes.brancher()

func _notification''')
edit(exam,'''		a=atelier
	if not autorise():''','''		a=atelier
	if not is_instance_valid(vue):
		if suspendu or not autorise():return
		charger_cartes()
	if not autorise():''')
edit(exam,'''req=a.requete_i(self)
	# Le relais séquentiel attend le corps HTTP même si le rendu ralentit.
	if phase==0 and req is HTTPRequest:
		req.use_threads=true
	req.timeout=15''','''req=a.requete_i(self)
	req.timeout=15''')
edit(exam,'var debut=0','''var debut=0
var repos130h=Time.get_ticks_msec()+8000''')
edit(exam,'suspendu=false\n		if reprise18771:', '''suspendu=false
		repos130h=Time.get_ticks_msec()+5000
		if reprise18771:''')
edit(exam,'if a.surchauffe():return "Pause thermique • reprise automatique"','''if a.surchauffe():return "Pause thermique • reprise automatique"
	if Time.get_ticks_msec()<repos130h:return "Démarrage • création différée"
	if a.get("fond121i")==true:return "Application en veille"
	if a.get("termux121h")==false:return "Cartes en pause • "+str(a.get("etat_lien121i"))
	if is_instance_valid(a.association_i):return "Association Termux en cours"''')
edit(exam,'if occupe():\n		etat="Modèle occupé • reprise automatique"','''if not forcer130 and diag.has_method("entre_parties109b") and not diag.entre_parties109b():
		etat="Création différée pendant le combat"
		return
	if occupe():
		etat="Modèle occupé • reprise automatique"''')
ray='atelier128/Rayon'
edit(ray,'ui.bouton(barre,"Ressources du jeu",jeu)','''ui.bouton(barre,"Ressources du jeu",jeu)
	ui.bouton(barre,"Termux léger • Copier",copier130h)''')
digest=sha256((archives.parent/'docs/alina130h.sh').read_bytes()).hexdigest()
cmd="""cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && curl -fsSL https://raw.githubusercontent.com/peps8787/Ovni-updates/7c4e7196a3a1790ebaedc568ef2167b1a1001932/docs/alina130h.sh -o alina130h.sh.part && echo '"""+digest+"""  alina130h.sh.part' | sha256sum -c - && mv alina130h.sh.part alina130h.sh && bash alina130h.sh"""
edit(ray,'func jeu():','''func copier130h():
	if not visible or not service.autorise() or not service.diag.verifier68():return
	DisplayServer.clipboard_set('''+json.dumps(cmd)+''')
	info.text="Commande copiée • Colle-la dans Termux. Qwen 0.5B (491 Mo) et relais local. Puis associe le code dans Relais Termux."

func jeu():''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130h-mobile-'+key,requires=[base],title='130h • Démarrage allégé et Termux mobile',
 summary='Chargement différé et profil léger dans Bibliothèque 3D. Après réinstallation de Termux, coller la commande une fois puis associer le nouveau code.',entries=entries)
with ZipFile(archives/'130h-Mobile-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
