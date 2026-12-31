"""GODOT=/chemin/godot python3 tests/128/test.py ../Ovni"""
from pathlib import Path
import tempfile, os, sys, json, shutil, subprocess, struct
from hashlib import sha256
from zipfile import ZipFile, ZIP_DEFLATED

here=Path(__file__).resolve().parent
repo=here.parents[1]
patches=repo/'correctifs'
source=Path(sys.argv[1]).resolve()
patch=patches/'128-Packs-Alina.zip'
godot=os.getenv('GODOT','godot')

def run(script,expected,*args):
    env=dict(os.environ, HOME=str(home),XDG_CACHE_HOME=str(home),XDG_DATA_HOME=str(home/'data'),XDG_CONFIG_HOME=str(home/'conf'))
    result=subprocess.run([godot,'--headless','--quit-after','25','-s',script,'--',*args],
        cwd=root,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=140)
    print(result.stdout[:5000],flush=True)
    assert not result.returncode and expected in result.stdout and 'ERROR:' not in result.stdout

def extraire(archive,entry,path):
    with ZipFile(patches/archive) as z:
        (root/path).parent.mkdir(exist_ok=True,parents=True)
        (root/path).write_bytes(z.read('payloads/'+entry))

def inventaire():
    return {f.relative_to(root):sha256(f.read_bytes()).hexdigest() for f in root.rglob('*') if f.is_file() and f.name!='project.godot'}

with tempfile.TemporaryDirectory() as tmp:
    root=Path(tmp)/'jeu'
    home=Path(tmp)/'profil'
    root.mkdir()
    home.mkdir()
    for f in here.glob('*.gd'): shutil.copy(f,root)
    shutil.copy(source/'project.godot',root)
    extraire('109-Chronos.zip','ovni/Depart.gd.bin','ovni/Depart.gd')
    launcher=root/'ovni/Depart.gd'
    with ZipFile(patches/'125d-File.zip') as z:
        for e in json.loads(z.read('manifest.json'))['entries']:
            if e['path']=='ovni/Depart.gd':
                assert launcher.read_text().count(e['anchor'])==1
                launcher.write_text(launcher.read_text().replace(e['anchor'],e['replacement']))
    extraire('123m-Alina.zip','alina123m/Analyse.gd.bin','alina123m/Analyse.gd')
    d=root/'.temple_modules/123m-analyse-00f96714d915'
    d.mkdir(parents=True)
    (d/'journal.json').touch()
    extraire('14-Iska.zip','play/iska.glb','play/iska.glb')
    shutil.copy(source/'play/hall.json',root/'play')
    (root/'models').mkdir()
    for name in ['NavetteV188','GardeLoin','Gant','G2VeteranLoin','OfficierLoin']:
        shutil.copy(source/'models'/(name+'.glb'), root/'models')
    for f in [patches/'127-Examen-Alina.zip',patch]:shutil.copy(f,root)
    run('Installation.gd','INSTALLATION_OK','127-Examen-Alina.zip')
    initial=inventaire()
    run('Installation.gd','INSTALLATION_OK',patch.name)
    apres=inventaire()
    assert all(apres[k]==v for k,v in initial.items())
    with ZipFile(patch) as z:
        m=json.loads(z.read('manifest.json'))
        assert m['requires']==['127-examen-954f90158e8e']
        for e in m['entries']:
            if e['op']=='autoload':continue
            assert e['op']=='write' and e['path'].startswith('atelier128/')
            assert apres[Path(e['path'])]==e['sha256']
        assert len(json.loads((root/'.temple_modules'/m['id']/'journal.json').read_text())['files'])==len(m['entries'])-1
    print('127 inchangée, journal et empreintes vérifiés')
    corpus=Path(tmp)/'ressources'
    corpus.mkdir()
    for f in (source/'models').glob('Commandant*'):
        if f.suffix!='.import':shutil.copy(f,corpus)
    (corpus/'bleu.tres').write_text('[gd_resource type="StandardMaterial3D" format=3]\n[resource]\nalbedo_color = Color(0, 0, 1, 1)\n')
    (corpus/'ressource.tscn').write_text('[gd_scene format=3]\n[ext_resource type="Script" path="res://test.gd" id="1"]\n')
    (corpus/'test.gd').write_text('extends Node\nfunc _ready():\n\tassert(false)\n')
    (corpus/'matiere.mtl').write_text('newmtl bleu\nKd 0 0 1\nmap_Kd Commandant_1.png\n')
    (corpus/'forme.obj').write_text('mtllib matiere.mtl\nv 0 0 0\nv 0 1 0\nv 1 1 0\nv 1 0 0\nusemtl bleu\nf 1 2 3 4\n')
    (corpus/'inconnu.xyz').write_bytes(b'\x11\x12\x13')
    (corpus/'manque.gltf').write_text('{"asset":{"version":"2.0"},"buffers":[{"uri":"../prive.bin","byteLength":4}]}')
    with ZipFile(Path(tmp)/'pack.zip','w',compression=ZIP_DEFLATED) as z:
        z.writestr('projet/points.bin',struct.pack('<9f',0,0,0,0,1,0,1,0,0))
        z.writestr('projet/triangle.gltf',json.dumps(dict(asset=dict(version='2.0'),buffers=[dict(uri='points.bin',byteLength=36)],
          bufferViews=[dict(buffer=0,byteLength=36)],accessors=[dict(bufferView=0,componentType=5126,count=3,type='VEC3',min=[0,0,0],max=[1,1,0])],
          meshes=[dict(primitives=[dict(attributes=dict(POSITION=0))])],nodes=[dict(mesh=0)],scenes=[dict(nodes=[0])],scene=0)))
        z.writestr('projet/code.py','raise Exception("ne pas exécuter")')
        z.write(source/'Alina_Image_0.jpg','projet/texture.jpg')
    with ZipFile(Path(tmp)/'refus.zip','w') as z:z.writestr('../test.gd','assert(false)')
    run('Banc.gd','BANC_OK',tmp)
    avant={f:sha256(f.read_bytes()).hexdigest() for f in home.rglob('etape-*.json')}
    run('Reprise.gd','REPRISE_OK')
    assert all(sha256(f.read_bytes()).hexdigest()==v for f,v in avant.items())
    print('Relecture et conservation de',len(avant),'étapes')
