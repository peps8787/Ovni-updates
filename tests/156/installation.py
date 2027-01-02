"""Contrôle du paquet dans un dossier jetable. Aucun profil de jeu requis."""
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
from hashlib import sha256
import json
import os
import subprocess
import sys

repo = Path(__file__).resolve().parents[2]
packs = repo / "correctifs"
archive = "156-Iska-Littoral.zip"
godot = str(Path(sys.argv[1]).resolve()) if len(sys.argv)>1 else "godot"
with ZipFile(packs/archive) as z:
    man = json.loads(z.read('manifest.json'))
    assert len(man["entries"])==8 and z.testzip() is None
    with ZipFile(packs/"155-Alina-Relais.zip") as basezip:
        assert man["requires"]==[json.loads(basezip.read("manifest.json"))["id"]]

def poser(jeu, paquet, chemin):
    dest = jeu / chemin
    dest.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(paquet) as z:
        dest.write_bytes(z.read('payloads/'+chemin+'.bin'))
    return dest.read_bytes()

for variante in [packs/'150-Iska-Navette.zip', packs/'150-Compat-52e.zip', repo/'compatibilite/150-Compat-121y.zip']:
    with TemporaryDirectory() as dossier:
        base = Path(dossier)
        jeu = base/'jeu'
        poser(jeu, packs/'109-Chronos.zip','ovni/Depart.gd')
        poser(jeu, packs/"155-Alina-Relais.zip","iska/Plage.gd")
        poser(jeu, packs/"149-Iska-Escouade.zip","iska/Equipe149.gd")
        for chemin in ["Front146.gd","Mission146.gd","Direction150.gd","nacre153/Rendu.gd","nacre153/Rivage.gdshader"]:
            poser(jeu, packs/"154-Iska-Groq.zip","iska/"+chemin)
        proteges = {a:poser(jeu, variante,a) for a in ('play/Controls.gd','play/Duel121L.gd','v188bis/Mission.gd')}
        (jeu/'project.godot').write_text('config_version=5\n[application]\nconfig/name="Nacre156Test"\n')
        parent=man['requires'][0]
        journal=jeu/'.temple_modules'/parent/'journal.json'
        journal.parent.mkdir(parents=True)
        journal.write_text(json.dumps(dict(id=parent, files=[])))
        print(variante.name, flush=True)
        for script, marque in [('150/Refus','REFUS_OK'), ('137b/banc/Installation','JOURNAL_OK 8 fichiers, 7 sauvegardes')]:
            env = dict(os.environ, HOME=dossier, XDG_DATA_HOME=dossier+'/local', XDG_CONFIG_HOME=dossier+'/config',
                       XDG_CACHE_HOME=dossier+'/cache', TEST_DUO='1')
            cmd = [godot,'--headless','--path',str(jeu),'--quit-after','300','-s',
                   str(repo/'tests'/(script+'.gd')),'--',str(packs),archive]
            r = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=30)
            log = r.stdout+r.stderr
            if r.returncode or 'ERROR:' in log or marque not in log:
                raise RuntimeError(log)
            for ligne in log.splitlines():
                if ligne.startswith(('REFUS_OK','INSTALLATION','RELANCE','JOURNAL_OK')):print(ligne)
            assert all((jeu/a).read_bytes()==octets for a,octets in proteges.items())
        for entry in man["entries"]:
            data=(jeu/entry["path"]).read_bytes()
            assert sha256(data).hexdigest()==entry.get("new",entry.get("sha256"))

# Sur le téléphone en 154, le lanceur doit pouvoir installer le relais puis la plage
# dans la même file, sans écraser les réglages ni réinstaller au second passage.
with TemporaryDirectory() as dossier:
    jeu = Path(dossier)/"jeu"
    poser(jeu, packs/'109-Chronos.zip','ovni/Depart.gd')
    poser(jeu, packs/'149-Iska-Escouade.zip','iska/Equipe149.gd')
    with ZipFile(packs/"154-Iska-Groq.zip") as z:
        base154 = json.loads(z.read("manifest.json"))
        for e in base154["entries"]:
            poser(jeu, packs/"154-Iska-Groq.zip",e["path"])
    journal=jeu/'.temple_modules'/base154["id"]/'journal.json'
    journal.parent.mkdir(parents=True)
    journal.write_text(json.dumps(dict(id=base154["id"], files=[])))
    (jeu/'project.godot').write_text('config_version=5\n[application]\nconfig/name="Nacre156File"\n')
    env=dict(os.environ, HOME=dossier, XDG_DATA_HOME=dossier+'/local', XDG_CONFIG_HOME=dossier+'/config',
             XDG_CACHE_HOME=dossier+'/cache', TEST_DUO='1')
    r=subprocess.run([godot,'--headless','--path',str(jeu),'--quit-after','300','-s',
        str(repo/'tests/137b/banc/Installation.gd'),'--',str(packs),'155-Alina-Relais.zip',archive],
        env=env,capture_output=True,text=True,timeout=60)
    log=r.stdout+r.stderr
    assert not r.returncode and "ERROR:" not in log and "INSTALLATION 2 " in log and "JOURNAL_OK 8 fichiers" in log, log
    print("FILE 154 → 155 → 156 OK")
