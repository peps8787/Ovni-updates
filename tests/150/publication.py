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
from compat52e import APRES, AVANT, COMPAT, ORIGINAL, PAYLOAD, SCRIPT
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


def controler_52e(archive):
    assert sha256((PACKS / NOM).read_bytes()).hexdigest() == ORIGINAL
    with ZipFile(PACKS / NOM) as initial, ZipFile(archive) as z:
        assert not z.testzip() and z.namelist() == initial.namelist()
        attendu = json.loads(initial.read("manifest.json"))
        entree, = (e for e in attendu["entries"] if e["path"] == SCRIPT)
        entree.update(old=AVANT, normalized=AVANT, new=APRES)
        assert json.loads(z.read("manifest.json")) == attendu
        assert sha256(z.read(PAYLOAD)).hexdigest() == APRES
        for nom in initial.namelist():
            if nom not in (PAYLOAD, "manifest.json"):
                assert z.read(nom) == initial.read(nom), nom
    print("COMPAT_52E_OK", attendu["id"], sha256(archive.read_bytes()).hexdigest())


def catalogue():
    versions = {}
    for page in range(1, 9):
        lot = json.loads(telecharger(f"{API}?per_page=100&page={page}"))
        assert isinstance(lot, list)
        for v in lot:
            if not v["draft"] and not v["prerelease"]:
                versions[v["tag_name"]] = v
        if len(lot) < 100:
            break
    return versions


def telecharger_zip(sortie, versions, nom, precedent):
    data = (PACKS / nom).read_bytes()
    digest = sha256(data).hexdigest()
    tag = "maj-" + digest[:16]
    v = versions[tag]
    assert v["published_at"] > versions["maj-" + precedent[:16]]["published_at"]
    asset, = (a for a in v["assets"] if a["name"] == nom)
    assert asset["digest"] == "sha256:" + digest and asset["size"] == len(data) <= 33554432
    assert asset["browser_download_url"] == SOURCE + "download/" + tag + "/" + nom
    public = telecharger(asset["browser_download_url"])
    assert public == data
    sortie.mkdir(parents=True, exist_ok=True)
    with (sortie / nom).open("xb") as copie:
        copie.write(public)
    print("PUBLICATION_OK", v["html_url"], len(data), "octets")
    return sortie / nom


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("sortie", type=Path, nargs="?", help="Après publication, télécharger aussi le ZIP ici")
    dossier = p.parse_args().sortie
    versions = catalogue() if dossier else {}
    controler(telecharger_zip(dossier, versions, NOM, BASE_SHA) if dossier else PACKS / NOM)
    controler_52e(telecharger_zip(dossier, versions, COMPAT, ORIGINAL) if dossier else PACKS / COMPAT)
