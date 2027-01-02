"""Restaurer aussi le HUD 149 si un ancien éditeur l'a réenregistré après la 150."""
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

packs = Path(__file__).resolve().parents[2] / "correctifs"
hud = "origine119/play/Controls.gd"
appui = "origine119/Appui188.gd"
entries = []
with ZipFile(packs / "150-Iska-Navette.zip") as source:
    parent = json.loads(source.read("manifest.json"))
    payloads = {}
    for path in (hud, appui):
        e, = (x for x in parent["entries"] if x["path"] == path)
        name = f"payloads/{path}.bin"
        data = source.read(name)
        assert hashlib.sha256(data).hexdigest() == e["new"]
        if path == hud:
            old = b'button("Bord","Navette",w*.5-95,111,190,54)'
            assert data.count(old) == 1
            data = data.replace(old, b'button("Bord","NAVETTE",w*.5-95,111,210,60,true)')
        # Le lanceur ignore Appui si déjà à jour. Accepter uniquement les deux sources connues.
        entries.append(dict(e, normalized=e["new"], new=hashlib.sha256(data).hexdigest()))
        payloads[name] = data
m = dict(id="150a-navette-" + entries[0]["new"][:12], requires=[parent["id"]],
         title="150a • Bouton NAVETTE au Temple", entries=entries,
         summary="Ferme puis rouvre le projet sans enregistrer les anciens scripts.")
payloads["manifest.json"] = json.dumps(m, ensure_ascii=False).encode()
with ZipFile(packs / "150a-Navette.zip", "w") as z:
    for name, data in payloads.items():
        z.writestr(ZipInfo(name), data, compress_type=ZIP_DEFLATED)
