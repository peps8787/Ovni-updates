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
archive = "153-Iska-Nacre.zip"
godot = str(Path(sys.argv[1]).resolve()) if len(sys.argv)>1 else "godot"
with ZipFile(packs/archive) as z:
    man = json.loads(z.read('manifest.json'))
    assert man['requires'] == ['152b-iska-6a32bc532440']
    assert len(man['entries']) == 16 and len(z.namelist()) == 17
    assert len(set(e['path'] for e in man['entries'])) == 16
    for e in man['entries']:
        a = e['path']
        data = z.read('payloads/' + a + '.bin')
        assert sha256(data).hexdigest() == e.get('new', e.get('sha256'))
        if e['op'] == 'write':
            assert a.startswith('iska/nacre153/') and (repo/'outils/153'/a).read_bytes() == data
        else:
            assert e['op']=='legacy' and a=='iska/Plage.tscn'

for variante in [packs/'150-Iska-Navette.zip', packs/'150-Compat-52e.zip', repo/'compatibilite/150-Compat-121y.zip']:
    with TemporaryDirectory() as dossier:
        base = Path(dossier)
        jeu = base/'jeu'
        def poser(paquet, chemin):
            dest = jeu / chemin
            dest.parent.mkdir(parents=True, exist_ok=True)
            with ZipFile(paquet) as z:
                dest.write_bytes(z.read('payloads/'+chemin+'.bin'))
            return dest.read_bytes()
        poser(packs/'109-Chronos.zip','ovni/Depart.gd')
        poser(packs/'145-Iska-Plage.zip','iska/Plage.tscn')
        poser(packs/'152b-Iska-Cloudflare.zip','iska/Plage.gd')
        proteges = {a:poser(variante,a) for a in ('play/Controls.gd','play/Duel121L.gd','v188bis/Mission.gd')}
        (jeu/'project.godot').write_text('config_version=5\n[application]\nconfig/name="Nacre153Test"\n')
        parent=man['requires'][0]
        journal=jeu/'.temple_modules'/parent/'journal.json'
        journal.parent.mkdir(parents=True)
        journal.write_text(json.dumps(dict(id=parent, files=[])))
        print(variante.name, flush=True)
        for script, marque in [('150/Refus','REFUS_OK'), ('137b/banc/Installation','JOURNAL_OK 16 fichiers, 1 sauvegardes')]:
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
