"""Construit le correctif à partir du GLB fourni ou du ZIP 135 publié."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

here = Path(__file__).resolve().parent
patches = here.parents[1] / "correctifs"
dest = patches / "135-Ahsoka-Ecole.zip"
glb = "ahsoka135/[XP]Ahsoka_Model.glb"

def digest(data):
    return sha256(data).hexdigest()

if len(sys.argv) > 1:
    model = Path(sys.argv[1]).read_bytes()
else:
    with ZipFile(dest) as published:
        model = published.read(f"payloads/{glb}.bin")
assert digest(model) == "41d3f229b00d647d714b825276816bab970e060e3c40ba3eead8f359bd43a606"
with ZipFile(patches / "134-Compagnons.zip") as previous:
    dep = json.loads(previous.read("manifest.json"))["id"]
assert dep == "134-auto-69453fb5665b"

# Empreintes après 133 + 134. Une installation manuelle du GLB possède
# déjà les neuf fichiers cibles. Le lanceur laisse tout fichier identique en place.
old = {
    "ahsoka133/Corps.gd": "010b1391def4dae29621090f41e18dfe42b8cb754167314ba3fe8daf46f3f06c",
    "auto134/Labo.gd": "22264009df3beb6b0f02a4e0481f899e16172cc3b6509f62522411a32c746898",
    "auto134/Ecole.gd": "634e45b26d6b0f7f676f41ca8aa718bb560c6ee81923007b7f714d2f0d5bfac2",
    "ahsoka133/Alliee.gd": "ca8ae44458c4f2dbc96413d932e08a9572c190bb82999062f580b2b244ca0900",
}
files = {glb + ".import": b'[remap]\n\nimporter="keep"\n', glb: model}
for name in ["ahsoka135/EcoleCorps.gd", "ahsoka135/ProgrammeCorps.gd", "ahsoka135/Os.json", *old]:
    files[name] = (here / name).read_bytes()

# old vide autorise un nouveau fichier absent et refuse une autre version locale.
entries = [dict(op="legacy", path=k, old=old.get(k, ""), normalized=old.get(k, ""), new=digest(v))
           for k, v in files.items()]
anchor = 'titre.text!="CHRONOS   /   134":\n\t\t\t\ttitre.text="CHRONOS   /   134"'
entries.append(dict(op="anchor", path="atelier128/Extension.gd",
                    anchor=anchor, replacement=anchor.replace("134", "135")))
key = digest(json.dumps(entries, sort_keys=True).encode())[:12]
manifest = dict(id="135-ecole-" + key, requires=[dep], entries=entries,
                title="135 • Ahsoka et l’école d’Alina",
                summary="Modèle GLB original et essais quotidiens. Rouvre Godot puis Mes compagnons → Ahsoka • Auto → École.")
with ZipFile(dest, "w") as archive:
    archive.writestr(ZipInfo("manifest.json"), json.dumps(manifest, ensure_ascii=False), compress_type=ZIP_DEFLATED)
    for k, data in files.items():
        archive.writestr(ZipInfo(f"payloads/{k}.bin"), data, compress_type=ZIP_DEFLATED)
print(manifest["id"], dest.name, dest.stat().st_size, digest(dest.read_bytes()))
