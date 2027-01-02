"""Construit le correctif autonome de rendu, à partir de la scène installée en 145."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from hashlib import sha256
import json

source = Path(__file__).resolve().parent
packs = source.parents[1] / "correctifs"
scene = "iska/Plage.tscn"
with ZipFile(packs / "152b-Iska-Cloudflare.zip") as z:
    parent = json.loads(z.read("manifest.json"))["id"]
assert parent == "152b-iska-6a32bc532440"
with ZipFile(packs / "145-Iska-Plage.zip") as z:
    data = z.read("payloads/" + scene + ".bin")
old = sha256(data).hexdigest()
assert old == "033712ed53f10bc62a3dfcc05b74ce4f5963bea8e5cf9410a3a6c31bd12e0e4d"
texte = data.decode()
ancre = '[sub_resource type="ShaderMaterial" id="Estran"]'
assert texte.count(ancre) == 1 and texte.count("load_steps=29") == 1
texte = texte.replace("load_steps=29", "load_steps=30").replace(
    ancre, '[ext_resource type="Script" path="res://iska/nacre153/Rendu.gd" id="153"]\n\n' + ancre)
texte += '\n[node name="RenduNacre" type="Node" parent="."]\nscript = ExtResource("153")\n'
fichiers = {}
entrees = []
for chemin in sorted((source / "iska" / "nacre153").iterdir()):
    if chemin.suffix not in {".gd", ".gdshader", ".dat"}:
        continue
    nom = chemin.relative_to(source).as_posix()
    octets = chemin.read_bytes()
    fichiers["payloads/" + nom + ".bin"] = octets
    entrees.append(dict(path=nom, op="write", sha256=sha256(octets).hexdigest()))
assert len(entrees) == 15
fichiers["payloads/" + scene + ".bin"] = texte.encode()
entrees.append(dict(path=scene, op="legacy", old=old, normalized=old, new=sha256(texte.encode()).hexdigest()))
revision = sha256(json.dumps(entrees, sort_keys=True).encode()).hexdigest()[:12]
manifeste = dict(id="153-iska-"+revision, requires=[parent], entries=entrees,
                 title="153 • Iska • Plage de Nacre",
                 summary="Rivage animé, forêt, éclairage et ombres sur la plage jouable. Ferme et rouvre Godot après installation.")
fichiers["manifest.json"] = json.dumps(manifeste, ensure_ascii=False).encode()
sortie = packs / "153-Iska-Nacre.zip"
with ZipFile(sortie, "w") as z:
    for nom, octets in fichiers.items():
        z.writestr(ZipInfo(nom), octets, compress_type=ZIP_DEFLATED)
with ZipFile(sortie) as z:
    assert not z.testzip() and "project.godot" not in z.namelist()
    assert sortie.stat().st_size <= 33554432 and sum(i.file_size for i in z.infolist()) <= 67108864
print(manifeste["id"], sortie.name, sha256(sortie.read_bytes()).hexdigest())
