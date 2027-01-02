"""Conserver la scène 153 avec le terrain 154 et le relais 155 à côté de la 156."""
import json
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ici = Path(__file__).resolve().parent
packs = ici.parents[1] / "correctifs"
choix = (ici / "Choix.gdpart").read_text()
sources = {149:"149-Iska-Escouade", 153:"153-Iska-Nacre", 154:"154-Iska-Groq",
           155:"155-Alina-Relais", 156:"156-Iska-Littoral"}

def lire(version, fichier):
    with ZipFile(packs / (sources[version]+".zip")) as z:
        return z.read("payloads/iska/"+fichier+".bin").decode()

def interface(texte, version):
    texte = texte.replace("\tinstaller149()\n\tinstaller150()", "\tinstaller149()\n\tinstaller157()\n\tinstaller150()")
    texte = texte.replace("ATELIER  155", "ATELIER  157").replace("ATELIER  156", "ATELIER  157")
    texte = texte.replace('"carte":"Iska • Plage de Nacre"', '"carte":"Iska • Plage de Nacre • Version %d"' % version)
    return texte + choix.replace("@VERSION@", str(version))

# Les ressources lourdes et les protections du jeu restent partagées.
v1 = {"Plage.gd":155, "Mission146.gd":154, "Front146.gd":154, "Direction150.gd":154,
      "Equipe149.gd":149, "nacre153/Rendu.gd":154, "nacre153/Rivage.gdshader":154}
def chemins(texte):
    for nom in v1:
        texte = texte.replace("res://iska/"+nom, "res://iska/v1_157/"+nom)
    return texte

contenu = {}
for nom, version in v1.items():
    texte = chemins(lire(version, nom))
    if nom=="Plage.gd":
        texte = interface(texte.replace('"objectif_xz":[0,-29]', '"objectif_xz":[0,-101]'), 1)
    contenu["iska/v1_157/"+nom] = texte.encode()
contenu["iska/PlageV1.tscn"] = chemins(lire(153,"Plage.tscn")).encode()
avant = lire(156,"Plage.gd")
contenu["iska/Plage.gd"] = interface(avant, 2).encode()
entrees = []
for chemin, data in contenu.items():
    h = sha256(data).hexdigest()
    if chemin=="iska/Plage.gd":
        old = sha256(avant.encode()).hexdigest()
        entrees.append(dict(path=chemin,op="legacy",old=old,normalized=old,new=h))
    else:
        entrees.append(dict(path=chemin,op="write",sha256=h))
with ZipFile(packs / "156-Iska-Littoral.zip") as z:
    parent = json.loads(z.read("manifest.json"))["id"]
manifest = dict(id="157-iska-"+sha256(b"".join(contenu.values())).hexdigest()[:12],
                requires=[parent],entries=entrees,title="157 • Bataille d’Iska • Deux plages",
                summary="Dans Iska, choisis Version 1 (96 m) ou Version 2 (300 m), puis Mission originale.")
with ZipFile(packs / "157-Iska-Deux-Plages.zip","w") as z:
    for nom, data in contenu.items():
        z.writestr(ZipInfo("payloads/"+nom+".bin"),data,compress_type=ZIP_DEFLATED)
    z.writestr(ZipInfo("manifest.json"),json.dumps(manifest,ensure_ascii=False).encode(),compress_type=ZIP_DEFLATED)
