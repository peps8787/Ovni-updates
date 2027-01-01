"""Correctif incrémental sur la 140 publique, commun aux deux laboratoires."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "140a-Relais-32B.zip"
PARENT = "140-cloudflare-22f41cf833de"
BASE_SHA = "afc011887b7a5dd15cd54f22be87ff26d4c984cd57b790dc92e12ac5a3c34013"
REVISION = "e3c43f7f27880130cbd7c6735f713241a2c8457e"
SHA = "08b1e815d89cc6f7f2ab37defd18981016b4a6d4efd146d4275022d162d9bca2"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina140a.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina140a.sh.part && "
    f"echo '{SHA}  alina140a.sh.part' | sha256sum -c - && "
    "mv alina140a.sh.part alina140a.sh && bash ~/alina140a.sh"
)


def digest(data):
    return sha256(data).hexdigest()


def sources():
    base = PACKS / "140-Cloudflare-32B.zip"
    assert digest(base.read_bytes()) == BASE_SHA
    assert digest((ROOT / "docs/alina140a.sh").read_bytes()) == SHA
    profils, labo = "auto134/Modeles.gd", "auto134/Labo.gd"
    client, menu = "auto134/ProgrammeTermux.gd", "atelier128/Extension.gd"
    with ZipFile(base) as archive:
        manifest = json.loads(archive.read("manifest.json"))
        assert manifest["id"] == PARENT
        original = {}
        for e in manifest["entries"]:
            k = e["path"]
            if k in (profils, labo, client, menu):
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

    patch(menu, "CHRONOS   /   140", "CHRONOS   /   140a", 2)
    constante("COMMANDE_32B", COMMANDE)
    constante("AIDE_32B", "Commande 140a copiée • Si le relais 140a tourne déjà, garde-le. "
              "Sinon, attends la fin du calcul dans Termux, puis Ctrl+C et colle une fois. "
              "Le relais réutilise ton association, le 3B et ton accès Workers Free. "
              "Saisis le jeton uniquement dans Termux si l’accès manque. Relance avec bash ~/alina140a.sh.")
    patch(profils, '"invalide":"réponse distante illisible"',
          '"invalide":"réponse distante illisible","enveloppe":"32B • format de réponse inconnu",'
          '"tronquee":"32B • réponse tronquée","piste":"32B • piste ou champ refusé"')
    patch(client, 'if modele=="Qwen 3B":question.cloudflare140=true',
          'if modele=="Qwen 3B":\n\t\t\tquestion.cloudflare140=true\n\t\t\tquestion.diagnostic140a=true')
    patch(labo, "Dernière série du relais 140", "Dernière série • origine de chaque essai")
    patch(labo, "utilise le lanceur 130i ou 137b.", "utilise Copier 32B ou Copier 3B.")
    patch(labo, "Copier 32B active la configuration Cloudflare dans Termux. Le relais 140 peut revenir au 3B à chaque essai.",
          "Avec le relais 140a, le 32B invente chaque geste sur pistes vierges. Si le quota est épuisé, "
          "le 3B prend le relais jusqu’à minuit UTC.")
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
        uid = "140a-relais-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="140a • Relais 32B et secours 3B",
                         summary="Rouvre Godot. Gestes → Copier 32B une fois pour mettre à jour Termux. "
                                 "Le relais réutilise l’association, l’accès Workers Free et le 3B existants.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
