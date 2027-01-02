"""Ajouter l'export local au paquet 148 sans toucher à son relais."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "148a-Export-Iska.zip"
PARENT = "148-iska-9d6781570d36"
BASE_SHA = "74c68e8f28b28c85271e00ff05423fadf80604e39631a1be928129d017383179"


def digest(data):
    return sha256(data).hexdigest()


def sources():
    archive = PACKS / "148-Atelier-Iska.zip"
    plage, menu = "iska/Plage.gd", "atelier128/Extension.gd"
    assert digest(archive.read_bytes()) == BASE_SHA
    with ZipFile(archive) as z:
        assert json.loads(z.read("manifest.json"))["id"] == PARENT
        original = {k: z.read("payloads/" + k + ".bin").decode() for k in (plage, menu)}
    src = original.copy()

    def change(k, a, b, n=1):
        assert src[k].count(a) == n, a
        src[k] = src[k].replace(a, b)

    change(menu, "CHRONOS   /   148", "CHRONOS   /   148a", 2)
    change(plage, "ATELIER  148", "ATELIER  148a", 2)
    change(plage, 'var i=0\n\tfor b in [creation,essai,copier]:', '''export_json=interface.commande("Export JSON",exporter148a,18)
	export_json.name="ExportIska"
	export_json.add_theme_stylebox_override("normal",interface.style(Color("08645b"),9))
	var i=0
	for b in [creation,essai,copier,export_json]:''')
    change(plage, "func actualiser147():", """func actualiser147():
	export_json.disabled=not ticket.is_empty() or not valide147(plan147)""")
    # Conserver le banc de l'essai effectivement retenu, avant la sauvegarde
    # existante. Les essais suivants peuvent être moins bons ou refusés.
    change(plage, "plan147=simulation.plan", """plan147=simulation.plan
		carnet.set_value("iska","banc148a",[plan147,[tour148,simulation.morts,simulation.pertes,
			simulation.tirs148[0],simulation.tirs148[1],simulation.declenchees.size(),deplaces148]])""")
    change(plage, 'carnet.set_value("iska","meilleur",plan147)', '''var mesures_banc=mesures_banc148a()
		carnet.set_value("iska","meilleur",plan147)
		carnet.set_value("iska","banc_record148a",mesures_banc)
		carnet.set_value("iska","bilan_record148a",carnet.get_value("iska","bilan"))''')
    src[plage] += Path(__file__).with_name("export.txt").read_text()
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
        uid = "148a-iska-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="148a • Export JSON sur Iska",
                         summary="Rouvre le jeu. ISKA → Export JSON. Le relais 148 reste compatible.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
