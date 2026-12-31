from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json
archives=Path(__file__).resolve().parents[2]/'correctifs'
with ZipFile(archives/'130e-Relais-Alina.zip') as z:
    base=json.loads(z.read('manifest.json'))['id']
entries=[]
def edit(path,anchor,replacement):
    entries.append(dict(op='anchor',path=path+'.gd',anchor=anchor,replacement=replacement))
ext='atelier128/Extension'
exam='examen127/Examen'
gal='atelier128/Galerie'
edit(ext,'''titre.text!="CHRONOS   /   130e":
				titre.text="CHRONOS   /   130e"''','''titre.text!="CHRONOS   /   130f":
				titre.text="CHRONOS   /   130f"''')
edit(exam,'func _process(dt):','''# Le relais 121h lit une seule connexion à la fois. Les clients de
# requete_i doivent pouvoir finir leur envoi même pendant une image lente.
func preparer130f(n):
	if n is HTTPRequest and n.timeout==5.0 and n.max_redirects==0 and n.body_size_limit==32768 and n.get_http_client_status()==HTTPClient.STATUS_DISCONNECTED:
		n.use_threads=true

func observer130f(client):
	if is_instance_valid(client) and client is Node and not client.child_entered_tree.is_connected(preparer130f):
		client.child_entered_tree.connect(preparer130f)

func _process(dt):''')
edit(exam,'		a=atelier\n	if not autorise():','''		a=atelier
	if is_instance_valid(a):
		observer130f(a)
		observer130f(a.duo117)
	if not autorise():''')
edit(exam,'if d.get("status")!="ok" or occupe():','''if d.get("status")=="ok" and occupe():
			# Un autre client a obtenu le modèle durant le contrôle.
			# Repasser par la vérification signée dès sa libération.
			annuler()
			etat="Modèle occupé • reprise automatique"
			prochain=int(Time.get_unix_time_from_system())+3
			return
		if d.get("status")!="ok":''')
key=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()[:12]
manifest=dict(id='130f-compat-'+key,requires=[base],title='130f • Compatibilité avec le relais Termux 121h',
 summary='Connexion des clients Alina indépendante du rendu et reprise après occupation du modèle. Conserve le relais existant.',entries=entries)
with ZipFile(archives/'130f-Compat-Alina.zip','w') as z:
    z.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False),compress_type=ZIP_DEFLATED)
