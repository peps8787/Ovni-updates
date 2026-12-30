"""Reproduire le correctif à partir de la seule archive publique 121y."""
from hashlib import sha256
import json
from pathlib import Path
import sys
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / "correctifs/121y-Duel.zip"
EXPECTED = "152ab74c75405b08019ed480eed007dfe52e7b0785290ee5b4847507b0018acc"
VERSION = "121y-bis"
DIAG, LAB, AUTO = "Diagnostic47.gd", "Atelier109.gd", "Autonomie107.gd"
RESCUE, WORKSHOP, SEARCH = "Secours109.gd", "AtelierSecours109k.gd", "RechercheSecours109g.gd"


def digest(data):
    return sha256(data).hexdigest()


def replace(s, old, new, n=1):
    if s.count(old) != n:
        raise ValueError(f"Passage inattendu dans la source 121y • {old}")
    return s.replace(old, new)


def build(dest):
    if digest(BASE.read_bytes()) != EXPECTED:
        raise ValueError("Archive 121y inconnue")
    with ZipFile(BASE) as z:
        parent = json.loads(z.read("manifest.json"))["id"]
        before = {name: z.read("payloads/ovni/" + name + ".bin")
                  for name in (DIAG, LAB, AUTO, RESCUE, WORKSHOP, SEARCH)}
    # Les noms des fonctions et le protocole de veille 121x restent stables.
    lab = replace(before[LAB].decode(), "Laboratoire 121x", "Laboratoire " + VERSION)
    lab = replace(lab, "Alina 121x • combat", "Alina " + VERSION + " • combat")
    lab_sha = digest(lab.encode())
    auto_sha = digest(before[AUTO])
    diag = replace(before[DIAG].decode(), "121x", VERSION, 4)
    diag = replace(diag, digest(before[LAB]), lab_sha)
    diag_sha = digest(diag.encode())
    if '"res://ovni/Autonomie107.gd":"' + auto_sha + '"' not in diag:
        raise ValueError("La copie de secours ne correspond pas à Guardian")
    uid = VERSION + "-relance-" + diag_sha[:12]
    copies = {"Secours109-D121y-bis.dat": diag.encode(),
              "AtelierSecours109k-121y-bis.dat": lab.encode(),
              "Secours109-A121y.dat": before[AUTO]}
    result = {DIAG: diag.encode(), LAB: lab.encode(), **copies}
    for name in [RESCUE, WORKSHOP, SEARCH]:
        text = before[name].decode()
        original = next(line for line in text.splitlines() if '"id": "' + parent + '"' in line)
        entry = json.loads(original.strip().rstrip(","))
        if entry["diag"] != digest(before[DIAG]):
            raise ValueError(name)
        entry.update(id=uid, version=VERSION, diag=diag_sha)
        if name == RESCUE:
            entry["auto"] = auto_sha
            # La récupération de la 121y doit elle aussi viser le bon fichier.
            fixed = original.replace(json.loads(original.strip().rstrip(","))["auto"], auto_sha)
            text = replace(text, original, fixed)
            original = fixed
            text = replace(text, '"121y"]', '"121y","121y-bis"]', 6)
            text = replace(text, 'const SOURCES := {', 'const SOURCES := {\n'
                           f'  "{diag_sha}": "Secours109-D121y-bis.dat",\n'
                           f'  "{auto_sha}": "Secours109-A121y.dat",')
        elif name == WORKSHOP:
            entry.update(sha=lab_sha, source="AtelierSecours109k-121y-bis.dat")
        else:
            text = replace(text, '"121y"]', '"121y","121y-bis"]')
            # Préserver les trois journaux de référence malgré la nouvelle tête.
            table = json.loads(text.split("const VERSIONS = ", 1)[1].split("]", 1)[0] + "]")
            for i, version in [(16, "121c"), (34, "109r"), (40, "109f")]:
                if table[i]["version"] != version:
                    raise ValueError("Historique de recherche inattendu")
                text = replace(text, f"confirme(VERSIONS[{i}])", f"confirme(VERSIONS[{i+1}])")
        row = "  " + json.dumps(entry, ensure_ascii=False) + ","
        result[name] = replace(text, original, row + "\n" + original).encode()
    entries = []
    dest.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(dest, "w") as archive:
        def add(path, data):
            archive.writestr(ZipInfo(path, (2026, 12, 30, 0, 0, 0)), data,
                             compress_type=ZIP_DEFLATED, compresslevel=9)
        for name, data in result.items():
            path = "ovni/" + name
            if name in copies:
                entries.append(dict(path=path, op="write", sha256=digest(data)))
            else:
                h = digest(before[name])
                entries.append(dict(path=path, op="legacy", old=h, normalized=h, new=digest(data)))
            add("payloads/" + path + ".bin", data)
        manifest = dict(id=uid, requires=[parent], entries=entries,
                        title="121y-bis • Affichage et secours",
                        summary="Corrige la version affichée et la sauvegarde de secours d’Alina. Ferme puis rouvre le projet.")
        add("manifest.json", json.dumps(manifest, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()))


if __name__ == "__main__":
    build(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "correctifs/121y-bis.zip")
