"""Correctif incrémental sur la 140b publique, commun aux deux laboratoires."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "140c-Chat-32B.zip"
PARENT = "140b-relais-8c6bf8a388ce"
BASE_SHA = "4fd85fe8636791b832f92998343896ec81b8b7a29ff4d1a3ade3b9b8c750f7df"
REVISION = "b15ff406ef5883923fa51370e34713533e471839"
SHA = "af35845796a92db3a4e85cb71d1b0f8772441fc381caee503b5f6719c8f79d7e"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina140c.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina140c.sh.part && "
    f"echo '{SHA}  alina140c.sh.part' | sha256sum -c - && "
    "mv alina140c.sh.part alina140c.sh && bash ~/alina140c.sh"
)


def digest(data):
    return sha256(data).hexdigest()


def sources():
    base = PACKS / "140b-Relais-Progres.zip"
    assert digest(base.read_bytes()) == BASE_SHA
    assert digest((ROOT / "docs/alina140c.sh").read_bytes()) == SHA
    profils, labo = "auto134/Modeles.gd", "auto134/Labo.gd"
    menu = "atelier128/Extension.gd"
    with ZipFile(base) as archive:
        manifest = json.loads(archive.read("manifest.json"))
        assert manifest["id"] == PARENT
        original = {}
        for e in manifest["entries"]:
            k = e["path"]
            if k in (profils, labo, menu):
                data = archive.read(f"payloads/{k}.bin")
                assert digest(data) == e["new"]
                original[k] = data.decode()
    src = original.copy()

    def patch(k, avant, apres, n=1):
        assert src[k].count(avant) == n, (k, avant)
        src[k] = src[k].replace(avant, apres)

    def constante(nom, valeur):
        debut = f"const {nom}="
        ligne, = (l for l in src[profils].splitlines() if l.startswith(debut))
        patch(profils, ligne, debut + json.dumps(valeur, ensure_ascii=False))

    patch(menu, "CHRONOS   /   140b", "CHRONOS   /   140c", 2)
    constante("COMMANDE_32B", COMMANDE)
    constante("COMMANDE_3B", COMMANDE + " --local")
    constante("AIDE_32B", "Commande 140c copiée • À la fin du calcul, Ctrl+C dans Termux puis colle une fois. "
              "Vérifie Alina 140c. Association et accès Workers AI conservés. "
              "Relance avec bash ~/alina140c.sh.")
    patch(profils, '\tif not texte:return ""\n',
          '\tif not texte:return ""\n'
          '\tif x.get("relais")!="140c":return "Ancien relais • Gestes → Copier 32B ou Copier 3B • "+texte\n')
    patch(labo, "Copier 32B installe le relais 140b.", "Copier 32B installe le relais 140c.")
    patch(labo, "Le 32B de Cloudflare ou le 3B local choisit aussi le rythme et le saut.",
          "Qwen 32B dans le bilan confirme la réponse de Cloudflare. Secours 3B indique un calcul sur le téléphone.")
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
        uid = "140c-chat-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="140c • Réponses chat du 32B",
                         summary="Rouvre Godot. Gestes → Copier 32B. Dans Termux, arrête l’ancien relais avec Ctrl+C "
                                 "puis colle la commande. Vérifie Alina 140c. Association et accès conservés.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
