"""Tester une copie 121o importée, avec un profil jetable par scénario."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
spec=importlib.util.spec_from_file_location('banc121l', HERE.parent/'121l/banc.py')
ancien=importlib.util.module_from_spec(spec)
spec.loader.exec_module(ancien)


def tester(source, rep):
    jeu=rep/'jeu'
    shutil.copytree(source, jeu)
    for script in [*HERE.glob('*.gd'), HERE.parent/'121/Relance.gd', HERE.parent/'121/MiseFacile.gd',
                   HERE.parent/'121l/Mission.gd', HERE.parent/'121n/Bataille.gd', HERE.parent/'121l/Ecoute.gd']:
        shutil.copy(script,jeu)
    archive=rep/'121p-V188bis.zip'
    subprocess.run([sys.executable,'-B',ROOT/'outils/121p/build.py',archive],check=True)
    digest=ancien.sha(archive.read_bytes())
    url=f'https://github.com/peps8787/Ovni-updates/releases/download/maj-{digest[:16]}/{archive.name}'
    asset=dict(name=archive.name,size=archive.stat().st_size,digest='sha256:'+digest,browser_download_url=url)
    (rep/'page1.json').write_text(json.dumps([dict(published_at='2026-12-30T01:00:00Z',draft=False,prerelease=False,assets=[asset])]))
    def test(nom,succes,profil,*args):
        env={k:v for k,v in os.environ.items() if not k.startswith('XDG_')}
        env['HOME']=str(rep/profil)
        Path(env['HOME']).mkdir(exist_ok=True)
        cmd=[ancien.GODOT,'--headless','--fixed-fps','60','--quit-after','720','-s',nom+'.gd','--',*args]
        proc=subprocess.run(cmd,cwd=jeu,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=240,text=True)
        print(nom,proc.stdout,flush=True)
        assert not proc.returncode and succes in proc.stdout and 'SCRIPT ERROR' not in proc.stdout and 'Parse Error' not in proc.stdout and 'ERROR:' not in proc.stdout,nom
    test('MiseFacile','MISE_FACILE_OK','transition',str(rep),'121o',archive.name)
    ancien.verifier(jeu,archive)
    test('Relance','RELANCE_121p_OK','transition','121p')
    for nom,dat,identifiant in [('Pression121k','V121k','121k-hangar-ba1756bb9a56'),('Pilotage121','P121L','121L')]:
        if identifiant=='121L':
            with ancien.ZipFile(ROOT/'correctifs/121l-Alina.zip') as z:
                identifiant=json.loads(z.read('manifest.json'))['id']
        s=(HERE.parent/'121g/SecoursG.gd').read_text()
        s=s.replace('Experience121c.gd',nom+'.gd').replace('121d-pilote-7d0271d51635',identifiant)
        (jeu/'Controle.gd').write_text(s.replace('Secours109-E121g.dat','Secours109-'+dat+'.dat'))
        test('Controle','SECOURS_OK',nom,'--copie-jetable')
    test('Ecoute','ECOUTE_OK','ecoute')
    test('Passages','erreurs 0','passages')
    test('Assaut','VICTOIRE_BIS_OK','victoire')
    test('Assaut','DEFAITE_BIS_OK','defaite','defaite')
    if '--combat' in sys.argv:
        test('Assaut','CONTACT_OK','direct','direct')
        for mode in ['Test188','Campagne118']:
            test('Bataille','BATAILLE_OK','bataille'+mode,mode)
            test('Mission','HANGAR_OK','duel'+mode,mode)
    ancien.verifier(jeu,archive)
    print('BANC_121P_OK',flush=True)


if __name__=='__main__':
    with tempfile.TemporaryDirectory() as dossier:
        tester(Path(sys.argv[1]).resolve(), Path(dossier))
