"""145. Dossier source du projet autonome en argument, ou reconstruction à partir du paquet archivé."""
from pathlib import Path
import sys, json, hashlib, zipfile
base=Path(__file__).resolve().parents[2]
zips=base/'correctifs'
dest=zips/'145-Iska-Plage.zip'
def sha(blob):return hashlib.sha256(blob).hexdigest()
ext='atelier128/Extension.gd'
with zipfile.ZipFile(zips/'144-Duel.zip') as z:
    parent=json.loads(z.read('manifest.json'))
    assert parent['id']=='144-duel-e2a387e3ae90'
    initial=z.read('payloads/'+ext+'.bin')
    assert sha(initial)==next(e['new'] for e in parent['entries'] if e['path']==ext)
assert initial.count(b'CHRONOS   /   144')==2
s=initial.decode().replace('CHRONOS   /   144','CHRONOS   /   145')
s=s.replace('func _ready():','func _ready():\n\tget_tree().node_added.connect(preload("res://iska/Acces.gd").detecter)')
assert s.count('Acces.gd')==1
files={ext:s.encode()}
if len(sys.argv)>1:
    src=Path(sys.argv[1])/'iska'
    for f in sorted(src.rglob('*')):
        if f.suffix not in ['.res','.gd','.gdshader','.tscn','.txt'] or f.name in ['TABA.res','Armure.gdshader']:continue
        rel=f.relative_to(src.parent).as_posix()
        data=f.read_bytes()
        if f.name=='Plage.tscn':
            txt=data.decode()
            for dossier,nom in [('play','iska.glb'),('play','Nacre.glb'),('models','NavetteV188.glb'),('materials','Armure.gdshader'),('textures','Mineral.png')]:
                txt=txt.replace('res://iska/modeles/'+nom,'res://'+dossier+'/'+nom)
            assert txt.count('mesh = ExtResource("11")')==2 and 'TABA.res" id="11"' in txt
            data=('\n'.join(x for x in txt.splitlines() if 'TABA.res"' not in x and x!='mesh = ExtResource("11")')+'\n').encode()
        elif f.name=='Plage.gd':
            txt=data.decode()
            assert txt.count('func _ready():')==1
            data=txt.replace('func _ready():','''func _ready():
	# Réutiliser la coque B déjà installée, sans dupliquer les textures.
	var coque=preload("res://renfort123/Flotte.gd").coque(self,1)
	if is_instance_valid(coque):
		$Canonnieres/TABA_1.mesh=coque.mesh
		$Canonnieres/TABA_2.mesh=coque.mesh
		coque.free()''').encode()
        files[rel]=data
else:
    with zipfile.ZipFile(dest) as z:
        for e in json.loads(z.read('manifest.json'))['entries']:
            if e['path']!=ext:
                data=z.read('payloads/'+e['path']+'.bin')
                assert sha(data)==e['sha256']
                files[e['path']]=data
entries=[]
for path,data in sorted(files.items()):
    e=dict(path=path,op='write',sha256=sha(data))
    if path==ext:e=dict(path=path,op='legacy',old=sha(initial),normalized=sha(initial),new=sha(data))
    entries.append(e)
uid='145-iska-'+sha(json.dumps(entries).encode())[:12]
m=dict(id=uid,requires=[parent['id']],entries=entries,title='145 • Iska • Bataille de la plage',summary='Relance le projet. Dans le menu, touche ISKA • Bataille de la plage. Six vues, 350 droïdes, 203 soldats, chars et canonnières. Ébauche animée, sans progression de campagne.')
with zipfile.ZipFile(dest,'w') as z:
    def write(path,data):z.writestr(zipfile.ZipInfo(path),data,compress_type=zipfile.ZIP_DEFLATED)
    for path,data in sorted(files.items()):write('payloads/'+path+'.bin',data)
    write('manifest.json',json.dumps(m,ensure_ascii=False).encode())
with zipfile.ZipFile(dest) as z:
    assert not z.testzip() and sum(i.file_size for i in z.infolist())<=67108864
assert dest.stat().st_size<=33554432
print(uid,len(entries),dest.stat().st_size,sha(dest.read_bytes()))
