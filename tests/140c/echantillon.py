"""Faire lire par Godot le texte du second essai décodé par le vrai relais."""
import os
import tempfile
from unittest.mock import patch
from chat import charger, chat, ESSAI_2, ORDRE

with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
    print(charger()["lire140"](chat(ESSAI_2), ORDRE))
