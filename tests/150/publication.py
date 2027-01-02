"""Contrôler le contenu du ZIP et le catalogue public, sans accès Workers AI."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "outils/150"))
from build import BASE_SHA, NOM, PACKS, PARENT, sources
sys.path.insert(0, str(ROOT / "tests/140"))
from publication import API, SOURCE, lire as telecharger


def controler(archive):
    original, source = sources()
    with ZipFile(archive) as z:
        m = json.loads(z.read("manifest.json"))
        assert not z.testzip() and m["requires"] == [PARENT]
        assert len(z.namelist()) == len(m["entries"]) + 1 == 17
        assert set(source) == {e["path"] for e in m["entries"]}
        for e in m["entries"]:
            k = e["path"]
            data = z.read(f"payloads/{k}.bin")
            if k not in original:
                assert e["op"] == "write" and data.decode() == source[k] and e["sha256"] == sha256(data).hexdigest()
                continue
            assert e["op"] == "legacy" and data.decode() == source[k]
            assert e["old"] == e["normalized"] == sha256(original[k].encode()).hexdigest()
            assert e["new"] == sha256(data).hexdigest()
        print("ZIP_OK", m["id"], sha256(archive.read_bytes()).hexdigest())


def telecharger_zip(sortie):
    data = (PACKS / NOM).read_bytes()
    digest = sha256(data).hexdigest()
    tag = "maj-" + digest[:16]
    versions = {}
    for page in range(1, 9):
        lot = json.loads(telecharger(f"{API}?per_page=100&page={page}"))
        assert isinstance(lot, list)
        for v in lot:
            if not v["draft"] and not v["prerelease"]:
                versions[v["tag_name"]] = v
        if len(lot) < 100:
            break
    v = versions[tag]
    assert v["published_at"] > versions["maj-" + BASE_SHA[:16]]["published_at"]
    asset, = (a for a in v["assets"] if a["name"] == NOM)
    assert asset["digest"] == "sha256:" + digest and asset["size"] == len(data) <= 33554432
    assert asset["browser_download_url"] == SOURCE + "download/" + tag + "/" + NOM
    public = telecharger(asset["browser_download_url"])
    assert public == data
    sortie.mkdir(parents=True, exist_ok=True)
    with (sortie / NOM).open("xb") as copie:
        copie.write(public)
    print("PUBLICATION_OK", v["html_url"], len(data), "octets")
    return sortie / NOM


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("sortie", type=Path, nargs="?", help="Après publication, télécharger aussi le ZIP ici")
    dossier = p.parse_args().sortie
    controler(telecharger_zip(dossier) if dossier else PACKS / NOM)
