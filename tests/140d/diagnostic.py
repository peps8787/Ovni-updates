"""Rejeu local du diagnostic 140c. Aucun appel réseau, profil jetable."""
import json
import os
from pathlib import Path
import sys
import tempfile
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "140c"))
from chat import charger, chat

# Texte de 17 lignes du test REST sur téléphone. Le tirage des pistes
# n'était pas affiché. On teste la lecture avec l'ordre fixe de PISTES.
TEXTE = """A DUAL SPIN BLADE TWIST
B 2
C 35746
D 24684
E 75312
F 18642
G 59371
H 84268
I 31759
J 62486
K 97531
L 48264
M 13579
N 68426
O 37159
P 86428
Q 51739"""


def miroir(texte=TEXTE, fin="stop", **options):
    # Reconstituer uniquement les champs nécessaires de l'enveloppe.
    rep = chat(texte, fin, **options)
    rep["result"].update(response=texte, tool_calls=[])
    return rep


def refus(e, rep):
    try:
        e["lire140"](rep)
    except e["Refus140"] as exc:
        return exc.args[0], exc.detail
    raise AssertionError("Refus attendu sur le lecteur historique 140c")


def reproduire():
    e = charger("140c")
    assert len(TEXTE.splitlines()) == 17
    assert [s[0] for s in TEXTE.splitlines() if "9" in s] == list("GIKMOQ")
    assert refus(e, miroir()) == ("enveloppe", "plusieurs contenus")
    print("140c • réponse et choix identiques → plusieurs contenus")
    for cle in ["response", "choices"]:
        seul = {"result": {cle: miroir()["result"][cle]}}
        assert refus(e, seul) == ("piste", "valeur ou champ invalide")
    print("140c • chaque copie seule → valeur ou champ invalide")
    # Témoin de laboratoire seulement. La 140c publiée reste inchangée.
    temoin = TEXTE.replace("9", "8")
    assert refus(e, miroir(temoin)) == ("enveloppe", "plusieurs contenus")
    v = json.loads(e["lire140"](chat(temoin)))
    assert len(v) == 17 and v["saut"] == 2 and v["rythme"] == "35746"
    print("140c • témoin sans 9 et une seule copie → 17 champs valides")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as home, patch.dict(os.environ, HOME=home, ALINA_LOCAL_140=""):
        reproduire()
