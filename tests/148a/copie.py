"""Copie de banc allégée. Seules les ressources immuables sont partagées."""
from pathlib import Path
import os
import shutil
import sys

base, sortie = map(Path, sys.argv[1:])
def copier(a, b):
    # Les scripts du jeu et les métadonnées sont copiés à part.
    if Path(a).suffix in (".gd",".cfg",".godot",".json",".uid",".import",".bin") and ".temple_modules" not in Path(a).parts:
        return shutil.copy2(a,b)
    if Path(a).name == "journal.json":
        return shutil.copy2(a,b)
    os.symlink(os.path.abspath(a),b)
    return b

shutil.copytree(base,sortie,copy_function=copier)
