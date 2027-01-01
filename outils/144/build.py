"""Reconstituer la base publiée, vérifier les empreintes et écrire la mise à jour 144."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
PACKS = HERE.parents[1] / "correctifs"
NOM = "144-Duel.zip"
PARENT = "143-duree-4d7344d21d82"
BASE_SHA = "47e73549ce131574d08e1cbbfa26ef7eada74fe1fe24cfe89660154e4c7b812b"


def digest(data):
    return sha256(data).hexdigest()


def sources():
    extension = "atelier128/Extension.gd"
    ecole = "auto134/Ecole.gd"
    corps = "ahsoka133/Corps.gd"
    alliee = "ahsoka133/Alliee.gd"
    libre = "auto134/PartitionLibre.gd"
    original = {}
    for version, fichiers in (("138", [corps]), ("142", [ecole]), ("143", [alliee, libre, extension])):
        archive, = PACKS.glob(version + "-*.zip")
        with ZipFile(archive) as z:
            m = json.loads(z.read("manifest.json"))
            if version == "143":
                assert digest(archive.read_bytes()) == BASE_SHA and m["id"] == PARENT
            for k in fichiers:
                e, = (e for e in m["entries"] if e["path"] == k)
                data = z.read("payloads/" + k + ".bin")
                assert digest(data) == e.get("new", e.get("sha256"))
                original[k] = data.decode()
    src = original.copy()
    for path in [corps, alliee, libre]:
        src[path] = (HERE / Path(path).name).read_text()
    assert src[extension].count("CHRONOS   /   143") == 2
    src[extension] = src[extension].replace("CHRONOS   /   143", "CHRONOS   /   144")
    # Inclure les variantes historiques dans la rotation, après les créations libres.
    src[ecole] = src[ecole].replace("func debut_geste(repos=false):",
                                     "func debut_geste(repos=false,duel=false):")
    src[ecole] = src[ecole].replace("if not choix and not repos:choix=anciens",
                                     "if not repos and (duel or not choix):choix=anciens+choix")
    return original, src

def construire():
    original, src = sources()
    dest = PACKS / NOM
    entries = []
    with ZipFile(dest, "w") as archive:
        def ecrire(k, data):
            archive.writestr(ZipInfo(k), data, compress_type=ZIP_DEFLATED)
        for k, texte in sorted(src.items()):
            data = texte.encode()
            ancien = digest(original[k].encode())
            assert ancien != digest(data)
            entries.append(dict(path=k, op="legacy", old=ancien, normalized=ancien, new=digest(data)))
            ecrire(f"payloads/{k}.bin", data)
        uid = "144-duel-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="144 • Duel à deux lames",
                         summary="Rouvre Godot et entre au Temple avec Alina en Libre ou Menaces. Garde rapprochée, assauts à deux lames, parades et reprises en temps réel. Carnet et relais 143 conservés.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
