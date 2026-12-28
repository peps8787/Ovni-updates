"""Rejoue l'installation dans des copies temporaires, sans toucher au projet de jeu."""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import os
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
PACKS = REPO / 'correctifs'
J = PACKS / '109j-Alina.zip'
K = PACKS / '109k-Secours.zip'
GODOT = shutil.which(os.environ.get('GODOT', 'godot'))
BUNDLE = Path(sys.argv[1]).resolve()
BASE = ['107-Chronos', '107b-Chronos', '107c-Chronos', '107d-Chronos',
        '107d-Compat-FPS', '107e-Chronos', '108-Chronos', '109-Chronos',
        '109-Compat-Play', '109b-Chronos', '109c-Chronos', '109-Corrigee',
        '109f-Alina', '109g-Secours', '109h-Alina', '109i-Alina']
ATELIER = 'ovni/Atelier109.gd'


def run(project, script, expected, *args):
    env = dict(os.environ, HOME=str(project.parent / ('home-' + project.name)))
    for key in ('XDG_DATA_HOME', 'XDG_CONFIG_HOME', 'XDG_CACHE_HOME'):
        env.pop(key, None)
    cmd = [GODOT, '--headless', '-s', script + '.gd', '--', *args]
    try:
        log = subprocess.check_output(cmd, cwd=project, env=env, stderr=subprocess.STDOUT,
                                      text=True, timeout=18)
    except subprocess.TimeoutExpired as e:
        print(e.stdout.decode())
        raise
    print(project.name, log.strip(), flush=True)
    assert expected in log and 'ERROR:' not in log


def verify(project, mode, marker):
    run(project, 'Verifier', marker, mode)


with TemporaryDirectory(prefix='test109k-') as tmp:
    root = Path(tmp)
    with ZipFile(BUNDLE) as z:
        z.extractall(root, [n for n in z.namelist() if n.startswith('v106/')])
    base = root / 'v106'
    for script in HERE.glob('*.gd'):
        shutil.copy(script, base)
    with ZipFile(PACKS / '106-Chronos.zip') as z:
        assert (base / 'ovni/Diagnostic47.gd').read_bytes() == z.read('payloads/ovni/Diagnostic47.gd.bin' if 'payloads/ovni/Diagnostic47.gd.bin' in z.namelist() else 'payloads/ovni/Diagnostic47.gd')
    # Le laboratoire officiel fournit déjà le menu 106 sans journal d'installation.
    marker = base / '.temple_modules/106-chronos-7405b45f8230/journal.json'
    marker.parent.mkdir(parents=True)
    marker.write_text('{}')
    packs = [(REPO / ('compatibilite' if '-Compat-' in n else 'correctifs') / (n+'.zip')) for n in BASE]
    run(base, 'Installer', 'INSTALLATION 13', *packs)
    assert sha256((base / ATELIER).read_bytes()).hexdigest() == 'b01c35bf87fc32695ad5976a4bf376f28acbaa161e8f6c048b7371a339d3d018'
    j = shutil.copytree(base, root / 'transition')
    run(j, 'Transition', 'TRANSITION_OK', J)
    assert sha256((j / ATELIER).read_bytes()).hexdigest() == '0c0c26f885f3822d82de08ba7ad0df534ee216c44b9f4ac046a9ab07e5b9a31a'
    if len(sys.argv)>2:
        run(j, 'MiseFacile', 'MISE_FACILE_OK', str(Path(sys.argv[2]).resolve()))
    else:
        run(j, 'Installer', 'INSTALLATION 1', K)
    verify(j, 'ok', 'GUARDIAN_CHRONOS_SELECTION_OK')
    run(j, 'Installer', 'INSTALLATION 0', K)
    pending = shutil.copytree(base, root / 'attente')
    with (pending / ATELIER).open('ab') as f:
        f.write(b'\n# test\n')
    run(pending, 'Installer', 'INSTALLATION 1', J, K)
    verify(pending, '109i', 'RESTAURATION_OK 109i')
    run(pending, 'Transition', 'RELANCE_OK', J)
    verify(pending, 'ok', 'GUARDIAN_CHRONOS_SELECTION_OK')
    for test in ('ancien', 'absent', 'secours', 'journal', 'change', 'actif'):
        p = shutil.copytree(j, root / test)
        if test == 'actif':
            verify(p, test, 'STOP_OK')
            continue
        if test == 'absent':
            (p / ATELIER).unlink()
        else:
            shutil.copyfile(base / ATELIER, p / ATELIER)
        if test == 'secours':
            (p / 'ovni/AtelierSecours109k-109j.dat').write_text('altéré')
            verify(p, 'refus', 'REFUS_OK')
        elif test == 'journal':
            path = next((p / '.temple_modules').glob('109j-alina-*/journal.json'))
            path.write_text('{}')
            verify(p, 'refus', 'REFUS_OK')
        elif test == 'change':
            verify(p, test, 'CHANGEMENT_OK')
        else:
            verify(p, '109j', 'RESTAURATION_OK 109j')
            verify(p, 'ok', 'GUARDIAN_CHRONOS_SELECTION_OK')
    print('RECETTE_109K_OK')
