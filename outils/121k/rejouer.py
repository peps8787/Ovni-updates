"""Diagnostic partiel des variantes de scripts V188, sans modifier le projet source.

Comparer des copies existantes avec --inspecter. Avec --sortie, rejouer les
ancrages des correctifs publics depuis la base Temple 4.4.1 dans un dossier
neuf. Ce dossier de comparaison est incomplet et ne doit pas être installé.
"""
from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path, PurePosixPath
import re
from zipfile import ZipFile

REFERENCES_118 = {
    "play/Operation.gd": "05b0820236eacba9e47391bc2d1d41b2242274105b809ecce669e26d5429af28",
    "powers/Actions.gd": "7a6cf789f7f916178c1a738040e00d78c49a413cb23de9db2c6ca2e6b736dc5e",
    "Parvis.gd": "87dda85d0f7f81bfc88617c12621fa5908c6453956cfac8f8eb80191a2eda3fe",
    "ztt/Battle53.gd": "b74b4b0b005d0f6be522c229d23c3b5c4fb1f3d7cab961a4bcb56e2e79e93689",
}
MARQUEURS = ("soutien188", "var alina107=", "chef121", "121i", "escape93", "hostiles39")


def empreinte(data):
    return sha256(data.replace(b"\r\n", b"\n")).hexdigest()


def inspecter(projet):
    for dossier in (projet, projet / "origine119"):
        for nom in (*REFERENCES_118, "play/HallGuard.gd"):
            fichier = dossier / nom
            if fichier.is_file():
                data = fichier.read_bytes()
                print(fichier.relative_to(projet), empreinte(data),
                      {m: data.count(m.encode()) for m in MARQUEURS})


def ordre(f):
    m = re.match(r"(\d+)([a-z]*)-", f.name)
    return (int(m[1]), m[2], f.name) if m else (999, "", f.name)


def rejouer(base, correctifs, sortie):
    if empreinte((base / "play/Operation.gd").read_bytes()) != (
        "ec2e67e5f0b7b722021eb08aa6930c448b0e8a54dc5d07b6cf4ddd615347016b"
    ):
        raise ValueError("La base attendue est Temple 4.4.1 avant les correctifs")
    scripts = {}
    if not (correctifs / "118-Campagne-complete.zip").is_file():
        raise ValueError("Correctifs de la campagne absents")
    for fichier in sorted(correctifs.glob("*.zip"), key=ordre):
        version = ordre(fichier)[:2]
        if version > (121, "j") or version == (109, "y") or fichier.name.startswith("79-vers"):
            continue
        with ZipFile(fichier) as z:
            for e in json.loads(z.read("manifest.json"))["entries"]:
                k = e["path"].removeprefix("res://")
                path = PurePosixPath(k)
                if path.is_absolute() or ".." in path.parts or "\\" in k:
                    raise ValueError("Chemin de correctif invalide")
                if k.startswith(("ovni/", "regie/", "ui/", "origine119/")):
                    continue
                if path.suffix not in {".gd", ".gdshader", ".tscn", ".tres"}:
                    continue
                if e["op"] not in {"anchor", "legacy", "write"}:
                    continue
                if k not in scripts:
                    scripts[k] = (base / k).read_bytes() if (base / k).is_file() else b""
                b = scripts[k]
                if e["op"] == "anchor":
                    ancien, nouveau = e["anchor"].encode(), e["replacement"].encode()
                    if len(nouveau) > len(ancien) and nouveau in b:
                        continue
                    if b.count(ancien) != 1:
                        if nouveau not in b:
                            print("Ancre absente ou ambiguë", fichier.name, k)
                        continue
                    scripts[k] = b.replace(ancien, nouveau)
                else:
                    if e["op"] == "legacy" and empreinte(b) not in (e["old"], e.get("normalized")):
                        print("Variante ignorée", fichier.name, k)
                        continue
                    key = "payloads/" + k
                    if key + ".bin" in z.namelist():
                        key += ".bin"
                    payload = z.read(key)
                    if sha256(payload).hexdigest() != e.get("new", e.get("sha256")):
                        raise ValueError((fichier.name, k))
                    scripts[k] = payload
        if version == (118, ""):
            for nom, ref in REFERENCES_118.items():
                actuel = empreinte(scripts[nom])
                print("118", nom, "identique" if ref == actuel else "différent", actuel)
    sortie.mkdir(exist_ok=False)
    for k, data in scripts.items():
        if data:
            cible = sortie / k
            cible.parent.mkdir(parents=True, exist_ok=True)
            cible.write_bytes(data)
    inspecter(sortie)


if __name__ == "__main__":
    p = ArgumentParser(description=__doc__)
    p.add_argument("--inspecter", type=Path)
    p.add_argument("--base", type=Path)
    p.add_argument("--correctifs", type=Path, default=Path(__file__).resolve().parents[2] / "correctifs")
    p.add_argument("--sortie", type=Path)
    args = p.parse_args()
    if args.inspecter:
        inspecter(args.inspecter)
    elif args.base and args.sortie:
        rejouer(args.base, args.correctifs, args.sortie)
    else:
        p.error("Choisir --inspecter PROJET ou --base TEMPLE_ORIGINAL --sortie DOSSIER_NEUF")
