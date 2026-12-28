"""Construit le secours depuis les deux versions de Mise facile déjà publiées."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
RELEASES = HERE.parents[1] / "correctifs"
versions = []
files = {}


def digest(data):
    return sha256(data).hexdigest()


for v, expected in [
    ("109j", "c76470503051d8d717ba1b0574ab1b0464e75bbaa65347d3daac04f7f8ecb2d4"),
    ("109i", "cc1678ea51001952f52e98ed60cc23030c81bfc231c80d328c06111f51bdccf4"),
]:
    path = RELEASES / (v + "-Alina.zip")
    assert digest(path.read_bytes()) == expected
    with ZipFile(path) as source:
        manifest = json.loads(source.read("manifest.json"))
        hashes = {e["path"]: e.get("new") for e in manifest["entries"]}
        atelier = source.read("payloads/ovni/Atelier109.gd.bin")
        menu = source.read("payloads/ovni/Diagnostic47.gd.bin")
        assert digest(atelier) == hashes["ovni/Atelier109.gd"]
        assert digest(menu) == hashes["ovni/Diagnostic47.gd"]
        assert '"res://ovni/Atelier109.gd":"' + digest(atelier) + '"' in menu.decode()
        name = "AtelierSecours109k-" + v + ".dat"
        files["ovni/" + name] = atelier
        versions.append(dict(id=manifest["id"], version=v, diag=digest(menu),
                             sha=digest(atelier), source=name))

script = "ovni/AtelierSecours109k.gd"
template = (HERE / "AtelierSecours109k.gd.in").read_text(encoding="utf-8")
files[script] = template.replace("@VERSIONS@", json.dumps(versions, indent=2)).encode()
entries = [dict(op="write", path=p, sha256=digest(data)) for p, data in files.items()]
entries.append(dict(op="autoload", name="SecoursAtelier109k", path="res://" + script))
# Chemins indépendants de 109j pour pouvoir dépanner aussi une 109j en attente.
package = dict(id="109k-atelier-" + digest(files[script])[:12],
               title="109k • Secours Guardian pour Atelier109.gd",
               summary="Ferme et rouvre Godot, puis Menu IA → Restaurer Atelier109.gd si proposé. Compatible 109i et 109j.",
               requires=[versions[-1]["id"]], entries=entries)
target = RELEASES / "109k-Secours.zip"
with ZipFile(target, "w") as archive:
    payload = {"manifest.json": (json.dumps(package, ensure_ascii=False, indent=2) + "\n").encode()}
    payload.update({"payloads/" + p + ".bin": data for p, data in files.items()})
    for name, data in payload.items():
        archive.writestr(ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, compress_type=ZIP_DEFLATED, compresslevel=9)
with ZipFile(target) as archive:
    assert not archive.testzip() and target.stat().st_size <= 33554432
    assert sum(i.file_size for i in archive.infolist()) <= 67108864
print(package["id"], digest(target.read_bytes()))
