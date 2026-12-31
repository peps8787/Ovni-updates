"""Depuis la racine du dépôt, GODOT=godot python3 tests/126g/test.py."""
import json
from textwrap import indent
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile

patch = Path('correctifs/126g-Marches.zip')
tests = Path('tests/126g')


def replay(root):
    data = {}
    for archive in sorted(Path('correctifs').glob('*.zip')):
        if not ('119' <= archive.name <= '126f-Jetpack.zip' or archive.name == '109-Chronos.zip'):
            continue
        if 'Reprise' in archive.name or '123f-Compat' in archive.name:
            continue
        with ZipFile(archive) as z:
            for e in json.loads(z.read('manifest.json'))['entries']:
                p = e['path']
                if not p.startswith(('origine119/', 'renfort123/', 'embarquement123i/', 'fuite126/', 'percee126e/', 'jet126f/', 'ovni/Depart.gd', 'ovni/Corps70.gd')):
                    continue
                payload = 'payloads/'+p+'.bin'
                if e['op'] in ('write', 'legacy') and payload in z.namelist():
                    if p.endswith('.gd'):
                        data[p] = z.read(payload).decode()
                    elif p in ['renfort123/B.dat', 'renfort123/C.dat']:
                        (root/p).parent.mkdir(exist_ok=True)
                        (root/p).write_bytes(z.read(payload))
                elif e['op'] == 'anchor' and p in data:
                    a, b = e['anchor'], e['replacement']
                    if data[p].count(a) == 1 and b not in data[p]:
                        data[p] = data[p].replace(a, b)
    for p, s in data.items():
        (root/p).parent.mkdir(parents=True, exist_ok=True)
        (root/p).write_text(s)
    assert 'variantes125' in data['ovni/Depart.gd']
    return data


def run(root, filename, check):
    result = subprocess.run([os.environ.get('GODOT', 'godot'), '--headless', '--quit-after', '20',
                             '-s', filename], cwd=root, env=dict(os.environ, HOME=str(root), XDG_CACHE_HOME=str(root)),
                            text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
    print(result.stdout[:3300])
    assert not result.returncode and check in result.stdout and 'ERROR:' not in result.stdout


with TemporaryDirectory() as tmp:
    root = Path(tmp)
    (root/'project.godot').write_text('config_version=5\n')
    data = replay(root)
    with ZipFile(patch) as z:
        manifest = json.loads(z.read('manifest.json'))
    dep = root/'.temple_modules'/manifest['requires'][0]
    dep.mkdir(parents=True)
    (dep/'journal.json').touch()
    shutil.copy(patch, root)
    shutil.copy(tests/'Installation.gd', root)
    run(root, 'Installation.gd', 'Jeu à jour')
    for e in manifest['entries']:
        if e['op'] == 'anchor':
            assert (root/e['path']).read_text().count(e['replacement']) == 1, e
    # Godot charge les vraies coques, équipages, contrôleurs et fichiers installés.
    # Les ressources absentes du dépôt sont remplacées dans cette copie uniquement.
    (root/'physics').mkdir()
    (root/'physics/Relief.gd').write_text('extends RefCounted\nstatic func height_at(z:float, _b=false)->float:return clampf((49.-z)*.36,-10.8,0.)\nstatic func width_at(z:float)->float:return 12.+.15*(z-49.)\n')
    (root/'vide.tscn').write_text('[gd_scene format=3]\n[node name="Vide" type="Node3D"]\n')
    (root/'origine119/assaut/Escadrille.gd').write_text('extends Node\nstatic func appareil():return null\n')
    (root/'origine119/temple93/ArmureTest.gd').write_text('extends Node\nstatic func equiper(_u,_n):pass\n')
    gunship = root/'origine119/characters/RearGunship.gd'
    gunship.write_text(gunship.read_text().replace('res://models/NavetteV188.glb', 'res://vide.tscn'))
    command = (root/'origine119/characters/Commandement.gd').read_text()
    # Rejouer aussi les neuf embarquements du jetpack sur les coques modifiées.
    banc = (tests.parent/'126f/Banc.gd').read_text()
    banc = banc.replace('percee126e/Percee.gd', 'marches126g/Marches.gd')
    banc = banc.replace('func fire_training(_unit,_point,_bord):tirs+=1', '')
    banc = banc.replace('print("VALIDÉ")', 'marches()')
    # L'extraction est maintenant accessible dès la descente.
    banc = banc.replace('assert(f.sortie.elapsed>5.2)', 'assert(f.sortie.equipe123.coque.get_node("Porte1_1").position.z>1.4)')
    banc += '\n'+(tests/'Marches.gd').read_text()
    for name in ['temple_manifest188', 'launch_transport']:
        i = command.index('func '+name+'(')
        j = command.find('\nfunc ', i+1)
        banc += '\n'+command[i:j if j > 0 else None]+'\n'
    parvis = (root/'origine119/Parvis.gd').read_text()
    ouverture = parvis[parvis.index('func transports188'):parvis.index('func reserve188')]
    banc = banc.replace('class Terrain extends Node3D:', 'class Terrain extends Node3D:\n'+indent(ouverture,'\t'))
    (root/'Banc.gd').write_text(banc)
    run(root, 'Banc.gd', 'VALIDÉ')
