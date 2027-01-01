"""Rejouer les assertions de liaison de la 140d contre le relais 141."""
from pathlib import Path
import runpy
import sys
from unittest.mock import patch

base = Path(__file__).resolve().parents[1] / "140d"
sys.path.insert(0,str(base))
import diagnostic

charger = diagnostic.charger
with patch.object(diagnostic,"charger",lambda _:charger("141")):
    runpy.run_path(str(base/"liaison.py"),run_name="__main__")
