"""Depuis Blender en arrière-plan, uniquement pour une source locale de confiance.

blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python convertir.py -- source.blend sortie.glb
"""
from pathlib import Path
import sys
import bpy

source, cible = (Path(s).resolve() for s in sys.argv[sys.argv.index('--') + 1:])
if not source.is_file() or source.suffix.lower() not in ('.blend', '.fbx', '.obj'):
    raise ValueError('Source .blend, .fbx ou .obj attendue')
if cible.suffix.lower() != '.glb' or cible.exists():
    raise ValueError('Choisir un nouveau nom de fichier GLB')
bpy.ops.wm.read_factory_settings(use_empty=True)
if source.suffix.lower() == '.blend':
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
elif source.suffix.lower() == '.fbx':
    bpy.ops.import_scene.fbx(filepath=str(source))
else:
    bpy.ops.wm.obj_import(filepath=str(source))
resultat = bpy.ops.export_scene.gltf(filepath=str(cible), export_format='GLB', export_animations=True,
                                    export_skins=True, export_cameras=False, export_lights=False)
if 'FINISHED' not in resultat or cible.stat().st_size < 24:
    raise RuntimeError('Conversion incomplète')
print('GLB prêt', cible.name)
