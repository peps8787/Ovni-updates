"""Correctif incrémental sur la 140c publique, commun aux deux laboratoires."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "140d-Gestes-32B.zip"
PARENT = "140c-chat-c396f5221f49"
BASE_SHA = "5d48736a54d581b7b08f198fd3babf084597511ee38cec24e592c6e351325642"
REVISION = "6f291b6473875fb41902ccfd369a69b10b8b202c"
SHA = "cbd86b4dd8dc0cdf92e2ac05cfa17fd21d29fa38bdc654b41a4b4101b7c1c3ab"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina140d.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina140d.sh.part && "
    f"echo '{SHA}  alina140d.sh.part' | sha256sum -c - && "
    "mv alina140d.sh.part alina140d.sh && bash ~/alina140d.sh"
)


def digest(data):
    return sha256(data).hexdigest()


def sources():
    assert digest((ROOT / "docs/alina140d.sh").read_bytes()) == SHA
    profils, labo = "auto134/Modeles.gd", "auto134/Labo.gd"
    menu, ecole, geste = "atelier128/Extension.gd", "auto134/Ecole.gd", "auto134/Geste.gd"
    # Dernière version publiée de chaque script dans la chaîne 140c.
    bases = [
        ("140c-Chat-32B.zip", BASE_SHA, (profils, labo, menu)),
        ("140b-Relais-Progres.zip", "4fd85fe8636791b832f92998343896ec81b8b7a29ff4d1a3ade3b9b8c750f7df", (ecole,)),
        ("138-Mouvements-Libres.zip", "fb8e976189923d48347bfd06cb003d5978451dc1b728b96f3664dd06e19eda60", (geste,)),
    ]
    original = {}
    for nom, somme, chemins in bases:
        base = PACKS / nom
        assert digest(base.read_bytes()) == somme
        with ZipFile(base) as archive:
            manifest = json.loads(archive.read("manifest.json"))
            if somme == BASE_SHA:
                assert manifest["id"] == PARENT
            for k in chemins:
                e, = (e for e in manifest["entries"] if e["path"] == k)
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

    patch(menu, "CHRONOS   /   140c", "CHRONOS   /   140d", 2)
    constante("COMMANDE_32B", COMMANDE)
    constante("COMMANDE_3B", COMMANDE + " --local")
    constante("AIDE_32B", "Commande 140d copiée • À la fin du calcul, Ctrl+C dans Termux puis colle une fois. "
              "Vérifie Alina 140d. Association et accès Workers AI conservés. "
              "Relance avec bash ~/alina140d.sh.")
    patch(profils, 'x.get("relais")!="140c"', 'x.get("relais")!="140d"')
    patch(labo, "Copier 32B installe le relais 140c.", "Copier 32B installe le relais 140d.")
    patch(labo, 'Gestes de Qwen   •   %d/12"%n',
          'Gestes de Qwen   •   %d / %d"%[posmod(numero_geste,n)+1 if n else 0,n]')
    patch(labo, "Les 12 derniers gestes sont conservés.", "Tous les gestes du carnet restent disponibles.")
    patch(geste, "const MAX_GESTES=12\n", "")
    patch(ecole, " or liste.size()>Geste.MAX_GESTES", "")
    # Les anciennes archives gardent leur rôle de détection des variantes.
    debut = original[ecole].index("\t\t\tif gestes.size()>Geste.MAX_GESTES:")
    fin = original[ecole].index("\t\t\tif idee:gestes.back()", debut)
    patch(ecole, original[ecole][debut:fin], "")
    patch(ecole, "func charger():", Path(__file__).with_name("Carnet.gdpart").read_text() + "\nfunc charger():")
    patch(ecole, "if not f or f.get_length()>200000:return\n\tvar x=JSON.parse_string(f.get_as_text())",
          "if not f:return\n\tvar x=lire140d(f)")
    patch(ecole, 'if not charger_gestes(x.get("gestes",[])):return',
          'if x.has("nombre140d") and (not x.get("gestes") is Array or x.nombre140d!=x.gestes.size()):return\n'
          '\tif not charger_gestes(x.get("gestes",[])):return')
    patch(ecole, 'var chemin=ProjectSettings.globalize_path(FICHIER)',
          'pending=true\n\tvar chemin=ProjectSettings.globalize_path(FICHIER)')
    patch(ecole, 'f.store_string(JSON.stringify({"actif":actif', 'if not ecrire140d(f,{"actif":actif')
    patch(ecole, '"gestes":gestes,', '')
    patch(ecole, '"serie":reprise_serie}))', '"serie":reprise_serie}):return')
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
        uid = "140d-gestes-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="140d • Gestes du 32B et carnet au-delà de 12 gestes",
                         summary="Rouvre Godot. Gestes → Copier 32B. Dans Termux, arrête l’ancien relais avec Ctrl+C "
                                 "puis colle la commande. Vérifie Alina 140d. Association et accès conservés.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
