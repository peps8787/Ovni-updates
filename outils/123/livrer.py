from pathlib import Path
from zipfile import ZipInfo,ZipFile,ZIP_STORED
import hashlib,json
archive=Path('123-Equipage.zip')
with ZipFile(archive) as z:
 manifest=json.loads(z.read('manifest.json'))
 assert z.testzip()==None
sha=hashlib.sha256(archive.read_bytes()).hexdigest()
gd=(Path(__file__).parent/"Installer123.gd").read_text().replace('__SHA123__',sha).replace('__ID123__',manifest['id'])
tscn=Path('InstallerNavettes123.tscn')
tscn.write_text('''[gd_scene load_steps=2 format=3]

[sub_resource type="GDScript" id="GDScript_123"]
script/source = '''+json.dumps(gd,ensure_ascii=False)+'''

[node name="InstallerNavettes123" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = SubResource("GDScript_123")
''')
with ZipFile('Navettes-123.zip','w',ZIP_STORED) as z:
 for fichier in [tscn,archive]:z.writestr(ZipInfo(fichier.name),fichier.read_bytes())
 z.writestr(ZipInfo('Credits-Navettes123.txt'),(Path(__file__).parent/"renfort123/Credits.txt").read_bytes())
 z.writestr(ZipInfo('Lire-123.txt'),(Path(__file__).parent/'Lire-123.txt').read_bytes())
print('Navettes-123.zip',Path('Navettes-123.zip').stat().st_size)
