"""Recomposer les sources installées 141. Aucun projet privé requis."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "correctifs"
NOM = "142-Alina-120B.zip"
PARENT = "141-cartes-dc506b5d7a27"
BASE_SHA = "e9e38d4bef6dacc53d5261abf3c7f13d68dc47ce5f00b1f78d03d458d6a1a290"
REVISION = "af4bb26a25c11c3ac1ec99664315e50ebd66e2e0"
SHA = "078899da052f49a4fc9cadf3d84e8e5e7514368c7eef4f16532e9a2c5ef1bc0f"
URL = f"https://raw.githubusercontent.com/peps8787/Ovni-updates/{REVISION}/docs/alina142.sh"
COMMANDE = (
    'cd "$HOME" && (command -v curl >/dev/null || pkg install -y curl) && '
    f"curl -fsS --proto '=https' {URL} -o alina142.sh.part && "
    f"echo '{SHA}  alina142.sh.part' | sha256sum -c - && "
    "mv alina142.sh.part alina142.sh && bash ~/alina142.sh"
)


def digest(data):
    return sha256(data).hexdigest()


def sources():
    assert digest((ROOT / "docs/alina142.sh").read_bytes()) == SHA
    profils, labo = "auto134/Modeles.gd", "auto134/Labo.gd"
    menu, vue = "atelier128/Extension.gd", "atelier128/Vue.gd"
    ecole, cartes = "auto134/Ecole.gd","temple130k/Cartes.gd"
    original={}
    for version, fichiers in (("141",[profils,labo,menu,vue,cartes]),("140d",[ecole])):
        archive,=PACKS.glob(version+"-*.zip")
        with ZipFile(archive) as z:
            if version=="141":
                assert digest(archive.read_bytes())==BASE_SHA and json.loads(z.read("manifest.json"))["id"]==PARENT
            for k in fichiers:
                original[k]=z.read("payloads/"+k+".bin").decode()
    src={k:t.replace("Copier 32B","Copier 120B").replace(" 141"," 142").replace("alina141","alina142") for k,t in original.items()}
    for mode,suffixe in (("3B"," --local"),("32B","")):
        ligne,=[l for l in src[profils].splitlines() if l.startswith("const COMMANDE_"+mode+"=")]
        src[profils]=src[profils].replace(ligne,ligne.split("=",1)[0]+"="+json.dumps(COMMANDE+suffixe))
    distants=' in ["Qwen 32B","GPT-OSS 120B"]'
    for k in (ecole,profils):
        src[k]=src[k].replace('=="Qwen 32B"',distants).replace('"Qwen 3B","Qwen 32B"]','"Qwen 3B","Qwen 32B","GPT-OSS 120B"]')
    src[profils]=(src[profils].replace('=="32B"',' in ["32B","120B"]').replace('texte="32B •','texte=x.moteur+" •')
                  .replace('!="141"','!="142"').replace("demander le 32B","demander le 120B"))
    src[labo]=src[labo].replace("Qwen 32B","GPT-OSS 120B ou Qwen 32B").replace("Garde Termux ouvert avec Qwen 1,5B ou 3B.","Garde le relais Termux ouvert.")
    src[cartes]=(src[cartes].replace('var local=false','var local=false\nvar qwen=false')
        .replace('\tlocal=false','\tlocal=false\n\tqwen=false')
        .replace('envoi.local=local','envoi.local=local\n\tif not lecture and qwen:envoi.qwen=true')
        .replace('origine=="Qwen 32B" and motif','origine'+distants+' and (not qwen or origine=="Qwen 32B") and motif')
        .replace('1000 if origine=="Qwen 32B"','1000 if origine'+distants)
        .replace('local=origine==','qwen=origine=="GPT-OSS 120B"\n\t\tif qwen:dernier+=" • secours 32B"\n\t\tlocal=origine=='))
    return original,src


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
        uid = "142-alina-" + digest(json.dumps(entries).encode())[:12]
        manifeste = dict(id=uid, requires=[PARENT], entries=entries,
                         title="142 • Gestes et cartes 3D avec GPT-OSS 120B",
                         summary="Rouvre Godot. test map à Lina → Copier 120B. Dans Termux, arrête l’ancien relais avec Ctrl+C "
                                 "puis colle la commande. Secours 32B puis 3B à la demande.")
        ecrire("manifest.json", json.dumps(manifeste, ensure_ascii=False).encode())
    print(uid, digest(dest.read_bytes()), len(entries))


if __name__ == "__main__":
    construire()
