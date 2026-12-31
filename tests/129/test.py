"""GODOT=/chemin/godot python3 tests/129/test.py /chemin/jeu128 [lots|import export.json [ancien.json]]"""
from pathlib import Path
import tempfile, os, sys, json, shutil, subprocess
from hashlib import sha256
from zipfile import ZipFile

here=Path(__file__).resolve().parent
repo=here.parents[1]
patch=repo/'correctifs'/'129-Memoire-Alina.zip'
source=Path(sys.argv[1]).resolve()
args=sys.argv[2:] or ['synthetique']
assert args[0] in ['synthetique','lots','import']
args[1:]=[str(Path(x).resolve()) for x in args[1:]]
assert len(args)==1 if args[0]=='synthetique' else len(args) in [2,3]
assert (source/'project.godot').exists() and not (source/'memoire129').exists()
with ZipFile(patch) as z:
    assert z.testzip() is None
    manifest=json.loads(z.read('manifest.json'))
    assert manifest['requires']==['128-packs-63e0d70a3b64']
    assert (source/'.temple_modules'/manifest['requires'][0]/'journal.json').exists()
    assert len(z.namelist())==5
    for e in manifest['entries']:
        if e['op']=='write':
            assert e['path'].startswith('memoire129/')
            assert z.read('payloads/'+e['path']+'.bin')==(repo/'outils/129'/e['path']).read_bytes()
        elif e['op']=='anchor':
            assert e['path'] in ['atelier128/'+n+'.gd' for n in ('Depot','Formats','Bibliotheque')]
        else:
            assert e['op']=='autoload' and e['name']=='MemoireAlina129'

def lancer(script,options):
    r=subprocess.run([os.environ.get('GODOT','godot'),'--headless','--fixed-fps','60','--quit-after','2400',
        '-s',str(here/script),'--',*options],cwd=jeu,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,
        text=True,timeout=140,check=True)
    print(r.stdout,flush=True)
    return r.stdout

with tempfile.TemporaryDirectory() as dossier:
    jeu=Path(dossier)/'jeu'
    profil=Path(dossier)/'profil'
    profil.mkdir()
    env=dict(os.environ,HOME=str(profil),XDG_DATA_HOME=str(profil/'data'),XDG_CONFIG_HOME=str(profil/'config'),
             XDG_CACHE_HOME=str(profil/'cache'),ALINA_TEST_129='1')
    shutil.copytree(source,jeu)
    gardes=['ovni/Diagnostic47.gd','ovni/Atelier109.gd','ovni/Autonomie107.gd','ovni/Memoire109.gd',
            'ovni/Depart.gd','alina123m/Analyse.gd','examen127/Examen.gd']
    avant={p:sha256((jeu/p).read_bytes()).digest() for p in gardes}
    # Sur 4.4.1 la 128 déjà chargée peut signaler get_size pendant la transition.
    trace=lancer('Installation.gd',[str(patch.parent),patch.name])
    assert 'INSTALLATION 1 •' in trace and 'RELANCE 0 • Jeu à jour' in trace
    journal=json.loads((jeu/'.temple_modules'/manifest['id']/'journal.json').read_text())
    assert len(journal['files'])==7
    for f in journal['files']:
        assert sha256((jeu/f['path']).read_bytes()).hexdigest()==f['after_sha']
    assert (jeu/'project.godot').read_text().count('MemoireAlina129=')==1
    assert all(sha256((jeu/p).read_bytes()).digest()==h for p,h in avant.items())
    trace=lancer('Banc.gd',args)
    assert 'ERROR:' not in trace and 'BANC_OK 129' in trace
