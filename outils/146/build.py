"""Construit le complément sur le ZIP 145 inchangé. Argument facultatif pour une copie de travail."""
import hashlib, json, zipfile, sys
from pathlib import Path
src=Path(__file__).resolve().parent
repo=src.parents[1]
def sha(b):return hashlib.sha256(b).hexdigest()
original=repo/'correctifs/145-Iska-Plage.zip'
assert sha(original.read_bytes())=='8a9386a0bca509d455364957c81debaac0da518407cc1b4c77bc9c747d381669'
with zipfile.ZipFile(original) as z:
    parent=json.loads(z.read('manifest.json'))
    initial=z.read('payloads/iska/Plage.gd.bin')
s=initial.decode()
def change(old,new):
    global s
    assert s.count(old)==1,old
    s=s.replace(old,new)
change('func _ready():','''var bataille
var jouer
func demarrer146():
	if bataille or not interface.visible:return
	doigts.clear()
	souris=0
	pause=false
	interface.hide()
	bataille=preload("res://iska/Mission146.gd").new()
	add_child(bataille)
	bataille.installer(self)

func _ready():''')
change('interface.installer(self)','''interface.installer(self)
	jouer=interface.commande("Jouer la mission  •  146",demarrer146,21)
	jouer.name="Jouer146"
	jouer.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	jouer.offset_left=-144
	jouer.offset_right=144
	jouer.offset_top=-150
	jouer.offset_bottom=-92
	jouer.add_theme_stylebox_override("normal",interface.style(Color("08645b"),10))''')
change('func _input(e):','''func _input(e):
	if bataille:
		bataille.hud.commande(e)
		return''')
change('func _unhandled_input(e):','''func _unhandled_input(e):
	if bataille:return''')
change('func _process(dt):','''func _process(dt):
	if bataille:
		bataille.avancer(dt)
		return''')
files={'iska/Plage.gd':s.encode()}
for name in ['Mission146.gd','Front146.gd','Viseur146.gd','Scene146.gd']:
    files['iska/'+name]=(src/name).read_bytes()
entries=[dict(op='legacy',path='iska/Plage.gd',old=sha(initial),normalized=sha(initial),new=sha(files['iska/Plage.gd']))]
entries.extend(dict(op='write',path=k,sha256=sha(v)) for k,v in files.items() if k!='iska/Plage.gd')
key='146-iska-'+sha(json.dumps(entries,sort_keys=True).encode())[:12]
manifest=dict(id=key,requires=[parent['id']],title='146 • Iska • Assaut de Nacre',summary='Rouvre le projet, puis ISKA • Bataille de la plage et Jouer la mission. Pilote la canonnière, couvre les troupes, descends en rappel et prends l’avant-poste.',entries=entries)
out=repo/'correctifs/146-Assaut-Iska.zip'
with zipfile.ZipFile(out,'w') as z:
    def write(k,v):z.writestr(zipfile.ZipInfo(k),v,compress_type=zipfile.ZIP_DEFLATED)
    write('manifest.json',json.dumps(manifest,ensure_ascii=False,indent=2).encode())
    for k,v in files.items():
        write('payloads/'+k+'.bin',v)
        if len(sys.argv)>1:(Path(sys.argv[1])/k).write_bytes(v)
with zipfile.ZipFile(out) as z:assert not z.testzip()
print(key,out.stat().st_size,sha(out.read_bytes()))
