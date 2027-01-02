"""Rejouer les commandes 52e et reprendre seulement les cinq insertions de la 150."""
from argparse import ArgumentParser
from difflib import SequenceMatcher
import json
import os
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

from build import NOM, PACKS, empreinte

COMPAT = "150-Compat-52e.zip"
SCRIPT = "play/Controls.gd"
PAYLOAD = f"payloads/{SCRIPT}.bin"
ORIGINAL = "bbe47775bcfc04ca9146284972333accca9a3cf837ad10f74114c341352d27b8"
DEPART = "08b951672358bf4c6353f22cccac3365f23b45982ce468b04c0d854350871b9d"
AVANT = "2de2a46c6f9fd2aae84633c3cab876d65b550048fa4336c6f6c8a28da477c66b"
APRES = "6e2cb4a8392809dc661be0a9d3b490c9c9daca4f289fbec5242e5dcc749bd9fe"

# Un seul paquet par identifiant. Les deux variantes FPS ont été archivées à part.
PARCOURS = (
    "08-Grip-Saut", "19-Appui-V188", "21-Mission-Temple", "22-Iska-Temple",
    "25-Renforts-Gauche", "26-Appel-Renforts", "30-Fin-Temple", "48-Temple",
    "48b-Compat-FPS", "51-FPS", "52e-Temple", "53-FPS", "69-Dialogue",
    "107b-Chronos", "107d-Compat-FPS", "115-Temple", "118-Campagne-complete",
    "121n-Alina", "125b-Garde", "125c-Garde",
)


def historique(donnees):
    if empreinte(donnees) == AVANT:
        return donnees
    assert empreinte(donnees) == DEPART, "Source de Controls.gd inconnue"
    for nom in PARCOURS:
        dossier = PACKS.parent / "compatibilite" if nom.endswith("-Compat-FPS") else PACKS
        with ZipFile(dossier / (nom + ".zip")) as z:
            entrees = json.loads(z.read("manifest.json"))["entries"]
        for e in entrees:
            if e["path"] != SCRIPT:
                continue
            assert e["op"] == "anchor"
            avant, apres = e["anchor"].encode(), e["replacement"].encode()
            if apres not in donnees:
                assert donnees.count(avant) == 1, nom
                donnees = donnees.replace(avant, apres)
    assert empreinte(donnees) == AVANT
    return donnees


def adapter(standard, nouveau, variante):
    # Les numéros de ligne diffèrent sur 52e. Les passages voisins sont identiques.
    a, b = standard.splitlines(True), nouveau.splitlines(True)
    ajouts = 0
    for op, i, j, debut, fin in SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        assert op == "insert"
        gauche, droite = b"".join(a[i-3:i]), b"".join(a[j:j+3])
        assert variante.count(gauche + droite) == 1
        variante = variante.replace(gauche + droite, gauche + b"".join(b[debut:fin]) + droite)
        ajouts += 1
    assert ajouts == 5 and empreinte(variante) == APRES
    return variante


def construire(standard, variante, destination):
    assert empreinte((PACKS / NOM).read_bytes()) == ORIGINAL
    with ZipFile(PACKS / NOM) as z:
        contenu = {nom: z.read(nom) for nom in z.namelist()}
    m = json.loads(contenu["manifest.json"])
    entree, = (e for e in m["entries"] if e["path"] == SCRIPT)
    assert entree["old"] == empreinte(standard) and empreinte(variante) == AVANT
    contenu[PAYLOAD] = adapter(standard, contenu[PAYLOAD], variante)
    entree.update(old=AVANT, normalized=AVANT, new=APRES)
    contenu["manifest.json"] = json.dumps(m, ensure_ascii=False).encode()
    # Respecter l'ordre du ZIP initial pour les deux chemins finissant par play/Controls.gd.
    with ZipFile(destination, "w") as z:
        for nom, donnees in contenu.items():
            z.writestr(ZipInfo(nom), donnees, compress_type=ZIP_DEFLATED)
    print(m["id"], empreinte(destination.read_bytes()), destination.name)


if __name__ == "__main__":
    p = ArgumentParser()
    p.add_argument("source", type=Path, help="Controls.gd initial du jeu ou copie 149 avec 52e")
    args = p.parse_args()
    construire((Path(os.environ["BASE149"]) / SCRIPT).read_bytes(),
               historique(args.source.read_bytes()), PACKS / COMPAT)
