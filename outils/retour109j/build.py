"""Restaurer les scripts publiés de la 109j par le gestionnaire Mise facile."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
ARCHIVES = ROOT / "archives/109-auto"
SCRIPTS = ["Atelier109.gd", "Diagnostic47.gd", "Secours109.gd", "RechercheSecours109g.gd"]


def digest(data):
    return sha256(data).hexdigest()


def read(folder, version, expected):
    path = folder / f"109{version}-Alina.zip"
    assert digest(path.read_bytes()) == expected
    with ZipFile(path) as z:
        manifest = json.loads(z.read("manifest.json"))
        hashes = {e["path"]: e["new"] for e in manifest["entries"] if e["op"] == "legacy"}
        assert set(hashes) == {"ovni/" + name for name in SCRIPTS}
        files = {p: z.read("payloads/" + p + ".bin") for p in hashes}
        assert all(digest(files[p]) == h for p, h in hashes.items())
        assert ('"res://ovni/Atelier109.gd":"' + hashes["ovni/Atelier109.gd"] + '"') in files["ovni/Diagnostic47.gd"].decode()
        return manifest["id"], hashes, files


def build():
    required, target, files = read(PACKS, "j", "c76470503051d8d717ba1b0574ab1b0464e75bbaa65347d3daac04f7f8ecb2d4")
    _, reconnect, _ = read(ARCHIVES, "l", "58fcd9ed44c0d560120ac998ae113f392f7d09feaa58db281a0dac68c7faa6d0")
    _, auto, _ = read(ARCHIVES, "n", "18fdc8b127f314f58c52201b3c640d840e5188303a6ed357010e4326f3c23ca9")
    # Le lanceur accepte le SHA exact (109N), le SHA après normalisation LF
    # (109L), ou laisse en place le fichier cible déjà conforme (109j).
    entries = [dict(op="legacy", path=p, old=auto[p], normalized=reconnect[p], new=target[p])
               for p in files]
    # Sur la 109j intacte, un plan vide resterait en attente à chaque vérification.
    notice = "ovni/Retour109j.txt"
    files[notice] = (Path(__file__).with_name("Retour109j.txt")).read_bytes()
    entries.append(dict(op="write", path=notice, sha256=digest(files[notice])))
    manifest = dict(id="retour-109j-manuel-54d9b57aab73", requires=[required],
                    title="Retour à Alina 109j • Termux manuel",
                    summary="Ferme et rouvre Godot sans enregistrer les anciens scripts. Alina → Mes corrections.",
                    entries=entries)
    output = PACKS / "Retour-109j.zip"
    with ZipFile(output, "w") as z:
        payload = {"manifest.json": (json.dumps(manifest, ensure_ascii=False, indent=2) + "\n").encode()}
        payload.update({"payloads/" + p + ".bin": data for p, data in files.items()})
        for name, data in payload.items():
            z.writestr(ZipInfo(name, (2026, 1, 1, 0, 0, 0)), data, compress_type=ZIP_DEFLATED, compresslevel=9)
    with ZipFile(output) as z:
        assert not z.testzip() and output.stat().st_size <= 33554432
        assert sum(i.file_size for i in z.infolist()) <= 67108864
    print(output.name, digest(output.read_bytes()))


if __name__ == "__main__":
    build()
