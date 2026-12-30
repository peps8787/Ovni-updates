"""Depuis la racine du dépôt, python3 outils/123i/build.py [racine du jeu 123h]."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo
from hashlib import sha256
import json
import sys

base = Path(sys.argv[1]) if len(sys.argv)>1 else None
sources = {}
entries = []
payloads = {}

def anchor(rel, old, new):
    path = 'origine119/' + rel + '.gd'
    if base:
        original = (base / path).read_text(encoding="utf-8")
        current = sources.get(path, original)
        if original.count(old) != 1 or current.count(old) != 1 or new in current:
            raise ValueError(f"{path} passage incompatible ou ambigu {old!r}")
        sources[path] = current.replace(old, new)
    entries.append(dict(op='anchor', path=path, anchor=old, replacement=new))

for name in ['Jet', 'Pont', 'Vol']:
    path = 'embarquement123i/' + name + '.gd'
    data = Path(__file__).with_name(name+'.gd').read_bytes()
    if base and (base / path).exists():
        raise FileExistsError(path)
    entries.append(dict(op='write', path=path, sha256=sha256(data).hexdigest()))
    payloads['payloads/'+path+'.bin'] = data

op = 'play/Operation'
anchor(op, 'func _ready():', 'var original123i:=false\nfunc _ready():')
anchor(op, '\tgame=get_parent()', '''	game=get_parent()
	original123i=game.scene_file_path=="res://origine119/Test188.tscn"
	if original123i:
		game.pilot.cabine123e=preload("res://embarquement123i/Jet.gd").new()
		fuel=12.''')
anchor(op, '\n\tfuel=4.', '\n\tfuel=12. if original123i else 4.')
anchor(op, 'elif fuel>.22:\n\t\t\tgame.jet_on=true', '''elif fuel>.22:
			game.jet_on=true
			if original123i:game.pilot.cabine123e.demander()''')
anchor(op, 'and game.tools52.flying): fuel=4.', 'and game.tools52.flying): fuel=12. if original123i else 4.')
anchor(op, 'fuel=minf(4.,fuel+dt*.667)', 'fuel=minf(12.,fuel+dt*3.) if original123i else minf(4.,fuel+dt*.667)')
anchor(op, 'or g.deploying or g.story_survival() or g.suspended:', 'or (g.deploying and not (original123i and g.has_meta("cabine123i"))) or g.story_survival() or g.suspended:')
anchor('powers/Actions', 'if hit_set.has(g.index) or g.health<=0.0 or g.allied or g.escaped or g.deploying:', 'if hit_set.has(g.index) or g.health<=0.0 or g.allied or g.escaped or (g.deploying and not g.has_meta("cabine123i")):')
anchor('powers/Projection', 'or guard.deploying or guard.story_survival()', 'or (guard.deploying and not guard.has_meta("cabine123i")) or guard.story_survival()')
ship='characters/RearGunship'
anchor(ship, 'elif not friendly:\n\t\tequipe123.file188=true', '''elif not friendly:
		if world.scene_file_path=="res://origine119/Test188.tscn":equipe123=preload("res://embarquement123i/Vol.gd").new()
		equipe123.file188=true''')
anchor(ship, 'if world.enemies_static(): return', '''if world.enemies_static(): return
	if equipe123.has_method("vol"):
		equipe123.vol(self,dt)
		return''')
anchor(ship, 'dt*=.55','dt*=.35 if equipe123.has_method("vol") else .55')
goal='var goal:float=minf(ceiling,3.8 if game.pro_mode else game.observer_altitude) if game.jet_on else 0.'
anchor('engine/PlayerV2', goal, goal+'''
	if game.jet_on and game.manual and game.manual.original123i and not game.pro_mode and p.z>=49.:
		goal=minf(ceiling,maxf(goal,8.5))''')
hud='play/Controls'
anchor(hud, 'func _draw():', '''func jet123i(h:float):
	var actif:bool=op.game.jet_on
	var texte:="JETPACK" if not actif else "ARRÊTER"
	if op.game.pilot.cabine123e.dedans:texte="DÉCOLLER"
	var y:=h-297.
	button("Jet",texte,351,y,180,69,actif)
	draw_rect(Rect2(363,y+57,156,4),Color("354a60"))
	draw_rect(Rect2(363,y+57,156*clampf(op.fuel/12.,0.,1.),4),GOLD if op.fuel<3. else CYAN)

func _draw():''')
anchor(hud, 'if aide.panneau:\n\t\t\tfor i in 6:', '''if aide.panneau:
			if op.original123i:jet123i(h)
			for i in 6:''')
anchor(hud, 'if epure:\n\t\t\tvar avatar=op.game.corps2284', '''if epure:
			if op.original123i:jet123i(h)
			var avatar=op.game.corps2284''')
anchor(hud, '["JET",op.fuel,4.,GOLD]', '["JET",op.fuel,12. if op.original123i else 4.,GOLD]')
anchor(hud, 'button("Jet","Jetpack",173,h-300,143,58,op.game.jet_on)', '''if op.original123i:jet123i(h)
	else:button("Jet","Jetpack",173,h-300,143,58,op.game.jet_on)''')
anchor(hud, 'func press(id:int,at:Vector2):', '''func press(id:int,at:Vector2):
	if op.original123i and not (op.frozen or op.finished or menu or stats_open or combos_open or op.soutien188.pilote):
		if buttons.has("Jet") and buttons["Jet"].has_point(at):
			tap("Jet")
			return''')
# La patrouille d'ouverture utilise les deux transports réels dès le compte à rebours.
anchor('Parvis','add_child(duo)\n\t\t\tadd_child(preload("res://origine119/assaut/Escadrille.gd").new())','''add_child(duo)
			if manual.original123i:
				actions.command_ai.game=self
				transports188()
			add_child(preload("res://origine119/assaut/Escadrille.gd").new())''')
anchor('Parvis','func start188():','''var premiere123i:=false
func start188():
	premiere123i=false''')
anchor('Parvis','func transports188():','''func transports188():
	if manual and manual.original123i:
		if premiere123i:return
		premiere123i=true''')
esc='assaut/Escadrille'
anchor(esc,'func _ready():\n\tfor cote in [-1,1]:','''var originaux123i:=[]
func _ready():
	if get_parent().scene_file_path=="res://origine119/Test188.tscn":
		for s in get_tree().get_nodes_in_group("rear_transports"):
			if s.get_parent()==get_parent() and s.equipe123.has_method("vol"):originaux123i.append(s)
	for cote in [-1,1]:
		if originaux123i.size()==2:
			ombre123i(originaux123i[ombres.size()])
			continue''')
anchor(esc,'patrouille.append(v)\n\t\tvar ombre=MeshInstance3D.new()', '''patrouille.append(v)
		ombre123i(v)

func ombre123i(v):
		var ombre=MeshInstance3D.new()''')
anchor(esc,'func _process(dt):\n\tt+=dt','''func _process(dt):
	if originaux123i.size()==2:
		var restant:=false
		for i in 2:
			var s=originaux123i[i]
			if not is_instance_valid(s):
				ombres[i].hide()
				continue
			restant=true
			ombres[i].position=Vector3(s.position.x,-10.767,s.position.z)
			ombres[i].scale=Vector3.ONE*1.5
			ombres[i].material_override.albedo_color=Color(0,0,0,.4*(1.-smoothstep(-4.,10.,s.position.y)))
		if not restant:queue_free()
		return
	t+=dt''')
# Le plancher arrête les projectiles. Une visée sur la coque doit encore sélectionner le transport.
anchor('ztt/Battle53','if d.length()<85. and dot>score and not op.blocked(g.camera.position,n.global_position):','''if d.length()>=85. or dot<=score:continue
		if op.original123i and n.equipe123.has_method("vol"):
			var rayon=PhysicsRayQueryParameters3D.create(g.camera.position,n.global_position,4)
			rayon.exclude=[n.equipe123.coque.get_node("Pont123i").get_rid()]
			if not g.get_world_3d().direct_space_state.intersect_ray(rayon).is_empty():continue
		elif op.blocked(g.camera.position,n.global_position):continue
		if dot>score:''')
fingerprint=sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()
manifest=dict(id='123i-embarquement-'+fingerprint[:12],
    title='123i • Embarquement dans TEST 188 original',
    summary='Rouvre le projet. Oriente-toi vers B ou C et touche JETPACK. Marche vers une porte ou touche DÉCOLLER pour repartir.',
    requires=['123h-diagnostic-1fd7b49e876c'], entries=entries)
target=Path('correctifs/123i-Embarquement.zip')
with ZipFile(target,'w') as archive:
    for key, data in payloads.items():
        archive.writestr(ZipInfo(key),data)
    archive.writestr(ZipInfo('manifest.json'),json.dumps(manifest,ensure_ascii=False))
print(manifest['id'],sha256(target.read_bytes()).hexdigest())
