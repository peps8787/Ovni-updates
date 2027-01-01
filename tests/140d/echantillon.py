"""Injecter au banc le résultat du lecteur 140d dans l’ordre fixe de PISTES."""
import os
import tempfile
from unittest.mock import patch
from diagnostic import charger, miroir

with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
    print(charger("140d")["lire140"](miroir()))
